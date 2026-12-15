import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medarkan/core/l10n/cubit/locale_cubit.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/router/app_routes.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/utils/phone_normalizer.dart';
import 'package:medarkan/core/utils/password_policy.dart';
import 'package:medarkan/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:medarkan/features/registration/presentation/widgets/registration_password_fields.dart';
import 'package:medarkan/core/utils/egyptian_phone_input_formatter.dart';
import 'package:medarkan/core/widgets/app_button.dart';
import 'package:medarkan/core/widgets/app_snack_bar.dart';
import 'package:medarkan/core/widgets/app_text_field.dart';
import 'package:medarkan/core/widgets/screen_wrapper.dart';
import 'package:medarkan/features/auth/domain/entities/otp_target.dart';
import 'package:medarkan/features/lookups/domain/entities/governorate.dart';
import 'package:medarkan/features/registration/domain/entities/registration_otp_method.dart';
import 'package:medarkan/features/registration/presentation/cubit/intern_registration_cubit.dart';
import 'package:medarkan/features/registration/presentation/cubit/intern_registration_state.dart';
import 'package:medarkan/features/registration/presentation/cubit/pharmacist_registration_state.dart';
import 'package:medarkan/features/registration/presentation/widgets/registration_dropdown_field.dart';
import 'package:medarkan/features/registration/presentation/widgets/registration_otp_method_sheet.dart';
import 'package:medarkan/features/registration/presentation/widgets/registration_validation_highlight.dart';
import 'package:medarkan/features/registration/presentation/widgets/university_search_field.dart';

class InternRegistrationScreen extends StatefulWidget {
  const InternRegistrationScreen({super.key});

  @override
  State<InternRegistrationScreen> createState() =>
      _InternRegistrationScreenState();
}

