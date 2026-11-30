import 'package:flutter/material.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/widgets/app_state_view.dart';

class HomeErrorView extends StatelessWidget {
  const HomeErrorView({required this.onRetry, super.key});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppStateView(
      icon: Icons.error_outline_rounded,
      title: l10n.profileLoadFailed,
      body: l10n.profileLoadFailed,
      actionLabel: l10n.retryButton,
      onAction: onRetry,
    );
  }
}
