import 'package:flutter/material.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_bottom_action_bar.dart';
import 'package:medarkan/core/widgets/app_button.dart';
import 'package:medarkan/core/widgets/app_icon_box.dart';
import 'package:medarkan/core/widgets/screen_wrapper.dart';

class AuthLoginLayout extends StatelessWidget {
  const AuthLoginLayout({
    required this.title,
    required this.subtitle,
    required this.headerIcon,
    required this.identifierField,
    required this.passwordField,
    required this.switchIcon,
    required this.switchLabel,
    required this.onSwitchMethod,
    required this.onSubmit,
    required this.isLoading,
    super.key,
  });

  final String title;
  final String subtitle;
  final IconData headerIcon;
  final Widget identifierField;
  final Widget passwordField;
  final IconData switchIcon;
  final String switchLabel;
  final VoidCallback onSwitchMethod;
  final VoidCallback onSubmit;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return ScreenWrapper(
      appBar: AppBar(title: Text(title)),
      paddedBottomBar: false,
      bottomNavigationBar: AppBottomActionBar(
        child: AppButton(
          text: l10n.passwordLogin,
          isLoading: isLoading,
          onPressed: isLoading ? null : onSubmit,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: AppIconBox(
              icon: headerIcon,
              tone: AppTone.primary,
              size: AppSpacing.huge,
              iconSize: 24,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            title,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            subtitle,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          identifierField,
          const SizedBox(height: AppSpacing.md),
          passwordField,
          const SizedBox(height: AppSpacing.lg),
          Center(
            child: TextButton.icon(
              onPressed: isLoading ? null : onSwitchMethod,
              icon: Icon(switchIcon),
              label: Text(switchLabel),
            ),
          ),
        ],
      ),
    );
  }
}
