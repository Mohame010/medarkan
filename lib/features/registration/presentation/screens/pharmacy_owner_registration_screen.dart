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
import 'package:medarkan/features/registration/presentation/cubit/pharmacist_registration_state.dart';
import 'package:medarkan/features/registration/presentation/cubit/pharmacy_owner_registration_cubit.dart';
import 'package:medarkan/features/registration/presentation/cubit/pharmacy_owner_registration_state.dart';
import 'package:medarkan/features/registration/presentation/widgets/pharmacy_owner_form_fields.dart';
import 'package:medarkan/features/registration/presentation/widgets/registration_otp_method_sheet.dart';

class PharmacyOwnerRegistrationScreen extends StatefulWidget {
  const PharmacyOwnerRegistrationScreen({super.key});

  @override
  State<PharmacyOwnerRegistrationScreen> createState() =>
      _PharmacyOwnerRegistrationScreenState();
}

class _PharmacyOwnerRegistrationScreenState
    extends State<PharmacyOwnerRegistrationScreen> {
  final _pharmacyNameController = TextEditingController();
  final _licenseHolderController = TextEditingController();
  final _managerNameController = TextEditingController();
  final _licenseNumberController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _passwordError = false;
  final _emailFocusNode = FocusNode();
  late final Map<String, GlobalKey> _fieldKeys = {
    'pharmacyName': GlobalKey(),
    'licenseHolderName': GlobalKey(),
    'managerName': GlobalKey(),
    'licenseNumber': GlobalKey(),
    'governorate': GlobalKey(),
    'address': GlobalKey(),
    'phone': GlobalKey(),
    'email': GlobalKey(),
  };
  String? _highlightedField;
  int _highlightRequest = 0;
  RegistrationOtpMethod _otpMethod = RegistrationOtpMethod.phone;

  @override
  void dispose() {
    _pharmacyNameController.dispose();
    _licenseHolderController.dispose();
    _managerNameController.dispose();
    _licenseNumberController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _emailFocusNode.dispose();
    super.dispose();
  }

  Future<void> _submit(PharmacyOwnerRegistrationCubit cubit) async {
    if (!PasswordPolicy.isValid(_passwordController.text) ||
        _passwordController.text != _confirmPasswordController.text) {
      setState(() => _passwordError = true);
      return;
    }
    setState(() => _passwordError = false);
    final isValid = cubit.validateFields(
      pharmacyName: _pharmacyNameController.text,
      licenseHolderName: _licenseHolderController.text,
      managerName: _managerNameController.text,
      licenseNumber: _licenseNumberController.text,
      address: _addressController.text,
      rawPhone: _phoneController.text,
    );

    if (!mounted) return;

    if (!isValid) {
      final state = cubit.state;
      final firstInvalid = [
        if (state.pharmacyNameError != null) 'pharmacyName',
        if (state.licenseHolderNameError != null) 'licenseHolderName',
        if (state.managerNameError != null) 'managerName',
        if (state.licenseNumberError != null) 'licenseNumber',
        if (state.governorateError != null) 'governorate',
        if (state.addressError != null) 'address',
        if (state.phoneError != null) 'phone',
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
      pharmacyName: _pharmacyNameController.text,
      licenseHolderName: _licenseHolderController.text,
      managerName: _managerNameController.text,
      licenseNumber: _licenseNumberController.text,
      address: _addressController.text,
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
      'validationLicenseInvalid' => l10n.validationLicenseInvalid,
      'validationAddressMinLength' => l10n.validationAddressMinLength,
      _ => key,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<PharmacyOwnerRegistrationCubit>();

    return BlocConsumer<
      PharmacyOwnerRegistrationCubit,
      PharmacyOwnerRegistrationState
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
          appBar: AppBar(title: Text(l10n.registerOwnerTitle)),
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
              PharmacyOwnerFormFields(
                state: state,
                cubit: cubit,
                pharmacyNameController: _pharmacyNameController,
                licenseHolderController: _licenseHolderController,
                managerNameController: _managerNameController,
                licenseNumberController: _licenseNumberController,
                addressController: _addressController,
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
