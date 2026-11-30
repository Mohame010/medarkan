import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/router/app_routes.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_button.dart';
import 'package:medarkan/core/widgets/app_loading_skeleton.dart';
import 'package:medarkan/core/widgets/app_snack_bar.dart';
import 'package:medarkan/core/widgets/app_state_view.dart';
import 'package:medarkan/core/widgets/screen_wrapper.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_gate_cubit.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_mfa_cubit.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_mfa_state.dart';
import 'package:medarkan/features/auth/presentation/widgets/otp_code_field.dart';

class AdminMfaScreen extends StatefulWidget {
  const AdminMfaScreen({super.key});

  @override
  State<AdminMfaScreen> createState() => _AdminMfaScreenState();
}

class _AdminMfaScreenState extends State<AdminMfaScreen> {
  Timer? _clipboardTimer;
  String _code = '';
  int _resetToken = 0;
  bool _copiedSecret = false;

  @override
  void dispose() {
    _clipboardTimer?.cancel();
    if (_copiedSecret) Clipboard.setData(const ClipboardData(text: ''));
    _code = '';
    super.dispose();
  }

  Future<void> _copySecret(String secret) async {
    await Clipboard.setData(ClipboardData(text: secret));
    _copiedSecret = true;
    if (!mounted) return;
    AppSnackBar.success(context, context.l10n.adminMfaSecretCopied);
    _clipboardTimer?.cancel();
    _clipboardTimer = Timer(const Duration(seconds: 30), () {
      Clipboard.setData(const ClipboardData(text: ''));
      _copiedSecret = false;
    });
  }

  String _errorMessage(String? code) => switch (code) {
    'invalid_code' => context.l10n.adminMfaInvalidCode,
    'rate_limit' => context.l10n.adminMfaRateLimit,
    'network' => context.l10n.adminMfaOffline,
    _ => context.l10n.adminMfaError,
  };

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AdminMfaCubit, AdminMfaState>(
      listenWhen: (previous, current) =>
          previous.phase != current.phase ||
          previous.errorCode != current.errorCode,
      listener: (context, state) async {
        if (state.errorCode != null) {
          setState(() {
            _code = '';
            _resetToken++;
          });
          AppSnackBar.error(context, _errorMessage(state.errorCode));
        }
        if (state.phase == AdminMfaPhase.success) {
          await context.read<AdminGateCubit>().load();
          if (context.mounted) context.go(AppRoutes.adminQueue);
        }
      },
      builder: (context, state) {
        if (state.phase == AdminMfaPhase.loading) {
          return const Scaffold(
            body: SafeArea(child: AppLoadingSkeleton(rows: 3)),
          );
        }
        if (state.phase == AdminMfaPhase.failure) {
          return Scaffold(
            appBar: AppBar(title: Text(context.l10n.adminMfaTitle)),
            body: SafeArea(
              child: AppStateView(
                icon: Icons.security_rounded,
                title: context.l10n.adminGateErrorTitle,
                body: _errorMessage(state.errorCode),
                actionLabel: context.l10n.retryButton,
                onAction: () => context.read<AdminMfaCubit>().load(),
              ),
            ),
          );
        }
        final enrolling = state.secret != null;
        return ScreenWrapper(
          appBar: AppBar(title: Text(context.l10n.adminMfaTitle)),
          maxWidth: 560.0,
          bottomNavigationBar: AppButton(
            text: context.l10n.adminMfaVerify,
            isLoading: state.phase == AdminMfaPhase.submitting,
            onPressed: _code.length == 6
                ? () => context.read<AdminMfaCubit>().submit(_code)
                : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                context.l10n.adminMfaIntro,
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(height: 1.5),
              ),
              const SizedBox(height: AppSpacing.xxl),
              Text(
                enrolling
                    ? context.l10n.adminMfaStepOne
                    : context.l10n.adminMfaStepOneExisting,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              if (state.secret case final secret?) ...[
                const SizedBox(height: AppSpacing.md),
                _SecretCard(secret: secret, onCopy: () => _copySecret(secret)),
              ],
              const SizedBox(height: AppSpacing.xxl),
              Text(
                context.l10n.adminMfaStepTwo,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              OtpCodeField(
                resetToken: _resetToken,
                semanticsLabel: context.l10n.adminMfaStepTwo,
                onChanged: (value) => setState(() => _code = value),
                onCompleted: (value) => setState(() => _code = value),
              ),
              const SizedBox(height: AppSpacing.huge),
            ],
          ),
        );
      },
    );
  }
}

class _SecretCard extends StatelessWidget {
  const _SecretCard({required this.secret, required this.onCopy});
  final String secret;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.l10n.adminMfaSecretLabel,
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: AppSpacing.sm),
            Directionality(
              textDirection: TextDirection.ltr,
              child: SelectableText(
                secret,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              context.l10n.adminMfaSecretHelp,
              style: theme.textTheme.bodySmall?.copyWith(height: 1.5),
            ),
            const SizedBox(height: AppSpacing.md),
            TextButton.icon(
              onPressed: onCopy,
              icon: const Icon(Icons.copy_rounded),
              label: Text(context.l10n.adminMfaCopySecret),
            ),
          ],
        ),
      ),
    );
  }
}
