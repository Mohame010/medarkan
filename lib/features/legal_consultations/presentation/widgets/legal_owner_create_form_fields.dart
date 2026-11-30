import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_section_card.dart';
import 'package:medarkan/features/legal_consultations/presentation/cubit/legal_owner_cubits.dart';
import 'package:medarkan/features/legal_consultations/presentation/widgets/legal_owner_attachment_widgets.dart';
import 'package:medarkan/features/lookups/domain/entities/legal_specialty.dart';
import 'package:medarkan/features/pharmacies/domain/entities/pharmacy.dart';

class LegalOwnerCreateFormFields extends StatelessWidget {
  const LegalOwnerCreateFormFields({
    required this.state,
    required this.verifiedPharmacies,
    required this.specialties,
    required this.pharmacyId,
    required this.category,
    required this.urgency,
    required this.titleController,
    required this.descriptionController,
    required this.phoneController,
    required this.isPreparingImages,
    required this.attachmentFeedback,
    required this.attachmentFeedbackIsError,
    required this.validateTitle,
    required this.validateDescription,
    required this.validatePhone,
    required this.onPharmacyChanged,
    required this.onCategoryChanged,
    required this.onUrgencyChanged,
    required this.onTextChanged,
    required this.onPickAttachments,
    required this.onRemovePage,
    super.key,
  });

  final LegalRequestDraftState state;
  final List<Pharmacy> verifiedPharmacies;
  final List<LegalSpecialty> specialties;
  final String? pharmacyId;
  final String category;
  final String urgency;
  final TextEditingController titleController;
  final TextEditingController descriptionController;
  final TextEditingController phoneController;
  final bool isPreparingImages;
  final String? attachmentFeedback;
  final bool attachmentFeedbackIsError;
  final FormFieldValidator<String> validateTitle;
  final FormFieldValidator<String> validateDescription;
  final FormFieldValidator<String> validatePhone;
  final ValueChanged<String?> onPharmacyChanged;
  final ValueChanged<String> onCategoryChanged;
  final ValueChanged<String> onUrgencyChanged;
  final VoidCallback onTextChanged;
  final VoidCallback onPickAttachments;
  final Future<void> Function(int page) onRemovePage;

  static final _safeTextFormatter = FilteringTextInputFormatter.allow(
    RegExp(r"[\p{L}\p{M}\p{N}\s.,،:؛;!?؟()\-_/']", unicode: true),
  );
  static final _phoneFormatter = FilteringTextInputFormatter.allow(
    RegExp(r'[0-9٠-٩]'),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (verifiedPharmacies.isEmpty)
          AppSectionCard(
            padding: EdgeInsetsDirectional.zero,
            child: ListTile(
              leading: const Icon(Icons.info_outline),
              title: Text(l10n.legalOwnerVerifyPharmacy),
              subtitle: Text(l10n.legalOwnerVerifyPharmacyBody),
            ),
          )
        else
          DropdownButtonFormField<String>(
            initialValue: pharmacyId,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: l10n.jobPharmacyLabel,
              helperText: l10n.legalOwnerSelectPharmacy,
            ),
            items: verifiedPharmacies
                .map((p) => DropdownMenuItem(value: p.id, child: Text(p.name)))
                .toList(growable: false),
            validator: (v) => verifiedPharmacies.any((p) => p.id == v)
                ? null
                : l10n.validationRequiredField,
            onChanged: onPharmacyChanged,
          ),
        const SizedBox(height: AppSpacing.lg),
        DropdownButtonFormField<String>(
          initialValue: category,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: l10n.legalCategoryFilter,
            helperText: l10n.legalOwnerCategoryHelper,
          ),
          items: specialties
              .map(
                (s) => DropdownMenuItem(
                  value: s.code,
                  child: Text(
                    s.localizedName(Localizations.localeOf(context).languageCode),
                  ),
                ),
              )
              .toList(growable: false),
          onChanged: (v) => onCategoryChanged(v ?? 'other'),
        ),
        const SizedBox(height: AppSpacing.lg),
        SegmentedButton<String>(
          segments: [
            ButtonSegment(value: 'normal', label: Text(l10n.legalNormal)),
            ButtonSegment(value: 'urgent', label: Text(l10n.legalUrgent)),
          ],
          selected: {urgency},
          onSelectionChanged: (v) => onUrgencyChanged(v.first),
        ),
        if (urgency == 'urgent') ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.legalOwnerUrgentExplanation,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        TextFormField(
          controller: titleController,
          maxLength: 100,
          textInputAction: TextInputAction.next,
          inputFormatters: [_safeTextFormatter],
          onChanged: (_) => onTextChanged(),
          validator: validateTitle,
          decoration: InputDecoration(
            labelText: l10n.legalOwnerTitle,
            hintText: l10n.legalOwnerTitleHint,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        TextFormField(
          controller: descriptionController,
          maxLength: 2000,
          minLines: 5,
          maxLines: 8,
          keyboardType: TextInputType.multiline,
          textInputAction: TextInputAction.newline,
          inputFormatters: [_safeTextFormatter],
          onChanged: (_) => onTextChanged(),
          validator: validateDescription,
          decoration: InputDecoration(
            labelText: l10n.legalOwnerDescription,
            hintText: l10n.legalOwnerDescriptionHint,
            helperText: l10n.legalOwnerPrivacyWarning,
            helperMaxLines: 3,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        TextFormField(
          controller: phoneController,
          keyboardType: TextInputType.phone,
          textDirection: TextDirection.ltr,
          textInputAction: TextInputAction.done,
          maxLength: 11,
          inputFormatters: [_phoneFormatter],
          onChanged: (_) => onTextChanged(),
          validator: validatePhone,
          decoration: InputDecoration(
            labelText: l10n.legalOwnerContactPhoneOptional,
            hintText: l10n.legalOwnerContactPhoneHint,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        AppSectionCard(
          padding: EdgeInsetsDirectional.zero,
          child: ListTile(
            leading: const Icon(Icons.attach_file),
            title: Text(l10n.legalOwnerAttachments),
            subtitle: Text(l10n.legalOwnerAttachmentPickerHint),
            trailing: Text('${state.pageCount}/8'),
            onTap: isPreparingImages ? null : onPickAttachments,
          ),
        ),
        if (isPreparingImages) ...[
          const SizedBox(height: AppSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(l10n.legalOwnerPreparingAttachments),
            ],
          ),
        ],
        if (attachmentFeedback != null && !isPreparingImages) ...[
          const SizedBox(height: AppSpacing.sm),
          LegalAttachmentFeedback(
            message: attachmentFeedback!,
            isError: attachmentFeedbackIsError,
          ),
        ],
        if (state.pageCount > 0) ...[
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final page in context.read<LegalRequestDraftCubit>().stagedPages)
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                      child: Image.memory(
                        context.read<LegalRequestDraftCubit>().stagedPage(page)!,
                        width: 86,
                        height: 86,
                        cacheWidth: 172,
                        cacheHeight: 172,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Positioned(
                      top: 0,
                      right: 0,
                      child: IconButton(
                        onPressed: () => onRemovePage(page),
                        icon: Icon(
                          Icons.close,
                          color: theme.colorScheme.error,
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ],
        const SizedBox(height: AppSpacing.xl),
      ],
    );
  }
}
