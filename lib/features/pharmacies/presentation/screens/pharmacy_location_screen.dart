import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/location/location_types.dart';
import 'package:medarkan/core/theme/app_colors.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_loading_skeleton.dart';
import 'package:medarkan/core/widgets/screen_wrapper.dart';
import 'package:medarkan/features/pharmacies/presentation/cubit/pharmacy_location_cubit.dart';
import 'package:medarkan/features/pharmacies/presentation/cubit/pharmacy_location_state.dart';
import 'package:medarkan/features/pharmacies/presentation/utils/pharmacy_l10n.dart';
import 'package:medarkan/features/pharmacies/presentation/widgets/pharmacy_location_action.dart';

class PharmacyLocationScreen extends StatefulWidget {
  const PharmacyLocationScreen({super.key});

  @override
  State<PharmacyLocationScreen> createState() => _PharmacyLocationScreenState();
}

class _PharmacyLocationScreenState extends State<PharmacyLocationScreen> {
  @override
  void initState() {
    super.initState();
    context.read<PharmacyLocationCubit>().load();
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<PharmacyLocationCubit, PharmacyLocationState>(
        builder: (context, state) => ScreenWrapper(
          scrollable: false,
          appBar: AppBar(title: Text(context.l10n.pharmacyLocationTitle)),
          bottomNavigationBar: PharmacyLocationAction(
            state: state,
            onSuccess: () => context.pop(true),
          ),
          child: _LocationBody(state: state),
        ),
      );
}

class _LocationBody extends StatelessWidget {
  const _LocationBody({required this.state});

  final PharmacyLocationState state;

