import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/router/app_routes.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_icon_box.dart';
import 'package:medarkan/features/home/presentation/cubit/home_state.dart';
import 'package:medarkan/features/home/presentation/widgets/home_action_card.dart';
import 'package:medarkan/features/home/presentation/widgets/home_jobs_section.dart';
import 'package:medarkan/features/urgent/presentation/widgets/urgent_home_strip.dart';

class HomePractitionerSection extends StatelessWidget {
  const HomePractitionerSection({required this.homeState, super.key});

  final HomeState homeState;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (homeState.isPharmacist) ...[
          const UrgentHomeStrip(),
          const SizedBox(height: AppSpacing.xxl),
        ],
        const HomeJobsSection(),
        const SizedBox(height: AppSpacing.xxl),
        HomeActionCard(
          icon: Icons.bookmarks_outlined,
          title: l10n.savedJobsTitle,
          subtitle: l10n.savedJobsHomeSubtitle,
          onTap: () => context.push(AppRoutes.savedJobs),
        ),
        const SizedBox(height: AppSpacing.md),
        HomeActionCard(
          icon: Icons.history_outlined,
          title: l10n.urgentMyResponses,
          onTap: () => context.push(AppRoutes.urgentResponses),
        ),
        const SizedBox(height: AppSpacing.md),
        HomeActionCard(
          icon: Icons.assignment_outlined,
          title: l10n.applicationsMyTitle,
          subtitle: l10n.applicationsMySubtitle,
          tone: AppTone.gold,
          onTap: () => context.push(AppRoutes.myApplications),
        ),
      ],
    );
  }
}
