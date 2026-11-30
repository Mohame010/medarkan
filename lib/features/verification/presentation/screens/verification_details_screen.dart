import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_button.dart';
import 'package:medarkan/core/widgets/app_loading_skeleton.dart';
import 'package:medarkan/core/widgets/app_snack_bar.dart';
import 'package:medarkan/core/widgets/app_state_view.dart';
import 'package:medarkan/core/widgets/app_text_field.dart';
import 'package:medarkan/core/widgets/screen_wrapper.dart';
import 'package:medarkan/features/verification/domain/entities/verification_document_type.dart';
import 'package:medarkan/features/verification/presentation/cubit/verification_details_cubit.dart';
import 'package:medarkan/features/verification/presentation/widgets/document_type_selector.dart';
import 'package:medarkan/features/verification/presentation/widgets/syndicate_branch_dropdown.dart';
import 'package:medarkan/features/verification/presentation/widgets/verification_card.dart';
import 'package:medarkan/features/verification/presentation/widgets/verification_expiry_date_tile.dart';
import 'package:medarkan/features/verification/presentation/widgets/verification_practitioner_summary_card.dart';
import 'package:medarkan/features/verification/presentation/widgets/verification_step_header.dart';

class VerificationDetailsScreen extends StatefulWidget {
  const VerificationDetailsScreen({required this.onStarted, super.key});

  final ValueChanged<VerificationDocument> onStarted;

  @override
  State<VerificationDetailsScreen> createState() =>
      _VerificationDetailsScreenState();
}

class _VerificationDetailsScreenState extends State<VerificationDetailsScreen> {
  final _registrationController = TextEditingController();
  final _expiryYearController = TextEditingController();
  DateTime? _expiryDate;
  VerificationDocumentType _type = VerificationDocumentType.syndicateCard;
  int? _branchId;
  bool _consent = false;
  bool _didPrefill = false;
  int? _proofYear;

  String _failureMessage(BuildContext context, String code) {
    final l10n = context.l10n;
    return switch (code) {
      'unknown_reference' => l10n.validationRequiredField,
      'invalid_registration_number' => l10n.errorInvalidLicenseNumber,
      'invalid_expiry' => l10n.validationYearInvalid,
      'consent_required' => l10n.validationRequiredField,
      'request_pending' => l10n.badgePending,
      'too_many_attempts' => l10n.errorRateLimit,
      _ => l10n.unexpectedError,
    };
  }

  String? _validationMessage(BuildContext context, String? code) {
    if (code == null) return null;
    return switch (code) {
      'validationRequiredField' => context.l10n.validationRequiredField,
      'validationYearInvalid' => context.l10n.validationYearInvalid,
      _ => context.l10n.unexpectedError,
    };
  }

  @override
  void dispose() {
    _registrationController.dispose();
    _expiryYearController.dispose();
    super.dispose();
  }

  void _prefill(VerificationDetailsReady state) {
    if (_didPrefill) return;
    _didPrefill = true;
    _type = state.initialType;
    if (_type == VerificationDocumentType.consultantBar) {
      _proofYear = state.request?.claimedExpiryYear ?? DateTime.now().year;
    }
    final request = state.request;
    if (request == null) return;
    _type = request.documentType;
    _registrationController.text = request.registrationNumber ?? '';
    _branchId = request.branchId;
    _expiryDate = request.claimedExpiryDate;
    if (request.claimedExpiryYear != null) {
      _expiryYearController.text = request.claimedExpiryYear.toString();
    }
  }

