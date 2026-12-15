import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/router/app_routes.dart';
import 'package:medarkan/core/utils/phone_normalizer.dart';
import 'package:medarkan/core/utils/password_policy.dart';
import 'package:medarkan/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:medarkan/core/widgets/app_button.dart';
import 'package:medarkan/core/widgets/app_snack_bar.dart';
import 'package:medarkan/core/widgets/screen_wrapper.dart';
import 'package:medarkan/features/auth/domain/entities/otp_target.dart';
import 'package:medarkan/features/registration/domain/entities/registration_otp_method.dart';
import 'package:medarkan/features/registration/presentation/cubit/legal_consultant_registration_cubit.dart';
import 'package:medarkan/features/registration/presentation/cubit/legal_consultant_registration_state.dart';
import 'package:medarkan/features/registration/presentation/cubit/pharmacist_registration_state.dart';
import 'package:medarkan/features/registration/presentation/utils/legal_registration_l10n.dart';
import 'package:medarkan/features/registration/presentation/widgets/legal_consultant_form_fields.dart';
import 'package:medarkan/features/registration/presentation/widgets/registration_otp_method_sheet.dart';
import 'package:medarkan/features/registration/presentation/widgets/registration_password_fields.dart';

class LegalConsultantRegistrationScreen extends StatefulWidget {
  const LegalConsultantRegistrationScreen({super.key});

  @override
  State<LegalConsultantRegistrationScreen> createState() =>
      _LegalConsultantRegistrationScreenState();
}

class _LegalConsultantRegistrationScreenState
    extends State<LegalConsultantRegistrationScreen> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _emailFocusNode = FocusNode();
  final _barNumber = TextEditingController();
  final _bio = TextEditingController();
  final _rate = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();
  bool _passwordError = false;
  late final Map<String, GlobalKey> _fieldKeys = {
    'name': GlobalKey(),
    'phone': GlobalKey(),
    'email': GlobalKey(),
    'governorate': GlobalKey(),
    'barNumber': GlobalKey(),
    'branch': GlobalKey(),
    'grade': GlobalKey(),
    'year': GlobalKey(),
    'specialties': GlobalKey(),
    'bio': GlobalKey(),
    'rate': GlobalKey(),
    'consent': GlobalKey(),
  };
  String? _highlightedField;
  int _highlightRequest = 0;
  RegistrationOtpMethod _otpMethod = RegistrationOtpMethod.phone;

  @override
  void initState() {
    super.initState();
    _bio.addListener(_refreshCounter);
  }

  void _refreshCounter() => setState(() {});

  Future<void> _submit(LegalConsultantRegistrationCubit cubit) async {
    if (!PasswordPolicy.isValid(_password.text) ||
        _password.text != _confirmPassword.text) {
      setState(() => _passwordError = true);
      return;
    }
    setState(() => _passwordError = false);
    final method = await showRegistrationOtpMethodSheet(
      context,
      password: _password.text,
      confirmation: _confirmPassword.text,
    );
    if (!mounted || method == null) return;
    final email = _email.text.trim().toLowerCase();
    if (method == RegistrationOtpMethod.email && email.isEmpty) {
      _emailFocusNode.requestFocus();
      await _highlightAndReveal('email');
      return;
    }
    _otpMethod = method;
    final isValid = await cubit.submit(
      fullName: _name.text,
      rawPhone: _phone.text,
      barNumber: _barNumber.text,
      bio: _bio.text,
      hourlyRateEgp: _rate.text,
      email: email.isEmpty ? null : email,
      otpMethod: method,
      password: _password.text,
    );
    if (!mounted || isValid) return;

    final errors = cubit.state.fieldErrors;
    for (final key in _fieldKeys.keys) {
      if (errors[key] != null ||
          (key == 'email' &&
              method == RegistrationOtpMethod.email &&
              email.isEmpty)) {
        await _highlightAndReveal(key);
        break;
      }
    }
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

  @override
  void dispose() {
    _bio.removeListener(_refreshCounter);
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    _emailFocusNode.dispose();
    _barNumber.dispose();
    _bio.dispose();
    _rate.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  String? _error(String? code) {
    if (code == null) return null;
    final l10n = context.l10n;
    final serverMessage = legalRegistrationErrorMessage(l10n, code);
    if (serverMessage != null) return serverMessage;
    return switch (code) {
      'invalid_phone' => l10n.validationPhoneInvalid,
      _ => l10n.unexpectedError,
    };
  }

  String _gradeLabel(String grade) => switch (grade) {
    'under_training' => context.l10n.legalGradeUnderTraining,
    'primary_courts' => context.l10n.legalGradePrimary,
    'appeal_courts' => context.l10n.legalGradeAppeal,
    _ => context.l10n.legalGradeCassation,
  };

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<
      LegalConsultantRegistrationCubit,
      LegalConsultantRegistrationState
    >(
      listener: (context, state) {
        if (state.status == RegistrationFormStatus.success) {
          if (_otpMethod == RegistrationOtpMethod.none) {
            context.read<AuthCubit>().refreshRoles().then((_) {
              if (context.mounted) context.go(AppRoutes.home);
            });
            return;
          }
          final email = _email.text.trim().toLowerCase();
          if (_otpMethod == RegistrationOtpMethod.email && email.isNotEmpty) {
            context.push(
              Uri(
                path: AppRoutes.otpVerification,
                queryParameters: {'email': email},
              ).toString(),
              extra: EmailTarget(email),
            );
          } else {
            final phone = PhoneNormalizer.normalize(_phone.text);
            if (phone != null) {
              context.push(
                Uri(
                  path: AppRoutes.otpVerification,
                  queryParameters: {'phone': phone},
                ).toString(),
                extra: PhoneTarget(phone),
              );
            }
          }
        } else if (state.status == RegistrationFormStatus.failure &&
            state.errorCode != null) {
          AppSnackBar.error(context, _error(state.errorCode)!);
        }
      },
      builder: (context, state) {
        final l10n = context.l10n;
        final cubit = context.read<LegalConsultantRegistrationCubit>();
        return PopScope(
          onPopInvokedWithResult: (didPop, _) {
            if (didPop) cubit.clearDraft();
          },
          child: ScreenWrapper(
            appBar: AppBar(title: Text(l10n.legalRegistrationTitle)),
            bottomNavigationBar: AppButton(
              text: l10n.createAccountButton,
              isLoading: state.isLoading,
              onPressed: state.isLoading ? null : () => _submit(cubit),
            ),
            child: Column(
              children: [
                LegalConsultantFormFields(
                  state: state,
                  cubit: cubit,
                  nameController: _name,
                  phoneController: _phone,
                  emailController: _email,
                  emailFocusNode: _emailFocusNode,
                  barNumberController: _barNumber,
                  bioController: _bio,
                  rateController: _rate,
                  fieldKeys: _fieldKeys,
                  highlightedField: _highlightedField,
                  resolveError: _error,
                  gradeLabel: _gradeLabel,
                ),
                RegistrationPasswordFields(
                  password: _password,
                  confirmPassword: _confirmPassword,
                  invalid: _passwordError,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
