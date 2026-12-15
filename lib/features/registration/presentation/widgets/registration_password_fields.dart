import 'package:flutter/material.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/utils/password_policy.dart';
import 'package:medarkan/core/widgets/app_password_field.dart';

class RegistrationPasswordFields extends StatefulWidget {
  const RegistrationPasswordFields({
    required this.password,
    required this.confirmPassword,
    required this.invalid,
    super.key,
  });

  final TextEditingController password;
  final TextEditingController confirmPassword;
  final bool invalid;

  @override
  State<RegistrationPasswordFields> createState() =>
      _RegistrationPasswordFieldsState();
}

class _RegistrationPasswordFieldsState
    extends State<RegistrationPasswordFields> {
  late final FocusNode _passwordFocusNode;
  late final FocusNode _confirmFocusNode;
  bool _passwordTouched = false;
  bool _confirmTouched = false;

  @override
  void initState() {
    super.initState();
    _passwordFocusNode = FocusNode()..addListener(_onPasswordFocusChange);
    _confirmFocusNode = FocusNode()..addListener(_onConfirmFocusChange);
    widget.password.addListener(_onTextChanged);
    widget.confirmPassword.addListener(_onTextChanged);
  }

  @override
  void didUpdateWidget(covariant RegistrationPasswordFields oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.password != widget.password) {
      oldWidget.password.removeListener(_onTextChanged);
      widget.password.addListener(_onTextChanged);
    }
    if (oldWidget.confirmPassword != widget.confirmPassword) {
      oldWidget.confirmPassword.removeListener(_onTextChanged);
      widget.confirmPassword.addListener(_onTextChanged);
    }
  }

  @override
  void dispose() {
    _passwordFocusNode
      ..removeListener(_onPasswordFocusChange)
      ..dispose();
    _confirmFocusNode
      ..removeListener(_onConfirmFocusChange)
      ..dispose();
    widget.password.removeListener(_onTextChanged);
    widget.confirmPassword.removeListener(_onTextChanged);
    super.dispose();
  }

  void _onPasswordFocusChange() {
    if (!_passwordFocusNode.hasFocus && !_passwordTouched) {
      setState(() => _passwordTouched = true);
    }
  }

  void _onConfirmFocusChange() {
    if (!_confirmFocusNode.hasFocus && !_confirmTouched) {
      setState(() => _confirmTouched = true);
    }
  }

  void _onTextChanged() {
    if (_passwordTouched || _confirmTouched || widget.invalid) {
      setState(() {});
    }
  }

  String? _passwordErrorText(BuildContext context) {
    if (!_passwordTouched && !widget.invalid) return null;
    final value = widget.password.text;
    if (value.isEmpty) return context.l10n.passwordRequired;
    if (!PasswordPolicy.isValid(value)) return context.l10n.passwordInvalid;
    return null;
  }

  String? _confirmErrorText(BuildContext context) {
    if (!_confirmTouched && !widget.invalid) return null;
    final confirmValue = widget.confirmPassword.text;
    if (confirmValue.isEmpty) return context.l10n.passwordRequired;
    if (confirmValue != widget.password.text) {
      return context.l10n.passwordMismatch;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final passwordError = _passwordErrorText(context);
    final confirmError = _confirmErrorText(context);

    return Column(
      children: [
        const SizedBox(height: AppSpacing.md),
        AppPasswordField(
          controller: widget.password,
          focusNode: _passwordFocusNode,
          label: l10n.passwordLabel,
          hintText: l10n.passwordCreateHint,
          helperText: passwordError == null ? l10n.passwordCreateHint : null,
          errorText: passwordError,
          isRequired: true,
          textInputAction: TextInputAction.next,
          onSubmitted: (_) => _confirmFocusNode.requestFocus(),
        ),
        const SizedBox(height: AppSpacing.md),
        AppPasswordField(
          controller: widget.confirmPassword,
          focusNode: _confirmFocusNode,
          label: l10n.passwordConfirmLabel,
          hintText: l10n.passwordConfirmHint,
          errorText: confirmError,
          isRequired: true,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => FocusScope.of(context).unfocus(),
        ),
      ],
    );
  }
}
