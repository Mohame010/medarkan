import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/router/app_routes.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_button.dart';
import 'package:medarkan/core/widgets/app_loading_skeleton.dart';
import 'package:medarkan/core/widgets/app_section_card.dart';
import 'package:medarkan/core/widgets/app_state_view.dart';
import 'package:medarkan/core/widgets/screen_wrapper.dart';
import 'package:medarkan/features/pharmacies/presentation/cubit/pharmacy_details_cubit.dart';
import 'package:medarkan/features/pharmacies/presentation/cubit/pharmacy_details_state.dart';
import 'package:medarkan/features/pharmacies/presentation/utils/pharmacy_l10n.dart';
import 'package:medarkan/features/pharmacies/presentation/widgets/pharmacy_details_cards.dart';
import 'package:medarkan/features/pharmacies/presentation/widgets/pharmacy_status_chip.dart';

class PharmacyDetailsScreen extends StatefulWidget {
  const PharmacyDetailsScreen({super.key});

  @override
  State<PharmacyDetailsScreen> createState() => _PharmacyDetailsScreenState();
}

class _PharmacyDetailsScreenState extends State<PharmacyDetailsScreen> {
  @override
  void initState() {
    super.initState();
    context.read<PharmacyDetailsCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<PharmacyDetailsCubit, PharmacyDetailsState>(
      builder: (context, state) => ScreenWrapper(
        scrollable: false,
        appBar: AppBar(
          title: Text(l10n.pharmacyDetailsTitle),
          actions: [
            if (state.canEdit)
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                tooltip: l10n.pharmacyEditAction,
                onPressed: () async {
                  await context.push(
                    AppRoutes.pharmacyEditLocation(state.pharmacy!.id),
                  );
                  if (context.mounted) {
                    context.read<PharmacyDetailsCubit>().load(refresh: true);
                  }
                },
              ),
          ],
        ),
        bottomNavigationBar: _actionBar(context, state),
        child: _body(context, state),
      ),
    );
  }

  Widget? _actionBar(BuildContext context, PharmacyDetailsState state) {
    final pharmacy = state.pharmacy;
    if (pharmacy == null || state.primaryAction == PharmacyPrimaryAction.none) {
      return null;
    }
    final l10n = context.l10n;
    final label = switch (state.primaryAction) {
      PharmacyPrimaryAction.verify => l10n.pharmacyVerifyAction,
      PharmacyPrimaryAction.resume => l10n.pharmacyContinueVerificationAction,
      PharmacyPrimaryAction.restart => l10n.pharmacyStartAgainAction,
      PharmacyPrimaryAction.none => '',
    };
    return AppButton(
      text: label,
      onPressed: () async {
        await context.push(AppRoutes.pharmacyVerificationLocation(pharmacy.id));
        if (context.mounted) {
          context.read<PharmacyDetailsCubit>().load(refresh: true);
        }
      },
    );
  }

  Widget _body(BuildContext context, PharmacyDetailsState state) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final cubit = context.read<PharmacyDetailsCubit>();

    if (state.status == PharmacyDetailsStatus.initial ||
        state.status == PharmacyDetailsStatus.loading) {
      return const AppLoadingSkeleton(rows: 3);
    }
    if (state.status == PharmacyDetailsStatus.offline ||
        state.status == PharmacyDetailsStatus.failure) {
      return AppStateView(
        icon: state.status == PharmacyDetailsStatus.offline
            ? Icons.cloud_off_outlined
            : Icons.error_outline,
        title: state.status == PharmacyDetailsStatus.offline
            ? l10n.pharmacyOfflineTitle
            : l10n.pharmacyLoadErrorTitle,
        body: pharmacyErrorMessage(l10n, state.errorCode),
        actionLabel: l10n.retryButton,
        onAction: cubit.load,
      );
    }
    final pharmacy = state.pharmacy!;
    final language = Localizations.localeOf(context).languageCode;
    return RefreshIndicator(
      onRefresh: () => cubit.load(refresh: true),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          AppSectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PharmacyStatusChip(status: pharmacy.status),
                const SizedBox(height: AppSpacing.md),
                Text(_statusBody(context, pharmacy.status)),
                if (state.showReason) ...[
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    pharmacyReasonMessage(l10n, state.request?.reasonCode),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          Text(
            l10n.pharmacyInformationTitle,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          PharmacyValueCard(
            values: [
              (l10n.pharmacyNameLabel, pharmacy.name),
              (l10n.pharmacyLicenseHolderLabel, pharmacy.licenseHolderName),
              (l10n.pharmacyManagerLabel, pharmacy.managerName),
              (l10n.pharmacyLicenseNumberLabel, pharmacy.licenseNumber),
              (
                l10n.pharmacyGovernorateLabel,
                state.governorate?.localizedName(language) ?? '',
              ),
              (l10n.pharmacyAddressLabel, pharmacy.address),
            ],
          ),
          const SizedBox(height: AppSpacing.xxl),
          Text(
            l10n.pharmacyLocationSectionTitle,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          PharmacyLocationCard(
            locationSet: pharmacy.locationSet,
            locked: pharmacy.locationLocked,
            onPressed: pharmacy.locationLocked
                ? null
                : () async {
                    final changed = await context.push<bool>(
                      AppRoutes.pharmacyLocationLocation(pharmacy.id),
                    );
                    if (changed == true && context.mounted) {
                      context.read<PharmacyDetailsCubit>().load(refresh: true);
                    }
                  },
          ),
          const SizedBox(height: AppSpacing.xxl),
          Text(
            l10n.pharmacyJobsSectionTitle,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppSectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppButton(
                  text: l10n.pharmacyPostJobAction,
                  onPressed: () =>
                      context.push(AppRoutes.jobCreateLocation(pharmacy.id)),
                ),
                const SizedBox(height: AppSpacing.sm),
                OutlinedButton(
                  onPressed: () =>
                      context.push(AppRoutes.jobsLocation(pharmacy.id)),
                  child: Text(l10n.pharmacyViewJobsAction),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _statusBody(BuildContext context, String status) => switch (status) {
    'verified' => context.l10n.pharmacyVerifiedBody,
    'pending' => context.l10n.pharmacyPendingBody,
    'rejected' => context.l10n.pharmacyRejectedBody,
    _ => context.l10n.pharmacyUnverifiedBody,
  };
}
