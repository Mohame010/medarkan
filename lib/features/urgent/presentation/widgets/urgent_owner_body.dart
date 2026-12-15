import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/config/trial_mode_config.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_loading_skeleton.dart';
import 'package:medarkan/core/widgets/app_state_view.dart';
import 'package:medarkan/features/urgent/presentation/cubit/urgent_owner_cubit.dart';
import 'package:medarkan/features/urgent/presentation/widgets/urgent_owner_dialogs.dart';
import 'package:medarkan/features/urgent/presentation/widgets/urgent_owner_form_fields.dart';
import 'package:medarkan/features/urgent/presentation/widgets/urgent_owner_form_widgets.dart';
import 'package:medarkan/features/urgent/presentation/widgets/urgent_owner_intro_card.dart';
import 'package:medarkan/features/urgent/presentation/widgets/urgent_owner_request_section.dart';

class UrgentOwnerBody extends StatefulWidget {
  const UrgentOwnerBody({
    required this.state,
    required this.areaController,
    required this.feeController,
    required this.contactPhoneController,
    required this.timeController,
    required this.customCenterController,
    required this.customAreaController,
    required this.customCenterFocusNode,
    required this.customAreaFocusNode,
    required this.centerCode,
    required this.areaCode,
    required this.positionType,
    required this.duration,
    required this.startsAt,
    required this.feeSliderValue,
    required this.minFee,
    required this.maxFee,
    required this.feeDivisions,
    required this.onlinePaymentsEnabled,
    required this.isOpeningPayment,
    required this.onPharmacySelected,
    required this.onCenterChanged,
    required this.onAreaChanged,
    required this.onPickDateTime,
    required this.onPositionTypeChanged,
    required this.onDurationChanged,
    required this.onFeeTextChanged,
    required this.onFeeSliderChanged,
    required this.onOpenOnlinePayment,
    super.key,
  });

  final UrgentOwnerState state;
  final TextEditingController areaController;
  final TextEditingController feeController;
  final TextEditingController contactPhoneController;
  final TextEditingController timeController;
  final TextEditingController customCenterController;
  final TextEditingController customAreaController;
  final FocusNode customCenterFocusNode;
  final FocusNode customAreaFocusNode;
  final String? centerCode;
  final String? areaCode;
  final String positionType;
  final int duration;
  final DateTime? startsAt;
  final double feeSliderValue;
  final double minFee;
  final double maxFee;
  final int feeDivisions;
  final bool onlinePaymentsEnabled;
  final bool isOpeningPayment;
  final ValueChanged<String> onPharmacySelected;
  final ValueChanged<String?> onCenterChanged;
  final ValueChanged<String?> onAreaChanged;
  final VoidCallback onPickDateTime;
  final ValueChanged<String> onPositionTypeChanged;
  final ValueChanged<int> onDurationChanged;
  final ValueChanged<String> onFeeTextChanged;
  final ValueChanged<double> onFeeSliderChanged;
  final ValueChanged<String> onOpenOnlinePayment;

  @override
  State<UrgentOwnerBody> createState() => _UrgentOwnerBodyState();
}

class _UrgentOwnerBodyState extends State<UrgentOwnerBody> {
  late final Future<bool> _trialModeEnabled;

