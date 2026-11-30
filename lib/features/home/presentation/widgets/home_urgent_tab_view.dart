import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/router/app_routes.dart';
import 'package:medarkan/core/theme/app_colors.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_icon_box.dart';
import 'package:medarkan/core/widgets/app_section_card.dart';
import 'package:medarkan/features/home/presentation/cubit/home_state.dart';
import 'package:medarkan/features/home/presentation/widgets/home_action_card.dart';
import 'package:medarkan/features/urgent/presentation/widgets/urgent_home_strip.dart';

class HomeUrgentTabView extends StatelessWidget {
  const HomeUrgentTabView({required this.homeState, super.key});

  final HomeState homeState;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return SingleChildScrollView(
      padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSectionCard(
            backgroundColor: isDark
                ? AppColors.warningContainerDark
                : AppColors.warningContainerLight,
            borderColor: isDark
                ? AppColors.warningBorderDark
                : AppColors.warningBorderLight,
            child: Row(
              children: [
                const AppIconBox(
                  icon: Icons.bolt_rounded,
                  tone: AppTone.warning,
                  iconSize: 24,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.navUrgent,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: isDark
                              ? AppColors.warningTextDark
                              : AppColors.warningTextLight,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        l10n.urgentSubtitleHint,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: isDark
                              ? AppColors.warningTextDark
                              : AppColors.warningTextLight,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          if (homeState.isPharmacist || homeState.isIntern) ...[
            const UrgentHomeStrip(),
            const SizedBox(height: AppSpacing.lg),
            HomeActionCard(
              icon: Icons.search_rounded,
              title: l10n.urgentAvailableRequestsTab,
              subtitle: l10n.urgentSubtitleHint,
              tone: AppTone.warning,
              onTap: () => context.push(AppRoutes.urgentRequests),
            ),
            const SizedBox(height: AppSpacing.md),
            HomeActionCard(
              icon: Icons.history_rounded,
              title: l10n.urgentMyResponsesTab,
              subtitle: l10n.urgentMyResponses,
              tone: AppTone.primary,
              onTap: () => context.push(AppRoutes.urgentResponses),
            ),
          ],
          if (homeState.isPharmacyOwner) ...[
            const SizedBox(height: AppSpacing.md),
            HomeActionCard(
              icon: Icons.add_alert_rounded,
              title: l10n.urgentOwnerTitle,
              subtitle: l10n.urgentOwnerSubtitle,
              tone: AppTone.warning,
              onTap: () => context.push(AppRoutes.urgentOwner),
            ),
          ],
          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }
}
