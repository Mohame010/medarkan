import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:medarkan/core/config/trial_mode_config.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/router/app_routes.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/features/applications/domain/entities/application_entities.dart';

class ApplicationQuotaCard extends StatefulWidget {
  const ApplicationQuotaCard({
    this.entitlements,
    this.errorCode,
    this.openPlansOnTap = true,
    super.key,
  });

  final ApplicationEntitlements? entitlements;
  final String? errorCode;
  final bool openPlansOnTap;

  @override
  State<ApplicationQuotaCard> createState() => _ApplicationQuotaCardState();
}

class _ApplicationQuotaCardState extends State<ApplicationQuotaCard> {
  late final Future<bool> _trialModeEnabled;

  @override
  void initState() {
    super.initState();
    _trialModeEnabled = TrialModeConfig.isEnabled();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<bool>(
    future: _trialModeEnabled,
    builder: (context, snapshot) {
      if (snapshot.data == true) return const SizedBox.shrink();
      return _buildCard(context);
    },
  );

  Widget _buildCard(BuildContext context) {
    final quota = widget.entitlements;
    final openPlansOnTap = widget.openPlansOnTap;
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: theme.colorScheme.primaryContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        onTap: openPlansOnTap ? () => context.push(AppRoutes.plans) : null,
        child: Padding(
          padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsetsDirectional.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    ),
                    child: Icon(
                      Icons.workspace_premium_outlined,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      context.l10n.applicationsQuotaTitle,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              if (quota == null)
                Text(context.l10n.applicationsQuotaUnavailable)
              else ...[
                Text(
                  context.l10n.applicationsQuotaTotal(quota.totalRemaining),
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                LinearProgressIndicator(
                  value: quota.freeLimit == 0
                      ? 0
                      : (quota.freeUsed / quota.freeLimit).clamp(0.0, 1.0),
                  minHeight: AppSpacing.sm,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.lg,
                  runSpacing: AppSpacing.sm,
                  children: [
                    Text(
                      context.l10n.applicationsQuotaFree(
                        quota.freeRemaining,
                        quota.freeLimit,
                      ),
                    ),
                    Text(
                      context.l10n.applicationsQuotaSubscription(
                        quota.subscriptionRemaining,
                      ),
                    ),
                  ],
                ),
                if (!quota.canApply) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    context.l10n.applicationsCannotApply,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ],
              ],
              if (openPlansOnTap) ...[
                const SizedBox(height: AppSpacing.md),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    context.l10n.applicationsQuotaAction,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
