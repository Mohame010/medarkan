import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_button.dart';
import 'package:medarkan/core/widgets/screen_wrapper.dart';
import 'package:medarkan/features/auth/presentation/cubit/auth_cubit.dart';

class RoleResolutionErrorScreen extends StatelessWidget {
  const RoleResolutionErrorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return ScreenWrapper(
      appBar: AppBar(title: Text(l10n.appTitle), centerTitle: false),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppButton(
            text: l10n.retryButton,
            onPressed: () => context.read<AuthCubit>().refreshRoles(),
          ),
          const SizedBox(height: AppSpacing.xs),
          TextButton(
            onPressed: () => context.read<AuthCubit>().signOut(),
            child: Text(
              l10n.signOutButton,
              style: TextStyle(
                color: theme.colorScheme.error,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.cloud_off_rounded,
                size: 64,
                color: theme.colorScheme.error,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                l10n.errorLoadingRolesFailed,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.networkError,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
