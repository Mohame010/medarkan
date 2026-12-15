import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/router/app_routes.dart';
import 'package:medarkan/core/utils/password_policy.dart';
import 'package:medarkan/core/widgets/app_password_field.dart';
import 'package:medarkan/core/widgets/app_snack_bar.dart';
import 'package:medarkan/core/widgets/app_text_field.dart';
import 'package:medarkan/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:medarkan/features/auth/presentation/cubit/email_login_cubit.dart';
import 'package:medarkan/features/auth/presentation/cubit/email_login_state.dart';
import 'package:medarkan/features/auth/presentation/widgets/auth_login_layout.dart';

class EmailLoginScreen extends StatefulWidget {
  const EmailLoginScreen({super.key});

  @override
  State<EmailLoginScreen> createState() => _EmailLoginScreenState();
}

class _EmailLoginScreenState extends State<EmailLoginScreen> {
  static final RegExp _emailRegex = RegExp(
    r'^[\w\.\-]+@([\w\-]+\.)+[a-zA-Z]{2,}$',
  );

  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;
  late final FocusNode _emailFocusNode;
  late final FocusNode _passwordFocusNode;
  bool _emailTouched = false;
  bool _passwordTouched = false;
  bool _submitted = false;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
    _emailFocusNode = FocusNode()..addListener(_onEmailFocusChange);
    _passwordFocusNode = FocusNode()..addListener(_onPasswordFocusChange);
  }

  @override
  void dispose() {
    _emailFocusNode
      ..removeListener(_onEmailFocusChange)
      ..dispose();
    _passwordFocusNode
      ..removeListener(_onPasswordFocusChange)
      ..dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onEmailFocusChange() {
    if (!_emailFocusNode.hasFocus && !_emailTouched) {
      setState(() => _emailTouched = true);
    }
  }

  void _onPasswordFocusChange() {
    if (!_passwordFocusNode.hasFocus && !_passwordTouched) {
      setState(() => _passwordTouched = true);
    }
  }

  String? _validateEmail(BuildContext context) {
    if (!_emailTouched && !_submitted) return null;
    final trimmed = _emailController.text.trim();
    return _emailRegex.hasMatch(trimmed) ? null : context.l10n.errorInvalidEmail;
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
      _emailTouched = true;
      _passwordTouched = true;
    });

    if (!_emailRegex.hasMatch(_emailController.text.trim())) {
      _emailFocusNode.requestFocus();
      return;
    }
    if (!PasswordPolicy.isValid(_passwordController.text)) {
      _passwordFocusNode.requestFocus();
      return;
    }

    FocusScope.of(context).unfocus();
    context.read<EmailLoginCubit>().submitEmail(
          _emailController.text,
          _passwordController.text,
        );
  }

  String _mapFailureToMessage(BuildContext context, Failure failure) {
    final l10n = context.l10n;
    return switch (failure) {
      InvalidEmailFailure() => l10n.errorInvalidEmail,
      AuthFailure(:final code) when code == 'invalid_credentials' =>
        l10n.passwordCredentialsInvalid,
      RateLimitFailure(:final retryAfterSeconds) => retryAfterSeconds == null
          ? l10n.errorRateLimit
          : l10n.errorOtpHourlyRateLimit((retryAfterSeconds + 59) ~/ 60),
      EmailSendFailure() => l10n.errorEmailSendFailed,
      AccountNotFoundFailure() => l10n.errorEmailAccountNotFound,
      NetworkFailure() => l10n.networkError,
      _ => l10n.unexpectedError,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return BlocConsumer<EmailLoginCubit, EmailLoginState>(
      listener: (context, state) {
        if (state is EmailLoginFailure) {
          AppSnackBar.error(
            context,
            _mapFailureToMessage(context, state.failure),
          );
        } else if (state is EmailLoginSuccess) {
          context.read<AuthCubit>().refreshRoles();
          context.go(AppRoutes.home);
        }
      },
      builder: (context, state) {
        final isLoading = state is EmailLoginLoading;
        final serverEmailError =
            state is EmailLoginFailure && state.failure is InvalidEmailFailure
                ? l10n.errorInvalidEmail
                : null;
        final emailError = _validateEmail(context) ?? serverEmailError;
        final passwordError = _validatePassword(context);

        return AuthLoginLayout(
          title: l10n.emailLoginTitle,
          subtitle: l10n.emailLoginSubtitle,
          headerIcon: Icons.mark_email_read_outlined,
          isLoading: isLoading,
          onSubmit: _submit,
          switchIcon: Icons.phone_android_outlined,
          switchLabel: l10n.usePhoneInstead,
          onSwitchMethod: () => context.pushReplacement(AppRoutes.phoneLogin),
          identifierField: AppTextField(
            controller: _emailController,
            focusNode: _emailFocusNode,
            label: l10n.emailInputLabel,
            hintText: l10n.emailInputHint,
            enabled: !isLoading,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            textDirection: TextDirection.ltr,
            prefixIcon: const Icon(Icons.email_outlined),
            errorText: emailError,
            onChanged: (_) {
              if (_emailTouched || _submitted) setState(() {});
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
