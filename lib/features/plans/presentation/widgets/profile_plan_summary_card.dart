import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medarkan/core/config/trial_mode_config.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/payments/online_payments_availability.dart';
import 'package:medarkan/core/router/app_routes.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/features/applications/presentation/cubit/my_applications_cubit.dart';
import 'package:medarkan/features/plans/domain/entities/plan_entities.dart';
import 'package:medarkan/features/plans/presentation/cubit/plans_cubit.dart';

class ProfilePlanSummaryCard extends StatefulWidget {
  const ProfilePlanSummaryCard({super.key});

  @override
  State<ProfilePlanSummaryCard> createState() => _ProfilePlanSummaryCardState();
}

class _ProfilePlanSummaryCardState extends State<ProfilePlanSummaryCard> {
  late final Future<bool> _shouldShowPlans;

  @override
  void initState() {
    super.initState();
    _shouldShowPlans = _checkAvailability();
    context.read<MyApplicationsCubit>().refreshEntitlements();
  }

  Future<bool> _checkAvailability() async {
    final results = await Future.wait([
      OnlinePaymentsAvailability.isEnabled(),
      TrialModeConfig.isEnabled(),
    ]);
    return results[0] && !results[1];
  }

  Future<void> _retry() async {
    await Future.wait([
      context.read<MyApplicationsCubit>().refreshEntitlements(),
      context.read<PlansCubit>().load(),
    ]);
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<bool>(
    future: _shouldShowPlans,
    builder: (context, snapshot) {
      if (snapshot.data != true) return const SizedBox.shrink();
      return BlocBuilder<PlansCubit, PlansState>(
        builder: (context, plansState) =>
            BlocBuilder<MyApplicationsCubit, MyApplicationsState>(
              buildWhen: (previous, current) =>
                  previous.entitlements != current.entitlements ||
                  previous.entitlementsLoading != current.entitlementsLoading ||
                  previous.entitlementsErrorCode !=
                      current.entitlementsErrorCode,
              builder: (context, applicationsState) => _buildCard(
                context,
                plansState: plansState,
                applicationsState: applicationsState,
              ),
            ),
      );
    },
  );

  Widget _buildCard(
    BuildContext context, {
    required PlansState plansState,
    required MyApplicationsState applicationsState,
  }) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final subscriptions = plansState.overview?.active ?? const [];
    final quota = applicationsState.entitlements;
    final activeCount = subscriptions.length;
    final totalUsed = subscriptions.fold<int>(
      0,
      (sum, plan) => sum + _used(plan),
    );
    final totalLimit = subscriptions.fold<int>(
      0,
      (sum, plan) => sum + _limit(plan),
    );
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final title = activeCount == 1
        ? (isArabic ? subscriptions.first.nameAr : subscriptions.first.nameEn)
        : l10n.planUsageTitle;
    final isLoading =
        applicationsState.entitlementsLoading ||
        (plansState.status == PlansStatus.loading &&
            plansState.overview == null);

    final String summary;
    final String? details;
    final String? subscriptionDetails;
    final double? progress;
    if (quota != null) {
      summary = l10n.applicationsQuotaTotal(quota.totalRemaining);
      details = l10n.applicationsQuotaUsed(quota.freeUsed, quota.freeLimit);
      subscriptionDetails = quota.subscriptionRemaining > 0
          ? l10n.applicationsQuotaSubscription(quota.subscriptionRemaining)
          : null;
      progress = quota.freeLimit == 0
          ? (totalLimit == 0 ? null : (totalUsed / totalLimit).clamp(0.0, 1.0))
          : (quota.freeUsed / quota.freeLimit).clamp(0.0, 1.0);
    } else if (activeCount > 0) {
      summary = l10n.planUsageTotal(totalUsed, totalLimit);
      details = null;
      subscriptionDetails = null;
      progress = totalLimit == 0
          ? null
          : (totalUsed / totalLimit).clamp(0.0, 1.0);
    } else {
      summary =
          applicationsState.entitlementsErrorCode != null ||
              plansState.status == PlansStatus.failure
          ? l10n.applicationsQuotaUnavailable
          : l10n.plansNoActive;
      details = null;
      subscriptionDetails = null;
      progress = null;
    }

    final canRetry =
        !isLoading &&
        quota == null &&
        (applicationsState.entitlementsErrorCode != null ||
            plansState.status == PlansStatus.failure);

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: theme.colorScheme.primaryContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        onTap: () => context.push(AppRoutes.plans),
        child: Padding(
          padding: const EdgeInsetsDirectional.all(AppSpacing.md),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsetsDirectional.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface.withAlpha(180),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
                child: Icon(
                  Icons.workspace_premium_outlined,
                  size: AppSpacing.xl,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      summary,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: quota == null ? null : FontWeight.w700,
                      ),
                    ),
                    if (details != null) ...[
                      const SizedBox(height: 2),
                      Text(details, style: theme.textTheme.labelSmall),
                    ],
                    if (subscriptionDetails != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subscriptionDetails,
                        style: theme.textTheme.labelSmall,
                      ),
                    ],
                    if (progress != null) ...[
                      const SizedBox(height: AppSpacing.sm),
                      LinearProgressIndicator(
                        value: progress,
                        minHeight: 4,
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusFull,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              if (isLoading)
                const SizedBox.square(
                  dimension: AppSpacing.xl,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else if (canRetry)
                IconButton(
                  tooltip: l10n.retryButton,
                  visualDensity: VisualDensity.compact,
                  onPressed: _retry,
                  icon: const Icon(Icons.refresh_rounded),
                )
              else
                const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }

  static int _used(ActivePlanSubscription plan) =>
      plan.applicationsUsed +
      plan.urgentUsed +
      plan.proposalsUsed +
      plan.legalConsultationsUsed;

  static int _limit(ActivePlanSubscription plan) =>
      plan.applicationsLimit +
      plan.urgentLimit +
      plan.proposalsLimit +
      plan.legalConsultationsLimit;
}