  @override
  Widget build(BuildContext context) {
    if (state.status == PharmacyLocationStatus.initial ||
        state.status == PharmacyLocationStatus.loading) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [AppLoadingSkeleton(rows: 3)],
      );
    }
    final content = _content(context);
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
            child: content,
          ),
        ),
      ],
    );
  }

  Widget _content(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<PharmacyLocationCubit>();
    return switch (state.status) {
      PharmacyLocationStatus.rationale => _LocationMessage(
        icon: Icons.location_on_outlined,
        title: l10n.pharmacyLocationRationaleTitle,
        body: l10n.pharmacyLocationRationaleBody,
        warning: _lockWarning(context),
      ),
      PharmacyLocationStatus.locating ||
      PharmacyLocationStatus.saving => _LocationMessage(
        icon: Icons.my_location_outlined,
        title: l10n.pharmacyLocationLocatingTitle,
        body: l10n.pharmacyLocationLocatingBody,
        busy: true,
      ),
      PharmacyLocationStatus.servicesDisabled => _LocationMessage(
        icon: Icons.location_off_outlined,
        title: l10n.pharmacyLocationServicesTitle,
        body: l10n.pharmacyLocationServicesBody,
        accentColor: Theme.of(context).colorScheme.error,
        secondaryLabel: l10n.pharmacyLocationRetryAction,
        onSecondary: cubit.retry,
      ),
      PharmacyLocationStatus.permissionDenied => _LocationMessage(
        icon: Icons.gps_off_outlined,
        title: l10n.pharmacyLocationPermissionTitle,
        body: l10n.pharmacyLocationPermissionBody,
      ),
      PharmacyLocationStatus.permissionDeniedForever => _LocationMessage(
        icon: Icons.gps_off_outlined,
        title: l10n.pharmacyLocationPermissionTitle,
        body: l10n.pharmacyLocationPermissionPermanentBody,
        accentColor: Theme.of(context).colorScheme.error,
        secondaryLabel: l10n.pharmacyLocationRetryAction,
        onSecondary: cubit.retry,
      ),
      PharmacyLocationStatus.lowAccuracy => _LocationMessage(
        icon: Icons.gps_not_fixed_outlined,
        title: l10n.pharmacyLocationLowAccuracyTitle,
        body: l10n.pharmacyLocationLowAccuracyBody,
        secondaryLabel: l10n.pharmacyLocationRetryAction,
        onSecondary: cubit.retry,
      ),
      PharmacyLocationStatus.timedOut => _LocationMessage(
        icon: Icons.timer_off_outlined,
        title: l10n.pharmacyLocationTimeoutTitle,
        body: l10n.pharmacyLocationTimeoutBody,
      ),
      PharmacyLocationStatus.captureFailed => _LocationMessage(
        icon: Icons.error_outline,
        title: l10n.pharmacyLocationCaptureFailedTitle,
        body: l10n.pharmacyLocationCaptureFailedBody,
      ),
      PharmacyLocationStatus.confirmation => _LocationMessage(
        icon: Icons.location_on_outlined,
        title: l10n.pharmacyLocationConfirmTitle,
        body: _accuracy(context),
        reminder: l10n.pharmacyLocationStandReminder,
        warning: _lockWarning(context),
      ),
      PharmacyLocationStatus.locked => _LocationMessage(
        icon: Icons.lock_outline,
        title: l10n.pharmacyLocationLockedTitle,
        body: l10n.pharmacyLocationLockedBody,
      ),
      PharmacyLocationStatus.offline => _LocationMessage(
        icon: Icons.cloud_off_outlined,
        title: l10n.pharmacyOfflineTitle,
        body: l10n.pharmacyErrorOffline,
      ),
      PharmacyLocationStatus.loadFailed => _LocationMessage(
        icon: Icons.error_outline,
        title: l10n.pharmacyLocationLoadErrorTitle,
        body: pharmacyErrorMessage(l10n, state.errorCode),
      ),
      PharmacyLocationStatus.saveFailed => _LocationMessage(
        icon: Icons.error_outline,
        title: l10n.pharmacyLocationSaveErrorTitle,
        body: state.errorCode == 'invalid_location'
            ? l10n.pharmacyLocationInvalid
            : l10n.pharmacyLocationSaveErrorBody,
      ),
      PharmacyLocationStatus.success => _LocationMessage(
        icon: Icons.check_circle_outline,
        title: l10n.pharmacyLocationSuccess,
        accentColor: AppColors.mintAccent,
      ),
      PharmacyLocationStatus.initial ||
      PharmacyLocationStatus.loading => const SizedBox.shrink(),
    };
  }

  String _lockWarning(BuildContext context) => state.isVerifiedWithoutLocation
      ? context.l10n.pharmacyLocationVerifiedWarning
      : context.l10n.pharmacyLocationUnverifiedWarning;

  String _accuracy(BuildContext context) => switch (state.accuracyQuality) {
    AppLocationAccuracyQuality.excellent =>
      context.l10n.pharmacyLocationAccuracyExcellent,
    AppLocationAccuracyQuality.good =>
      context.l10n.pharmacyLocationAccuracyGood,
    AppLocationAccuracyQuality.acceptable ||
    null => context.l10n.pharmacyLocationAccuracyAcceptable,
  };
}

class _LocationMessage extends StatelessWidget {
  const _LocationMessage({
    required this.icon,
    required this.title,
    this.body,
    this.warning,
    this.reminder,
    this.busy = false,
    this.secondaryLabel,
    this.onSecondary,
    this.accentColor,
  });

  final IconData icon;
  final String title;
  final String? body;
  final String? warning;
  final String? reminder;
  final bool busy;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final iconColor = accentColor ?? theme.colorScheme.primary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: AppSpacing.xxl, color: iconColor),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        if (body != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(body!, style: theme.textTheme.bodyMedium?.copyWith(height: 1.5)),
        ],
        if (reminder != null) ...[
          const SizedBox(height: AppSpacing.md),
          Text(reminder!, style: theme.textTheme.labelLarge),
        ],
        if (warning != null) ...[
          const SizedBox(height: AppSpacing.lg),
          Text(
            warning!,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.error,
              fontWeight: FontWeight.w600,
              height: 1.5,
            ),
          ),
        ],
        if (busy) ...[
          const SizedBox(height: AppSpacing.xxl),
          const LinearProgressIndicator(),
        ],
        if (secondaryLabel != null && onSecondary != null) ...[
          const SizedBox(height: AppSpacing.lg),
          TextButton(onPressed: onSecondary, child: Text(secondaryLabel!)),
        ],
      ],
    );
  }
}