  @override
  void initState() {
    super.initState();
    _trialModeEnabled = TrialModeConfig.isEnabled();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final areaController = widget.areaController;
    final feeController = widget.feeController;
    final contactPhoneController = widget.contactPhoneController;
    final timeController = widget.timeController;
    final customCenterController = widget.customCenterController;
    final customAreaController = widget.customAreaController;
    final customCenterFocusNode = widget.customCenterFocusNode;
    final customAreaFocusNode = widget.customAreaFocusNode;
    final centerCode = widget.centerCode;
    final areaCode = widget.areaCode;
    final positionType = widget.positionType;
    final duration = widget.duration;
    final startsAt = widget.startsAt;
    final feeSliderValue = widget.feeSliderValue;
    final minFee = widget.minFee;
    final maxFee = widget.maxFee;
    final feeDivisions = widget.feeDivisions;
    final onlinePaymentsEnabled = widget.onlinePaymentsEnabled;
    final isOpeningPayment = widget.isOpeningPayment;
    final onPharmacySelected = widget.onPharmacySelected;
    final onCenterChanged = widget.onCenterChanged;
    final onAreaChanged = widget.onAreaChanged;
    final onPickDateTime = widget.onPickDateTime;
    final onPositionTypeChanged = widget.onPositionTypeChanged;
    final onDurationChanged = widget.onDurationChanged;
    final onFeeTextChanged = widget.onFeeTextChanged;
    final onFeeSliderChanged = widget.onFeeSliderChanged;
    final onOpenOnlinePayment = widget.onOpenOnlinePayment;
    final l10n = context.l10n;
    if (state.status == UrgentOwnerStatus.loading && state.pharmacies.isEmpty) {
      return const AppLoadingSkeleton(rows: 6);
    }
    if (state.status == UrgentOwnerStatus.error && state.pharmacies.isEmpty) {
      return AppStateView(
        icon: Icons.error_outline,
        title: l10n.urgentGenericError,
        body: l10n.urgentGenericError,
        actionLabel: l10n.retryButton,
        onAction: context.read<UrgentOwnerCubit>().load,
      );
    }
    final eligible = state.pharmacies
        .where((p) => p.status == 'verified' && p.locationSet)
        .toList();
    if (eligible.isEmpty) {
      return AppStateView(
        icon: Icons.local_pharmacy_outlined,
        title: l10n.urgentOwnerTitle,
        body: l10n.urgentNotVerifiedError,
      );
    }
    final selectedPharmacy = eligible
        .where((item) => item.id == state.selectedPharmacyId)
        .firstOrNull;
    final overview = state.overview;
    final entitlements = state.entitlements;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const UrgentOwnerIntroCard(),
        const SizedBox(height: AppSpacing.xxl),
        DropdownButtonFormField<String>(
          initialValue: state.selectedPharmacyId,
          decoration: InputDecoration(labelText: l10n.urgentPharmacy),
          items: [
            for (final p in eligible)
              DropdownMenuItem(value: p.id, child: Text(p.name)),
          ],
          onChanged: (value) {
            if (value != null) onPharmacySelected(value);
          },
        ),
        if (overview != null && entitlements != null)
          FutureBuilder<bool>(
            future: _trialModeEnabled,
            builder: (context, snapshot) {
              if (snapshot.data == true) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsetsDirectional.only(top: AppSpacing.md),
                child: UrgentOwnerPlanCard(
                  overview: overview,
                  entitlements: entitlements,
                ),
              );
            },
          ),
        const SizedBox(height: AppSpacing.xxl),
        UrgentOwnerFormFields(
          state: state,
          selectedPharmacy: selectedPharmacy,
          areaController: areaController,
          feeController: feeController,
          contactPhoneController: contactPhoneController,
          timeController: timeController,
          customCenterController: customCenterController,
          customAreaController: customAreaController,
          customCenterFocusNode: customCenterFocusNode,
          customAreaFocusNode: customAreaFocusNode,
          centerCode: centerCode,
          areaCode: areaCode,
          positionType: positionType,
          duration: duration,
          startsAt: startsAt,
          feeSliderValue: feeSliderValue,
          minFee: minFee,
          maxFee: maxFee,
          feeDivisions: feeDivisions,
          onCenterChanged: onCenterChanged,
          onAreaChanged: onAreaChanged,
          onPickDateTime: onPickDateTime,
          onPositionTypeChanged: onPositionTypeChanged,
          onDurationChanged: onDurationChanged,
          onFeeTextChanged: onFeeTextChanged,
          onFeeSliderChanged: onFeeSliderChanged,
        ),
        if (state.creation case final creation?) ...[
          const SizedBox(height: AppSpacing.xxl),
          UrgentCreationStatusCard(
            creation: creation,
            onlinePaymentsEnabled: onlinePaymentsEnabled,
            isOpeningPayment: isOpeningPayment,
            onOpenPayment: () => onOpenOnlinePayment(creation.requestId),
          ),
        ],
        if (state.urgentRequests.isNotEmpty)
          UrgentOwnerRequestSection(
            title: l10n.urgentMyRequests,
            requests: state.urgentRequests,
            responses: state.responses,
            responsesRequestId: state.responsesRequestId,
            choosingResponseId: state.choosingResponseId,
            openingPaymentRequestId: null,
            onlinePaymentsEnabled: onlinePaymentsEnabled,
            onOpenPayment: onOpenOnlinePayment,
            onCancel: (id) => UrgentOwnerDialogs.confirmCancel(context, id),
            onChooseApplicant: (id, name) =>
                UrgentOwnerDialogs.confirmChooseAndShowContact(context, id, name),
            onShowContact: (id) =>
                UrgentOwnerDialogs.showResponderContact(context, id),
          ),
        if (state.successfulRequests.isNotEmpty)
          UrgentOwnerRequestSection(
            title: l10n.urgentSuccessfulRequests,
            requests: state.successfulRequests,
            responses: state.responses,
            responsesRequestId: state.responsesRequestId,
            choosingResponseId: state.choosingResponseId,
            openingPaymentRequestId: null,
            onlinePaymentsEnabled: onlinePaymentsEnabled,
            onOpenPayment: onOpenOnlinePayment,
            onCancel: (id) => UrgentOwnerDialogs.confirmCancel(context, id),
            onChooseApplicant: (id, name) =>
                UrgentOwnerDialogs.confirmChooseAndShowContact(context, id, name),
            onShowContact: (id) =>
                UrgentOwnerDialogs.showResponderContact(context, id),
            onDeleteHistory: (id) =>
                UrgentOwnerDialogs.confirmDeleteHistory(context, id),
          ),
        const SizedBox(height: AppSpacing.huge),
      ],
    );
  }
}
