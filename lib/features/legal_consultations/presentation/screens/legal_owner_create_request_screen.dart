import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/utils/phone_normalizer.dart';
import 'package:medarkan/core/widgets/app_button.dart';
import 'package:medarkan/core/widgets/app_snack_bar.dart';
import 'package:medarkan/core/widgets/screen_wrapper.dart';
import 'package:medarkan/features/jobs/domain/entities/job_validation.dart';
import 'package:medarkan/features/legal_consultations/presentation/cubit/legal_owner_cubits.dart';
import 'package:medarkan/features/legal_consultations/presentation/utils/legal_owner_memory_holder.dart';
import 'package:medarkan/features/legal_consultations/presentation/widgets/legal_owner_attachment_picker.dart';
import 'package:medarkan/features/legal_consultations/presentation/widgets/legal_owner_attachment_widgets.dart';
import 'package:medarkan/features/legal_consultations/presentation/widgets/legal_owner_create_form_fields.dart';
import 'package:medarkan/features/lookups/domain/entities/legal_specialty.dart';
import 'package:medarkan/features/pharmacies/domain/entities/pharmacy.dart';

class LegalOwnerCreateRequestScreen extends StatefulWidget {
  const LegalOwnerCreateRequestScreen({
    required this.holder,
    required this.specialties,
    required this.pharmacies,
    this.targetConsultantId,
    super.key,
  });

  final LegalOwnerMemoryHolder holder;
  final List<LegalSpecialty> specialties;
  final List<Pharmacy> pharmacies;
  final String? targetConsultantId;

  @override
  State<LegalOwnerCreateRequestScreen> createState() =>
      _LegalOwnerCreateRequestScreenState();
}

class _LegalOwnerCreateRequestScreenState
    extends State<LegalOwnerCreateRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _phone = TextEditingController();
  String _category = 'other';
  String _urgency = 'normal';
  String? _pharmacyId;
  bool _isPreparingImages = false;
  String? _attachmentFeedback;
  bool _attachmentFeedbackIsError = false;

  bool get _hasValidTitle {
    final value = _title.text.trim();
    return value.length >= 5 &&
        value.length <= 100 &&
        !JobValidation.containsContactInfo(value);
  }

  bool get _hasValidDescription {
    final value = _description.text.trim();
    return value.length >= 20 &&
        value.length <= 2000 &&
        !JobValidation.containsContactInfo(value);
  }

  bool get _hasValidPhone {
    final value = _phone.text.trim();
    return value.isEmpty ||
        (value.length == 11 && PhoneNormalizer.normalize(value) != null);
  }

  bool get _canPublish =>
      _hasValidTitle &&
      _hasValidDescription &&
      _hasValidPhone &&
      _verifiedPharmacies.any((p) => p.id == _pharmacyId) &&
      !_isPreparingImages;

  List<Pharmacy> get _verifiedPharmacies => widget.pharmacies
      .where((p) => p.status == 'verified')
      .toList(growable: false);

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocConsumer<LegalRequestDraftCubit, LegalRequestDraftState>(
    listener: (context, state) {
      if (state.errorCode != null) {
        AppSnackBar.error(
          context,
          state.errorCode == 'pharmacy_required'
              ? context.l10n.legalOwnerSelectPharmacy
              : state.errorCode!,
        );
      }
      if (state.published) {
        AppSnackBar.success(context, context.l10n.legalOwnerPublishSuccess);
        Navigator.of(context).pop();
      }
    },
    builder: (context, state) => ScreenWrapper(
      appBar: AppBar(title: Text(context.l10n.legalOwnerNewRequest)),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppButton(
            text: context.l10n.legalOwnerPublish,
            isLoading: state.status == LegalOwnerLoad.loading,
            onPressed: _canPublish ? () => _createUploadPublish(context) : null,
          ),
          if (!_canPublish && state.status != LegalOwnerLoad.loading) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              context.l10n.legalOwnerPublishDisabledHint,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: LegalOwnerCreateFormFields(
          state: state,
          verifiedPharmacies: _verifiedPharmacies,
          specialties: widget.specialties,
          pharmacyId: _pharmacyId,
          category: _category,
          urgency: _urgency,
          titleController: _title,
          descriptionController: _description,
          phoneController: _phone,
          isPreparingImages: _isPreparingImages,
          attachmentFeedback: _attachmentFeedback,
          attachmentFeedbackIsError: _attachmentFeedbackIsError,
          validateTitle: _validateTitle,
          validateDescription: _validateDescription,
          validatePhone: _validatePhone,
          onPharmacyChanged: (v) => setState(() => _pharmacyId = v),
          onCategoryChanged: (v) => setState(() => _category = v),
          onUrgencyChanged: (v) => setState(() => _urgency = v),
          onTextChanged: () => setState(() {}),
          onPickAttachments: _chooseImageSource,
          onRemovePage: (page) async {
            await context.read<LegalRequestDraftCubit>().removePage(page);
            if (mounted) setState(() {});
          },
        ),
      ),
    ),
  );

  String? _validateTitle(String? raw) {
    final value = raw?.trim() ?? '';
    if (value.isEmpty) return context.l10n.validationRequiredField;
    if (value.length < 5) return context.l10n.legalOwnerTitleLengthError;
    if (JobValidation.containsContactInfo(value)) {
      return context.l10n.legalErrorContactInfo;
    }
    return null;
  }

  String? _validateDescription(String? raw) {
    final value = raw?.trim() ?? '';
    if (value.isEmpty) return context.l10n.validationRequiredField;
    if (value.length < 20) return context.l10n.legalOwnerDescriptionLengthError;
    if (JobValidation.containsContactInfo(value)) {
      return context.l10n.legalErrorContactInfo;
    }
    return null;
  }

  String? _validatePhone(String? raw) {
    final value = raw?.trim() ?? '';
    if (value.isEmpty) return null;
    return value.length != 11 || PhoneNormalizer.normalize(value) == null
        ? context.l10n.validationPhoneInvalid
        : null;
  }

  Future<void> _chooseImageSource() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (_) => const LegalImageSourceSheet(),
    );
    if (source == null || !mounted) return;
    final result = await LegalOwnerAttachmentPicker.pickImages(
      context,
      source: source,
      onPreparingStart: () {
        if (mounted) {
          setState(() {
            _isPreparingImages = true;
            _attachmentFeedback = null;
          });
        }
      },
      onPreparingEnd: () {
        if (mounted) setState(() => _isPreparingImages = false);
      },
    );
    if (result != null && mounted) {
      setState(() {
        _attachmentFeedback = result.message;
        _attachmentFeedbackIsError = result.isError;
      });
    }
  }

  Future<void> _createUploadPublish(BuildContext context) async {
    final cubit = context.read<LegalRequestDraftCubit>();
    if (!(_formKey.currentState?.validate() ?? false) || !_canPublish) return;
    final ok = await cubit.create(
      category: _category,
      urgency: _urgency,
      title: _title.text,
      description: _description.text,
      pharmacyId: _pharmacyId,
      consultantId: widget.targetConsultantId,
      contactPhone: PhoneNormalizer.normalize(_phone.text.trim()),
    );
    if (!ok || !context.mounted) return;
    if (cubit.stagedPages.isNotEmpty) {
      final uploaded = await cubit.uploadStagedPages();
      if (!uploaded || !context.mounted) return;
    }
    await cubit.publish();
  }
}
