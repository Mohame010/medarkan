import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_button.dart';
import 'package:medarkan/core/widgets/app_text_field.dart';
import 'package:medarkan/core/widgets/screen_wrapper.dart';
import 'package:medarkan/features/pharmacies/domain/entities/pharmacy_verification.dart';
import 'package:medarkan/features/pharmacies/presentation/cubit/pharmacy_verification_cubit.dart';
import 'package:medarkan/features/pharmacies/presentation/cubit/pharmacy_verification_state.dart';
import 'package:medarkan/features/pharmacies/presentation/utils/pharmacy_l10n.dart';
import 'package:medarkan/features/verification/presentation/widgets/verification_card.dart';
import 'package:medarkan/features/verification/presentation/widgets/verification_step_header.dart';

class PharmacyVerificationDetailsScreen extends StatefulWidget {
  const PharmacyVerificationDetailsScreen({required this.onStarted, super.key});
  final VoidCallback onStarted;

  @override
  State<PharmacyVerificationDetailsScreen> createState() =>
      _PharmacyVerificationDetailsScreenState();
}

class _PharmacyVerificationDetailsScreenState
    extends State<PharmacyVerificationDetailsScreen> {
  final _name = TextEditingController();
  final _focus = FocusNode();
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (!_focus.hasFocus && mounted) {
        context.read<PharmacyVerificationCubit>().validateApplicantName();
      }
    });
  }

  @override
  void dispose() {
    _name.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<PharmacyVerificationCubit, PharmacyVerificationState>(
        builder: (context, state) {
          if (!_initialized && state.pharmacy != null) {
            _initialized = true;
            _name.text = state.applicantName;
          }
          final l10n = context.l10n;
          final cubit = context.read<PharmacyVerificationCubit>();
          final busy = state.status == PharmacyVerificationStatus.starting;
          return ScreenWrapper(
            appBar: AppBar(title: Text(l10n.pharmacyVerificationTitle)),
            bottomNavigationBar: AppButton(
              text: l10n.verificationContinue,
              isLoading: busy,
              onPressed: busy
                  ? null
                  : () async {
                      cubit.setApplicantName(_name.text);
                      if (await cubit.startOrResume() && context.mounted) {
                        widget.onStarted();
                      }
                    },
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                VerificationStepHeader(
                  currentStep: 2,
                  totalSteps: 3,
                  stepTitle: l10n.pharmacyVerificationStepDetails,
                  stepIcon: Icons.badge_outlined,
                ),
                VerificationCard(
                  title: l10n.pharmacyApplicantRelationLabel,
                  child: RadioGroup<PharmacyApplicantRelation>(
                    groupValue: state.relation,
                    onChanged: (value) {
                      if (value == null) return;
                      cubit.setRelation(value);
                      _name.text = cubit.state.applicantName;
                    },
                    child: Column(
                      children: PharmacyApplicantRelation.values
                          .map((relation) {
                            final (title, body) = _relationText(l10n, relation);
                            return RadioListTile<PharmacyApplicantRelation>(
                              value: relation,
                              title: Text(title),
                              subtitle: Text(body),
                            );
                          })
                          .toList(growable: false),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),
                VerificationCard(
                  title: l10n.pharmacyApplicantIdTypeLabel,
                  child: SegmentedButton<PharmacyApplicantIdType>(
                    segments: [
                      ButtonSegment(
                        value: PharmacyApplicantIdType.syndicateCard,
                        label: Text(l10n.pharmacyIdTypeSyndicateCard),
                      ),
                      ButtonSegment(
                        value: PharmacyApplicantIdType.nationalId,
                        label: Text(l10n.pharmacyIdTypeNationalId),
                      ),
                    ],
                    selected: {state.idType},
                    onSelectionChanged: (selection) =>
                        cubit.setIdType(selection.single),
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),
                AppTextField(
                  controller: _name,
                  focusNode: _focus,
                  label: l10n.pharmacyApplicantNameLabel,
                  hintText: l10n.pharmacyApplicantNameHint,
                  helperText: l10n.pharmacyApplicantNameHelper,
                  errorText: state.nameError == null
                      ? null
                      : pharmacyErrorMessage(l10n, state.nameError),
                  onChanged: cubit.setApplicantName,
                  textInputAction: TextInputAction.done,
                  textCapitalization: TextCapitalization.words,
                ),
                if (state.errorCode != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    pharmacyErrorMessage(l10n, state.errorCode),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      );

  (String, String) _relationText(
    dynamic l10n,
    PharmacyApplicantRelation relation,
  ) => switch (relation) {
    PharmacyApplicantRelation.licenseHolder => (
      l10n.pharmacyRelationLicenseHolder,
      l10n.pharmacyRelationLicenseHolderBody,
    ),
    PharmacyApplicantRelation.manager => (
      l10n.pharmacyRelationManager,
      l10n.pharmacyRelationManagerBody,
    ),
    PharmacyApplicantRelation.lesseePartner => (
      l10n.pharmacyRelationLesseePartner,
      l10n.pharmacyRelationLesseePartnerBody,
    ),
  };
}
