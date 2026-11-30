import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/router/app_routes.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_icon_box.dart';
import 'package:medarkan/features/home/presentation/cubit/home_state.dart';
import 'package:medarkan/features/home/presentation/widgets/home_action_card.dart';
import 'package:medarkan/features/home/presentation/widgets/home_pharmacies_card.dart';
import 'package:medarkan/features/legal_consultations/presentation/widgets/owner_legal_home_section.dart';

class HomeOwnerSection extends StatelessWidget {
  const HomeOwnerSection({required this.homeState, super.key});

  final HomeState homeState;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const OwnerLegalHomeSection(),
        const SizedBox(height: AppSpacing.xxl),
        HomeActionCard(
          icon: Icons.bolt_outlined,
          title: l10n.urgentOwnerTitle,
          subtitle: l10n.urgentOwnerSubtitle,
          tone: AppTone.warning,
          onTap: () => context.push(AppRoutes.urgentOwner),
        ),
        const SizedBox(height: AppSpacing.md),
        HomePharmaciesCard(pharmacies: homeState.pharmacies),
        const SizedBox(height: AppSpacing.md),
        HomeActionCard(
          icon: Icons.work_outline,
          title: l10n.homeMyJobsTitle,
          subtitle: l10n.homeMyJobsSubtitle,
          onTap: () => context.push(AppRoutes.jobs),
        ),
      ],
    );
  }
}
