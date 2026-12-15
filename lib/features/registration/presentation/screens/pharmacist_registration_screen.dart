import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/router/app_routes.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/utils/phone_normalizer.dart';
import 'package:medarkan/core/utils/password_policy.dart';
import 'package:medarkan/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:medarkan/features/registration/presentation/widgets/registration_password_fields.dart';
import 'package:medarkan/core/widgets/app_button.dart';
import 'package:medarkan/core/widgets/app_snack_bar.dart';
import 'package:medarkan/core/widgets/screen_wrapper.dart';
import 'package:medarkan/features/auth/domain/entities/otp_target.dart';
import 'package:medarkan/features/registration/domain/entities/registration_otp_method.dart';
import 'package:medarkan/features/registration/presentation/cubit/pharmacist_registration_cubit.dart';
import 'package:medarkan/features/registration/presentation/cubit/pharmacist_registration_state.dart';
import 'package:medarkan/features/registration/presentation/widgets/pharmacist_form_fields.dart';
import 'package:medarkan/features/registration/presentation/widgets/registration_otp_method_sheet.dart';

class PharmacistRegistrationScreen extends StatefulWidget {
  const PharmacistRegistrationScreen({super.key});

  @override
  State<PharmacistRegistrationScreen> createState() =>
      _PharmacistRegistrationScreenState();
}

class _PharmacistRegistrationScreenState
    extends State<PharmacistRegistrationScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _passwordError = false;
  final _emailFocusNode = FocusNode();
  late final Map<String, GlobalKey> _fieldKeys = {
    'name': GlobalKey(),
    'phone': GlobalKey(),
    'email': GlobalKey(),
    'governorate': GlobalKey(),
    'university': GlobalKey(),
    'year': GlobalKey(),
  };
  String? _highlightedField;
  int _highlightRequest = 0;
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

  Future<void> _submit(PharmacistRegistrationCubit cubit) async {
    if (!PasswordPolicy.isValid(_passwordController.text) ||
        _passwordController.text != _confirmPasswordController.text) {
      setState(() => _passwordError = true);
      return;
    }
    setState(() => _passwordError = false);
    final isValid = cubit.validateFields(
      fullName: _nameController.text,
      rawPhone: _phoneController.text,
    );

    if (!mounted) return;

    if (!isValid) {
      final state = cubit.state;
      final firstInvalid = [
        if (state.nameError != null) 'name',
        if (state.phoneError != null) 'phone',
        if (state.governorateError != null) 'governorate',
        if (state.universityError != null) 'university',
        if (state.yearError != null) 'year',
      ].firstOrNull;
      if (firstInvalid != null) {
        await _highlightAndReveal(firstInvalid);
      }
      return;
    }

    final method = await showRegistrationOtpMethodSheet(
      context,
      password: _passwordController.text,
      confirmation: _confirmPasswordController.text,
    );
    if (!mounted || method == null) return;
    final email = _emailController.text.trim().toLowerCase();
    if (method == RegistrationOtpMethod.email && email.isEmpty) {
      _emailFocusNode.requestFocus();
      await _highlightAndReveal('email');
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

  Future<void> _highlightAndReveal(String fieldKey) async {
    final globalKey = _fieldKeys[fieldKey];
    if (globalKey == null) return;
    final request = ++_highlightRequest;
    setState(() => _highlightedField = fieldKey);
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted || request != _highlightRequest) return;

    final targetContext = globalKey.currentContext;
    if (targetContext != null && targetContext.mounted) {
      await Scrollable.ensureVisible(
        targetContext,
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeInOut,
        alignment: 0.18,
      );
    }
    await Future<void>.delayed(const Duration(milliseconds: 1000));
    if (mounted && request == _highlightRequest) {
      setState(() => _highlightedField = null);
    }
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
    final cubit = context.read<PharmacistRegistrationCubit>();

    return BlocConsumer<
      PharmacistRegistrationCubit,
      PharmacistRegistrationState
    >(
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
          appBar: AppBar(title: Text(l10n.registerPharmacistTitle)),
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
            children: [
              PharmacistFormFields(
                state: state,
                cubit: cubit,
                nameController: _nameController,
                phoneController: _phoneController,
                emailController: _emailController,
                emailFocusNode: _emailFocusNode,
                fieldKeys: _fieldKeys,
                highlightedField: _highlightedField,
                resolveError: (k) => _resolveErrorMessage(context, k),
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
