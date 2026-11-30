import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/widgets/app_button.dart';
import 'package:medarkan/features/pharmacies/presentation/cubit/pharmacy_location_cubit.dart';
import 'package:medarkan/features/pharmacies/presentation/cubit/pharmacy_location_state.dart';

class PharmacyLocationAction extends StatelessWidget {
  const PharmacyLocationAction({
    required this.state,
    required this.onSuccess,
    super.key,
  });

  final PharmacyLocationState state;
  final VoidCallback onSuccess;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PharmacyLocationCubit>();
    final l10n = context.l10n;
    final action = switch (state.status) {
      PharmacyLocationStatus.rationale => (
        l10n.pharmacyLocationContinueAction,
        cubit.capture,
      ),
      PharmacyLocationStatus.servicesDisabled => (
        l10n.pharmacyLocationOpenSettingsAction,
        cubit.openLocationSettings,
      ),
      PharmacyLocationStatus.permissionDenied => (
        l10n.pharmacyLocationRetryAction,
        cubit.retry,
      ),
      PharmacyLocationStatus.permissionDeniedForever ||
      PharmacyLocationStatus.lowAccuracy => (
        l10n.pharmacyLocationOpenAppSettingsAction,
        cubit.openAppSettings,
      ),
      PharmacyLocationStatus.timedOut ||
      PharmacyLocationStatus.captureFailed ||
      PharmacyLocationStatus.saveFailed => (
        l10n.pharmacyLocationRetryAction,
        cubit.retry,
      ),
      PharmacyLocationStatus.confirmation => (
        l10n.pharmacyLocationSaveAction,
        cubit.confirm,
      ),
      PharmacyLocationStatus.success => (l10n.close, onSuccess),
      PharmacyLocationStatus.offline =>
        state.pharmacyStatus == null
            ? (l10n.retryButton, cubit.load)
            : (l10n.pharmacyLocationRetryAction, cubit.retry),
      PharmacyLocationStatus.loadFailed => (l10n.retryButton, cubit.load),
      _ => null,
    };
    if (action == null) return const SizedBox.shrink();
    return SafeArea(
      child: AppButton(text: action.$1, onPressed: action.$2),
    );
  }
}
