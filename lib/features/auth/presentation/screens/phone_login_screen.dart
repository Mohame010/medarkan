import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/router/app_routes.dart';
import 'package:medarkan/core/utils/egyptian_phone_input_formatter.dart';
import 'package:medarkan/core/utils/password_policy.dart';
import 'package:medarkan/core/utils/phone_normalizer.dart';
import 'package:medarkan/core/widgets/app_password_field.dart';
import 'package:medarkan/core/widgets/app_snack_bar.dart';
import 'package:medarkan/core/widgets/app_text_field.dart';
import 'package:medarkan/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:medarkan/features/auth/presentation/cubit/phone_login_cubit.dart';
import 'package:medarkan/features/auth/presentation/cubit/phone_login_state.dart';
import 'package:medarkan/features/auth/presentation/widgets/auth_login_layout.dart';

class PhoneLoginScreen extends StatefulWidget {
  const PhoneLoginScreen({super.key});

  @override
  State<PhoneLoginScreen> createState() => _PhoneLoginScreenState();
}

class _PhoneLoginScreenState extends State<PhoneLoginScreen> {
  late final TextEditingController _phoneController;
  late final TextEditingController _passwordController;
  late final FocusNode _phoneFocusNode;
  late final FocusNode _passwordFocusNode;
  bool _phoneTouched = false;
  bool _passwordTouched = false;
  bool _submitted = false;

  @override
  void initState() {
    super.initState();
    _phoneController = TextEditingController();
    _passwordController = TextEditingController();
    _phoneFocusNode = FocusNode()..addListener(_onPhoneFocusChange);
    _passwordFocusNode = FocusNode()..addListener(_onPasswordFocusChange);
  }

  @override
  void dispose() {
    _phoneFocusNode
      ..removeListener(_onPhoneFocusChange)
      ..dispose();
    _passwordFocusNode
      ..removeListener(_onPasswordFocusChange)
      ..dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onPhoneFocusChange() {
    if (!_phoneFocusNode.hasFocus && !_phoneTouched) {
      setState(() => _phoneTouched = true);
    }
  }

  void _onPasswordFocusChange() {
    if (!_passwordFocusNode.hasFocus && !_passwordTouched) {
      setState(() => _passwordTouched = true);
    }
  }

  String? _validatePhone(BuildContext context) {
    if (!_phoneTouched && !_submitted) return null;
    final result = PhoneNormalizer.validateAndNormalize(_phoneController.text);
    return result.isFailure ? context.l10n.errorInvalidPhone : null;
  }

  String? _validatePassword(BuildContext context) {
    if (!_passwordTouched && !_submitted) return null;
    final value = _passwordController.text;
    if (value.isEmpty) return context.l10n.passwordRequired;
    if (!PasswordPolicy.isValid(value)) return context.l10n.passwordInvalid;
    return null;
  }

  void _submit() {
    setState(() {
      _submitted = true;
      _phoneTouched = true;
      _passwordTouched = true;
    });

    final phoneInvalid =
        PhoneNormalizer.validateAndNormalize(_phoneController.text).isFailure;
    if (phoneInvalid) {
      _phoneFocusNode.requestFocus();
      return;
    }
    if (!PasswordPolicy.isValid(_passwordController.text)) {
      _passwordFocusNode.requestFocus();
      return;
    }

    FocusScope.of(context).unfocus();
    context.read<PhoneLoginCubit>().submitPhone(
          _phoneController.text,
          _passwordController.text,
        );
  }

  String _mapFailureToMessage(BuildContext context, Failure failure) {
    final l10n = context.l10n;
    return switch (failure) {
      InvalidPhoneFailure() => l10n.errorInvalidPhone,
      AuthFailure(:final code) when code == 'invalid_credentials' =>
        l10n.passwordCredentialsInvalid,
      RateLimitFailure(:final retryAfterSeconds) => retryAfterSeconds == null
          ? l10n.errorRateLimit
          : l10n.errorOtpHourlyRateLimit((retryAfterSeconds + 59) ~/ 60),
      SmsSendFailure() => l10n.errorSmsSendFailed,
      AccountNotFoundFailure() => l10n.errorAccountNotFound,
      NetworkFailure() => l10n.networkError,
      _ => l10n.unexpectedError,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return BlocConsumer<PhoneLoginCubit, PhoneLoginState>(
      listener: (context, state) {
        if (state is PhoneLoginFailure) {
          AppSnackBar.error(
            context,
            _mapFailureToMessage(context, state.failure),
          );
        } else if (state is PhoneLoginSuccess) {
          context.read<AuthCubit>().refreshRoles();
          context.go(AppRoutes.home);
        }
      },
      builder: (context, state) {
        final isLoading = state is PhoneLoginLoading;
        final serverPhoneError =
            state is PhoneLoginFailure && state.failure is InvalidPhoneFailure
                ? l10n.errorInvalidPhone
                : null;
        final phoneError = _validatePhone(context) ?? serverPhoneError;
        final passwordError = _validatePassword(context);

        return AuthLoginLayout(
          title: l10n.phoneLoginTitle,
          subtitle: l10n.phoneLoginSubtitle,
          headerIcon: Icons.phone_android_rounded,
          isLoading: isLoading,
          onSubmit: _submit,
          switchIcon: Icons.email_outlined,
          switchLabel: l10n.useEmailInstead,
          onSwitchMethod: () => context.pushReplacement(AppRoutes.emailLogin),
          identifierField: AppTextField(
            controller: _phoneController,
            focusNode: _phoneFocusNode,
            label: l10n.phoneInputLabel,
            hintText: l10n.phoneInputHint,
            enabled: !isLoading,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
            textDirection: TextDirection.ltr,
            prefixIcon: const Icon(Icons.phone_outlined),
            inputFormatters: [EgyptianPhoneInputFormatter()],
            maxLength: 13,
            errorText: phoneError,
            onChanged: (_) {
              if (_phoneTouched || _submitted) setState(() {});
            },
            onSubmitted: (_) => _passwordFocusNode.requestFocus(),
          ),
          passwordField: AppPasswordField(
            controller: _passwordController,
            focusNode: _passwordFocusNode,
            enabled: !isLoading,
            errorText: passwordError,
            textInputAction: TextInputAction.done,
            onChanged: (_) {
              if (_passwordTouched || _submitted) setState(() {});
            },
            onSubmitted: (_) {
              if (!isLoading) _submit();
            },
          ),
        );
      },
    );
  }
}