  Future<void> _chooseExpiry() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      firstDate: now,
      lastDate: DateTime(now.year + 20),
      initialDate: _expiryDate ?? now,
    );
    if (!mounted || date == null) return;
    setState(() => _expiryDate = date);
  }

  void _onSubmit() {
    final isSyndicateCard = _type.requiresSyndicateDetails;
    final document = VerificationDocument(
      type: _type,
      registrationNumber: isSyndicateCard
          ? _registrationController.text.trim()
          : null,
      branchId: isSyndicateCard ? _branchId : null,
      claimedExpiryDate: isSyndicateCard ? _expiryDate : null,
      claimedExpiryYear: _type == VerificationDocumentType.consultantBar
          ? _proofYear
          : isSyndicateCard
          ? null
          : int.tryParse(_expiryYearController.text.trim()),
    );

    context.read<VerificationDetailsCubit>().submit(
      document: document,
      consent: _consent,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return BlocConsumer<VerificationDetailsCubit, VerificationDetailsState>(
      listener: (context, state) {
        if (state is VerificationDetailsReady) _prefill(state);
        if (state is VerificationDetailsSuccess && context.mounted) {
          widget.onStarted(state.document);
        }
        if (state is VerificationDetailsFailure) {
          AppSnackBar.error(context, _failureMessage(context, state.code));
        }
      },
      builder: (context, state) {
        if (state is VerificationDetailsLoading ||
            state is VerificationDetailsInitial) {
          return ScreenWrapper(
            appBar: AppBar(title: Text(l10n.verificationTitle)),
            child: const AppLoadingSkeleton(rows: 4),
          );
        }
        if (state is VerificationDetailsSuccess) {
          return const Scaffold(body: SizedBox.shrink());
        }
        if (state is VerificationDetailsFailure) {
          return ScreenWrapper(
            appBar: AppBar(title: Text(l10n.verificationTitle)),
            child: AppStateView(
              icon: Icons.error_outline_rounded,
              title: l10n.verificationTitle,
              body: _failureMessage(context, state.code),
            ),
          );
        }

        final ready = state as VerificationDetailsReady;
        final isSyndicateCard = _type.requiresSyndicateDetails;
        final isConsultant = _type == VerificationDocumentType.consultantBar;

        return ScreenWrapper(
          appBar: AppBar(title: Text(l10n.verificationTitle)),
          bottomNavigationBar: AppButton(
            text: l10n.verificationNext,
            onPressed: !_consent ? null : _onSubmit,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              VerificationStepHeader(
                currentStep: 2,
                totalSteps: 3,
                stepTitle: l10n.verificationStep2Title,
                stepIcon: Icons.badge_outlined,
              ),
              VerificationPractitionerSummaryCard(fullName: ready.fullName),
              const SizedBox(height: AppSpacing.lg),
              if (!isConsultant) ...[
                VerificationCard(
                  title: l10n.verificationDocTypeCardTitle,
                  icon: Icons.description_outlined,
                  child: DocumentTypeSelector(
                    selectedType: _type,
                    allowedTypes: ready.allowedTypes,
                    onChanged: (newType) => setState(() => _type = newType),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
              VerificationCard(
                title: l10n.verificationLicenseCardTitle,
                icon: Icons.fact_check_outlined,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (isSyndicateCard) ...[
                      AppTextField(
                        controller: _registrationController,
                        label: l10n.verificationRegistrationNumberLabel,
                        hintText: l10n.verificationRegistrationNumberHint,
                        sublabel: l10n.verificationRegistrationNumberSublabel,
                        prefixIcon: const Icon(Icons.pin_outlined),
                        keyboardType: TextInputType.number,
                        textDirection: TextDirection.ltr,
                        isRequired: true,
                        errorText: _validationMessage(
                          context,
                          ready.registrationError,
                        ),
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      SyndicateBranchDropdown(
                        branches: ready.branches,
                        selectedBranchId: _branchId,
                        onChanged: (value) => setState(() => _branchId = value),
                        errorText: _validationMessage(
                          context,
                          ready.branchError,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      VerificationExpiryDateTile(
                        expiryDate: _expiryDate,
                        onTap: _chooseExpiry,
                        errorText: _validationMessage(
                          context,
                          ready.expiryError,
                        ),
                      ),
                    ] else if (isConsultant) ...[
                      DropdownButtonFormField<int>(
                        initialValue: _proofYear,
                        decoration: InputDecoration(
                          labelText: l10n.consultantProofYearLabel,
                          errorText: _validationMessage(
                            context,
                            ready.expiryError,
                          ),
                        ),
                        items: [DateTime.now().year, DateTime.now().year - 1]
                            .map(
                              (year) => DropdownMenuItem(
                                value: year,
                                child: Text(year.toString()),
                              ),
                            )
                            .toList(growable: false),
                        onChanged: (year) => setState(() => _proofYear = year),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(l10n.consultantProofYearHint),
                    ] else ...[
                      AppTextField(
                        controller: _expiryYearController,
                        label: l10n.verificationExpiryYearLabel,
                        hintText: l10n.verificationExpiryYearHint,
                        prefixIcon: const Icon(Icons.calendar_today_outlined),
                        keyboardType: TextInputType.number,
                        textDirection: TextDirection.ltr,
                        isRequired: true,
                        errorText: _validationMessage(
                          context,
                          ready.expiryError,
                        ),
                        textInputAction: TextInputAction.done,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              VerificationCard(
                title: l10n.verificationConsentTitle,
                icon: Icons.policy_outlined,
                child: CheckboxListTile(
                  value: _consent,
                  onChanged: (value) =>
                      setState(() => _consent = value ?? false),
                  title: Text(
                    l10n.verificationDetailsConsentLabel,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
