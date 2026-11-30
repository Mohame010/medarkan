import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:medarkan/core/theme/app_colors.dart';
import 'package:medarkan/core/theme/app_spacing.dart';

class OtpCodeField extends StatefulWidget {
  const OtpCodeField({
    super.key,
    required this.onCompleted,
    this.onChanged,
    this.resetToken = 0,
    this.semanticsLabel = 'Verification code input',
  });

  final ValueChanged<String> onCompleted;
  final ValueChanged<String>? onChanged;
  final int resetToken;
  final String semanticsLabel;

  @override
  State<OtpCodeField> createState() => _OtpCodeFieldState();
}

class _OtpCodeFieldState extends State<OtpCodeField> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;

  static const int _length = 6;
  static const Map<String, String> _arabicDigits = {
    '٠': '0',
    '١': '1',
    '٢': '2',
    '٣': '3',
    '٤': '4',
    '٥': '5',
    '٦': '6',
    '٧': '7',
    '٨': '8',
    '٩': '9',
  };

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
    _focusNode = FocusNode();
    _controller.addListener(_handleTextChange);
    _focusNode.addListener(_handleFocusChange);
  }

  void _handleFocusChange() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocusChange);
    _controller.removeListener(_handleTextChange);
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant OtpCodeField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.resetToken != widget.resetToken) _controller.clear();
  }

  void _handleTextChange() {
    String text = _controller.text;
    _arabicDigits.forEach((ar, en) => text = text.replaceAll(ar, en));
    text = text.replaceAll(RegExp(r'\D'), '');

    if (text.length > _length) {
      text = text.substring(0, _length);
    }

    if (text != _controller.text) {
      _controller.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
      return;
    }

    widget.onChanged?.call(text);
    if (text.length == _length) {
      widget.onCompleted(text);
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final currentText = _controller.text;

    return Semantics(
      label: widget.semanticsLabel,
      textField: true,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Stack(
          alignment: Alignment.center,
          children: [
            IgnorePointer(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(_length, (index) {
                  final char = index < currentText.length
                      ? currentText[index]
                      : '';
                  final isFocused =
                      _focusNode.hasFocus &&
                      (index == currentText.length ||
                          (index == _length - 1 &&
                              currentText.length == _length));

                  return _OtpDigitBox(
                    char: char,
                    isFocused: isFocused,
                    isDark: isDark,
                  );
                }),
              ),
            ),
            Positioned.fill(
              child: TextField(
                controller: _controller,
                focusNode: _focusNode,
                autofocus: true,
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.oneTimeCode],
                enableInteractiveSelection: false,
                showCursor: false,
                cursorColor: Colors.transparent,
                cursorWidth: 0,
                style: const TextStyle(
                  color: Colors.transparent,
                  fontSize: 1,
                  height: 1,
                ),
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  disabledBorder: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                  fillColor: Colors.transparent,
                  filled: true,
                  counterText: '',
                ),
                inputFormatters: [LengthLimitingTextInputFormatter(_length)],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OtpDigitBox extends StatelessWidget {
  const _OtpDigitBox({
    required this.char,
    required this.isFocused,
    required this.isDark,
  });

  final String char;
  final bool isFocused;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final borderColor = isFocused
        ? (isDark ? AppColors.primaryTealLight : AppColors.primaryTeal)
        : (char.isNotEmpty
              ? (isDark ? AppColors.outlineDark : AppColors.outlineLight)
              : (isDark
                    ? AppColors.outlineDark.withValues(alpha: 0.5)
                    : AppColors.outlineLight.withValues(alpha: 0.5)));

    final bgColor = isDark
        ? AppColors.surfaceVariantDark
        : AppColors.surfaceVariantLight;

    return Container(
      width: 46.0,
      height: 54.0,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: borderColor, width: isFocused ? 2.0 : 1.2),
      ),
      child: Text(
        char,
        style: TextStyle(
          fontSize: 22.0,
          fontWeight: FontWeight.w700,
          color: isDark
              ? AppColors.textPrimaryDark
              : AppColors.textPrimaryLight,
        ),
      ),
    );
  }
}
