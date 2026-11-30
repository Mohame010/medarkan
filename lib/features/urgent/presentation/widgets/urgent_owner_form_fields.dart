import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/location/egypt_location_fields.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_text_field.dart';
import 'package:medarkan/features/pharmacies/domain/entities/pharmacy.dart';
import 'package:medarkan/features/urgent/presentation/cubit/urgent_owner_cubit.dart';
import 'package:medarkan/features/urgent/presentation/widgets/urgent_owner_form_widgets.dart';

class UrgentOwnerFormFields extends StatelessWidget {
  const UrgentOwnerFormFields({
    required this.state,
    required this.selectedPharmacy,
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
    required this.onCenterChanged,
    required this.onAreaChanged,
    required this.onPickDateTime,
    required this.onPositionTypeChanged,
    required this.onDurationChanged,
    required this.onFeeTextChanged,
    required this.onFeeSliderChanged,
    super.key,
  });

  final UrgentOwnerState state;
  final Pharmacy? selectedPharmacy;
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
  final ValueChanged<String?> onCenterChanged;
  final ValueChanged<String?> onAreaChanged;
  final VoidCallback onPickDateTime;
  final ValueChanged<String> onPositionTypeChanged;
  final ValueChanged<int> onDurationChanged;
  final ValueChanged<String> onFeeTextChanged;
  final ValueChanged<double> onFeeSliderChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final entitlements = state.entitlements;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.urgentCreateRequest, style: theme.textTheme.titleLarge),
        const SizedBox(height: AppSpacing.xs),
        Text(l10n.jobGovernorateFromPharmacy),
        const SizedBox(height: AppSpacing.md),
        EgyptLocationFields(
          governorateId: selectedPharmacy?.governorateId,
          centers: state.centers,
          centerCode: centerCode,
          areaCode: areaCode,
          customCenterController: customCenterController,
          customAreaController: customAreaController,
          customCenterFocusNode: customCenterFocusNode,
          customAreaFocusNode: customAreaFocusNode,
          onCenterChanged: onCenterChanged,
          onAreaChanged: onAreaChanged,
        ),
        const SizedBox(height: AppSpacing.md),
        AppTextField(
          controller: areaController,
          label: l10n.urgentArea,
          hintText: l10n.urgentAreaHint,
          maxLength: 80,
          textInputAction: TextInputAction.next,
          inputFormatters: [
            FilteringTextInputFormatter.deny(RegExp(r'[0-9٠-٩۰-۹]')),
            LengthLimitingTextInputFormatter(80),
          ],
          isRequired: true,
        ),
        const SizedBox(height: AppSpacing.md),
        AppTextField(
          controller: timeController,
          label: l10n.urgentStartTime,
          hintText: l10n.urgentChooseTime,
          helperText: l10n.urgentStartTimeHelper,
          readOnly: true,
          isRequired: true,
          prefixIcon: const Icon(Icons.event_outlined),
          suffixIcon: const Icon(Icons.access_time_outlined),
          onTap: onPickDateTime,
        ),
        const SizedBox(height: AppSpacing.md),
        Text(l10n.urgentPositionType, style: theme.textTheme.labelLarge),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            ChoiceChip(
              avatar: const Icon(Icons.medication_outlined),
              label: Text(l10n.urgentPositionPharmacist),
              selected: positionType == 'pharmacist',
              onSelected: (_) => onPositionTypeChanged('pharmacist'),
            ),
            ChoiceChip(
              avatar: const Icon(Icons.badge_outlined),
              label: Text(l10n.urgentPositionManager),
              selected: positionType == 'responsible_manager',
              onSelected: (_) => onPositionTypeChanged('responsible_manager'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Text(l10n.urgentShiftDuration, style: theme.textTheme.labelLarge),
        const SizedBox(height: AppSpacing.xs),
        UrgentDurationChips(
          selected: duration,
          startsAt: startsAt,
          onSelect: onDurationChanged,
        ),
        if (startsAt != null) ...[
          const SizedBox(height: AppSpacing.md),
          UrgentShiftSummaryCard(startsAt: startsAt!, durationHours: duration),
        ],
        const SizedBox(height: AppSpacing.md),
        AppTextField(
          controller: feeController,
          label: l10n.urgentOfferedFee,
          helperText: l10n.urgentFeeHelper,
          hintText: '500',
          maxLength: 4,
          keyboardType: TextInputType.number,
          textDirection: TextDirection.ltr,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          textInputAction: TextInputAction.done,
          isRequired: true,
          onChanged: onFeeTextChanged,
        ),
        const SizedBox(height: AppSpacing.sm),
        UrgentFeeSliderCard(
          value: feeSliderValue,
          min: minFee,
          max: maxFee,
          divisions: feeDivisions,
          onChanged: onFeeSliderChanged,
        ),
        if (entitlements?.contactPhoneRequired ?? false) ...[
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            controller: contactPhoneController,
            label: l10n.urgentContactPhone,
            keyboardType: TextInputType.phone,
            textDirection: TextDirection.ltr,
            hintText: l10n.urgentContactPhoneHint,
            maxLength: 11,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(11),
            ],
            textInputAction: TextInputAction.done,
            isRequired: true,
          ),
        ],
      ],
    );
  }
}
