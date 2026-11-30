import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_button.dart';
import 'package:medarkan/features/jobs/presentation/cubit/seeker_job_search_cubit.dart';
import 'package:medarkan/features/jobs/presentation/cubit/seeker_job_search_state.dart';

Future<void> showSeekerLocationSheet(BuildContext context) {
  final cubit = context.read<SeekerJobSearchCubit>();
  return showModalBottomSheet<void>(
    context: context,
    isDismissible: false,
    enableDrag: false,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (_) => BlocProvider.value(
      value: cubit,
      child: const SeekerLocationSheet(),
    ),
  );
}

class SeekerLocationSheet extends StatelessWidget {
  const SeekerLocationSheet({super.key});

  @override
  Widget build(BuildContext context) => BlocListener<
    SeekerJobSearchCubit,
    SeekerJobSearchState
  >(
    listenWhen: (previous, current) =>
        previous.locationStatus != SeekerLocationStatus.idle &&
        current.locationStatus == SeekerLocationStatus.idle,
    listener: (context, state) => Navigator.pop(context),
    child: BlocBuilder<SeekerJobSearchCubit, SeekerJobSearchState>(
      buildWhen: (previous, current) =>
          previous.locationStatus != current.locationStatus,
      builder: (context, state) => _LocationContent(
        status: state.locationStatus,
      ),
    ),
  );
}

class _LocationContent extends StatelessWidget {
  const _LocationContent({required this.status});
  final SeekerLocationStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<SeekerJobSearchCubit>();
    final content = switch (status) {
      SeekerLocationStatus.rationale => (
        Icons.location_on_outlined,
        l10n.seekerJobsLocationRationaleTitle,
        l10n.seekerJobsLocationRationaleBody,
      ),
      SeekerLocationStatus.locating => (
        Icons.my_location_outlined,
        l10n.seekerJobsLocationFindingTitle,
        l10n.seekerJobsLocationFindingBody,
      ),
      SeekerLocationStatus.servicesDisabled => (
        Icons.location_off_outlined,
        l10n.pharmacyLocationServicesTitle,
        l10n.seekerJobsLocationServicesBody,
      ),
      SeekerLocationStatus.permissionDenied => (
        Icons.gps_off_outlined,
        l10n.pharmacyLocationPermissionTitle,
        l10n.seekerJobsLocationPermissionBody,
      ),
      SeekerLocationStatus.permissionDeniedForever => (
        Icons.gps_off_outlined,
        l10n.pharmacyLocationPermissionTitle,
        l10n.seekerJobsLocationPermanentBody,
      ),
      SeekerLocationStatus.lowAccuracy => (
        Icons.gps_not_fixed_outlined,
        l10n.pharmacyLocationLowAccuracyTitle,
        l10n.seekerJobsLocationLowAccuracyBody,
      ),
      SeekerLocationStatus.timedOut => (
        Icons.timer_off_outlined,
        l10n.pharmacyLocationTimeoutTitle,
        l10n.seekerJobsLocationTimeoutBody,
      ),
      SeekerLocationStatus.failed => (
        Icons.error_outline,
        l10n.pharmacyLocationCaptureFailedTitle,
        l10n.seekerJobsLocationFailedBody,
      ),
      SeekerLocationStatus.idle => (
        Icons.location_on_outlined,
        l10n.seekerJobsLocationRationaleTitle,
        l10n.seekerJobsLocationRationaleBody,
      ),
    };
    final locating = status == SeekerLocationStatus.locating;
    final settings = status == SeekerLocationStatus.servicesDisabled ||
        status == SeekerLocationStatus.permissionDeniedForever ||
        status == SeekerLocationStatus.lowAccuracy;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(
                content.$1,
                size: AppSpacing.huge,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(content.$2, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: AppSpacing.sm),
              Text(content.$3),
              const SizedBox(height: AppSpacing.xxl),
              if (locating)
                const LinearProgressIndicator()
              else ...[
                AppButton(
                  text: settings
                      ? status == SeekerLocationStatus.servicesDisabled
                            ? l10n.pharmacyLocationOpenSettingsAction
                            : l10n.pharmacyLocationOpenAppSettingsAction
                      : status == SeekerLocationStatus.rationale
                      ? l10n.seekerJobsLocationContinue
                      : l10n.pharmacyLocationRetryAction,
                  onPressed: () async {
                    if (settings) {
                      if (status == SeekerLocationStatus.servicesDisabled) {
                        await cubit.openLocationSettings();
                      } else {
                        await cubit.openAppSettings();
                      }
                    }
                    await cubit.captureLocation();
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
                TextButton(
                  onPressed: cubit.declineLocation,
                  child: Text(l10n.seekerJobsLocationNotNow),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