class _InternRegistrationScreenState extends State<InternRegistrationScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _passwordError = false;
  final _emailFocusNode = FocusNode();
  final _emailFieldKey = GlobalKey();
  String? _highlightedField;
  RegistrationOtpMethod _otpMethod = RegistrationOtpMethod.phone;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _emailFocusNode.dispose();
    super.dispose();
  }

  Future<void> _submit(InternRegistrationCubit cubit) async {
    if (!PasswordPolicy.isValid(_passwordController.text) ||
        _passwordController.text != _confirmPasswordController.text) {
      setState(() => _passwordError = true);
      return;
    }
    setState(() => _passwordError = false);
    final method = await showRegistrationOtpMethodSheet(
      context,
      password: _passwordController.text,
      confirmation: _confirmPasswordController.text,
    );
    if (!mounted || method == null) return;
    final email = _emailController.text.trim().toLowerCase();
    if (method == RegistrationOtpMethod.email && email.isEmpty) {
      setState(() => _highlightedField = 'email');
      _emailFocusNode.requestFocus();
      await WidgetsBinding.instance.endOfFrame;
      final target = _emailFieldKey.currentContext;
      if (target != null && target.mounted) {
        await Scrollable.ensureVisible(target, alignment: 0.2);
      }
      return;
    }
    _otpMethod = method;
    await cubit.submit(
      fullName: _nameController.text,
      rawPhone: _phoneController.text,
      email: email.isEmpty ? null : email,
      otpMethod: method,
      password: _passwordController.text,
    );
  }

  String? _resolveErrorMessage(BuildContext context, String? key) {
    if (key == null) return null;
    final l10n = context.l10n;
    return switch (key) {
      'validationNameMinWords' => l10n.validationNameMinWords,
      'validationPhoneInvalid' => l10n.validationPhoneInvalid,
      'already_registered' => l10n.errorAlreadyRegistered,
      'validationRequiredField' => l10n.validationRequiredField,
      'validationYearInvalid' => l10n.validationYearInvalid,
      _ => key,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<InternRegistrationCubit>();
    final langCode = context.read<LocaleCubit>().state.locale.languageCode;
    final currentYear = DateTime.now().year;
    final years = [
      currentYear - 1,
      currentYear,
      currentYear + 1,
      currentYear + 2,
    ];

    return BlocConsumer<InternRegistrationCubit, InternRegistrationState>(
      listener: (context, state) {
        if (state.status == RegistrationFormStatus.success) {
          if (_otpMethod == RegistrationOtpMethod.none) {
            context.read<AuthCubit>().refreshRoles().then((_) {
              if (context.mounted) context.go(AppRoutes.home);
            });
            return;
          }
          final normalized = PhoneNormalizer.normalize(_phoneController.text);
          final email = _emailController.text.trim().toLowerCase();
          if (_otpMethod == RegistrationOtpMethod.email && email.isNotEmpty) {
            context.push(
              Uri(
                path: AppRoutes.otpVerification,
                queryParameters: {'email': email},
              ).toString(),
              extra: EmailTarget(email),
            );
          } else if (normalized != null && context.mounted) {
            context.push(
              Uri(
                path: AppRoutes.otpVerification,
                queryParameters: {'phone': normalized},
              ).toString(),
              extra: PhoneTarget(normalized),
            );
          }
        } else if (state.status == RegistrationFormStatus.failure &&
            state.errorMessage != null) {
          AppSnackBar.error(context, state.errorMessage!);
        }
      },
      builder: (context, state) {
        return ScreenWrapper(
          appBar: AppBar(title: Text(l10n.registerInternTitle)),
          bottomNavigationBar: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppButton(
                text: l10n.createAccountButton,
                isLoading: state.isLoading,
                onPressed: state.isLoading ? null : () => _submit(cubit),
              ),
              const SizedBox(height: AppSpacing.xs),
              TextButton(
                onPressed: () {
                  cubit.clearDraft();
                  context.pushReplacement(AppRoutes.phoneLogin);
                },
                child: Text(l10n.alreadyHaveAccount),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                controller: _nameController,
                label: l10n.fullNameLabel,
                hintText: 'مثال: عبدالله محمد جمال الحسيني',
                sublabel: l10n.fullNameHintIntern,
                prefixIcon: const Icon(Icons.person_outline),
                isRequired: true,
                errorText: _resolveErrorMessage(context, state.nameError),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                controller: _phoneController,
                label: l10n.phoneLabel,
                hintText: l10n.phoneHint,
                prefixIcon: const Icon(Icons.phone_outlined),
                keyboardType: TextInputType.phone,
                inputFormatters: [EgyptianPhoneInputFormatter()],
                maxLength: 13,
                textDirection: TextDirection.ltr,
                isRequired: true,
                errorText: _resolveErrorMessage(context, state.phoneError),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: AppSpacing.md),
              RegistrationValidationHighlight(
                key: _emailFieldKey,
                highlighted: _highlightedField == 'email',
                child: AppTextField(
                  controller: _emailController,
                  focusNode: _emailFocusNode,
                  label: l10n.emailOptionalLabel,
                  hintText: l10n.emailOptionalHint,
                  prefixIcon: const Icon(Icons.email_outlined),
                  keyboardType: TextInputType.emailAddress,
                  textDirection: TextDirection.ltr,
                  textInputAction: TextInputAction.done,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              RegistrationDropdownField<Governorate>(
                label: l10n.governorateLabel,
                hintText: l10n.selectGovernorate,
                value: state.selectedGovernorate,
                items: state.governorates,
                itemLabel: (g) => g.localizedName(langCode),
                onChanged: cubit.selectGovernorate,
                prefixIcon: const Icon(Icons.map_outlined),
                errorText: _resolveErrorMessage(
                  context,
                  state.governorateError,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              UniversitySearchField(
                value: state.selectedUniversity,
                universities: state.universities,
                errorText: _resolveErrorMessage(context, state.universityError),
                onChanged: cubit.selectUniversity,
              ),
              const SizedBox(height: AppSpacing.md),
              RegistrationDropdownField<int>(
                label: l10n.expectedGraduationYearLabel,
                hintText: l10n.expectedGraduationYearHint,
                value: state.selectedGraduationYear,
                items: years,
                itemLabel: (y) => y.toString(),
                onChanged: cubit.selectGraduationYear,
                prefixIcon: const Icon(Icons.calendar_today_outlined),
                errorText: _resolveErrorMessage(context, state.yearError),
              ),
              RegistrationPasswordFields(
                password: _passwordController,
                confirmPassword: _confirmPasswordController,
                invalid: _passwordError,
              ),
            ],
          ),
        );
      },
    );
  }
}
