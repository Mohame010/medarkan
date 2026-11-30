import 'package:flutter/material.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/location/egypt_admin_location.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_text_field.dart';

class EgyptLocationFields extends StatelessWidget {
  const EgyptLocationFields({
    required this.governorateId,
    required this.centers,
    required this.centerCode,
    required this.areaCode,
    required this.customCenterController,
    required this.customAreaController,
    required this.customCenterFocusNode,
    required this.customAreaFocusNode,
    required this.onCenterChanged,
    required this.onAreaChanged,
    this.customCenterError,
    this.customAreaError,
    super.key,
  });

  static const customCenterCode = 'custom_center';
  static const customAreaCode = 'custom_area';

  final int? governorateId;
  final List<EgyptCenter> centers;
  final String? centerCode;
  final String? areaCode;
  final TextEditingController customCenterController;
  final TextEditingController customAreaController;
  final FocusNode customCenterFocusNode;
  final FocusNode customAreaFocusNode;
  final ValueChanged<String?> onCenterChanged;
  final ValueChanged<String?> onAreaChanged;
  final String? customCenterError;
  final String? customAreaError;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final language = Localizations.localeOf(context).languageCode;
    final availableCenters = centers
        .where((item) => item.governorateId == governorateId)
        .toList(growable: false);
    final center = availableCenters
        .where((item) => item.code == centerCode)
        .firstOrNull;
    final areas = center?.areas ?? const <EgyptArea>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DropdownButtonFormField<String>(
          key: ValueKey('center:$governorateId:$centerCode'),
          initialValue:
              availableCenters.any((item) => item.code == centerCode) ||
                  centerCode == customCenterCode
              ? centerCode
              : null,
          isExpanded: true,
          decoration: InputDecoration(labelText: l10n.jobCenterLabel),
          items: [
            for (final item in availableCenters)
              DropdownMenuItem(
                value: item.code,
                child: Text(item.localizedName(language)),
              ),
            DropdownMenuItem(
              value: customCenterCode,
              child: Text(l10n.locationOtherCenterOption),
            ),
          ],
          onChanged: governorateId == null ? null : onCenterChanged,
        ),
        if (centerCode == customCenterCode) ...[
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            controller: customCenterController,
            focusNode: customCenterFocusNode,
            label: l10n.locationCustomCenterLabel,
            hintText: l10n.locationCustomCenterHint,
            maxLength: 38,
            isRequired: true,
            errorText: customCenterError,
            textInputAction: TextInputAction.next,
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        DropdownButtonFormField<String>(
          key: ValueKey('area:$centerCode:$areaCode'),
          initialValue:
              areas.any((item) => item.code == areaCode) ||
                  areaCode == customAreaCode
              ? areaCode
              : null,
          isExpanded: true,
          decoration: InputDecoration(labelText: l10n.jobAreaLabel),
          items: [
            for (final item in areas)
              DropdownMenuItem(
                value: item.code,
                child: Text(item.localizedName(language)),
              ),
            DropdownMenuItem(
              value: customAreaCode,
              child: Text(l10n.locationOtherAreaOption),
            ),
          ],
          onChanged: centerCode == null ? null : onAreaChanged,
        ),
        if (areaCode == customAreaCode) ...[
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            controller: customAreaController,
            focusNode: customAreaFocusNode,
            label: l10n.locationCustomAreaLabel,
            hintText: l10n.locationCustomAreaHint,
            maxLength: 38,
            isRequired: true,
            errorText: customAreaError,
            textInputAction: TextInputAction.next,
          ),
        ],
      ],
    );
  }
}
