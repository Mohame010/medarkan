import 'package:flutter/material.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/widgets/app_text_field.dart';

class AppPasswordField extends StatefulWidget {
  const AppPasswordField({
    super.key,
    this.controller,
    this.focusNode,
    this.label,
    this.hintText,
    this.helperText,
    this.errorText,
    this.isRequired = false,
    this.enabled = true,
    this.maxLength = 72,
    this.textInputAction,
    this.onChanged,
    this.onSubmitted,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? label;
  final String? hintText;
  final String? helperText;
  final String? errorText;
  final bool isRequired;
  final bool enabled;
  final int maxLength;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  State<AppPasswordField> createState() => _AppPasswordFieldState();
}

class _AppPasswordFieldState extends State<AppPasswordField> {
  bool _obscureText = true;

  void _toggleVisibility() {
    setState(() => _obscureText = !_obscureText);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppTextField(
      controller: widget.controller,
      focusNode: widget.focusNode,
      label: widget.label ?? l10n.passwordLabel,
      hintText: widget.hintText ?? l10n.passwordHint,
      helperText: widget.helperText,
      errorText: widget.errorText,
      isRequired: widget.isRequired,
      enabled: widget.enabled,
      obscureText: _obscureText,
      maxLength: widget.maxLength,
      keyboardType: TextInputType.visiblePassword,
      textDirection: TextDirection.ltr,
      textInputAction: widget.textInputAction,
      prefixIcon: const Icon(Icons.lock_outline),
      suffixIcon: IconButton(
        onPressed: widget.enabled ? _toggleVisibility : null,
        tooltip: _obscureText
            ? l10n.passwordShowTooltip
            : l10n.passwordHideTooltip,
        icon: Icon(
          _obscureText
              ? Icons.visibility_outlined
              : Icons.visibility_off_outlined,
        ),
      ),
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
    );
  }
}
