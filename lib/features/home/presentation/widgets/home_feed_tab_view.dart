import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/router/app_routes.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_icon_box.dart';
import 'package:medarkan/features/home/domain/entities/user_profile.dart';
import 'package:medarkan/features/home/presentation/cubit/home_state.dart';
import 'package:medarkan/features/home/presentation/widgets/home_action_card.dart';
import 'package:medarkan/features/home/presentation/widgets/home_consultant_section.dart';
import 'package:medarkan/features/home/presentation/widgets/home_header_card.dart';
import 'package:medarkan/features/home/presentation/widgets/home_jobs_section.dart';
import 'package:medarkan/features/home/presentation/widgets/home_owner_applications_section.dart';
import 'package:medarkan/features/home/presentation/widgets/home_pharmacies_card.dart';
import 'package:medarkan/features/legal_consultations/presentation/widgets/owner_legal_home_section.dart';
import 'package:medarkan/features/urgent/presentation/widgets/urgent_home_strip.dart';

class HomeFeedTabView extends StatelessWidget {
  const HomeFeedTabView({
    required this.profile,
    required this.homeState,
    required this.onVerificationReturn,
    super.key,
    this.latestRequestStatus,
    this.latestReasonCode,
    this.renewalAvailable = false,
    this.onRefresh,
  });

  final UserProfile profile;
  final HomeState homeState;
  final String? latestRequestStatus;
  final String? latestReasonCode;
  final bool renewalAvailable;
  final Future<void> Function() onVerificationReturn;
  final Future<void> Function()? onRefresh;

  Future<void> _openVerification(BuildContext context, String location) async {
    await context.push(location);
    if (context.mounted) await onVerificationReturn();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    final content = SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HomeHeaderCard(
            profile: profile,
            homeState: homeState,
            latestRequestStatus: latestRequestStatus,
            onVerificationReturn: onVerificationReturn,
          ),
          const SizedBox(height: AppSpacing.xxl),
          if (homeState.isLegalConsultant) ...[
            HomeConsultantSection(
              latestRequestStatus: latestRequestStatus,
              latestReasonCode: latestReasonCode,
              renewalAvailable: renewalAvailable,
              onOpenVerification: (loc) => _openVerification(context, loc),
            ),
            const SizedBox(height: AppSpacing.xxl),
          ],
          if (homeState.isPharmacist) ...[
            const UrgentHomeStrip(),
            const SizedBox(height: AppSpacing.xxl),
          ],
          if (homeState.isPractitioner && !homeState.isLegalConsultant) ...[
            const HomeJobsSection(),
            const SizedBox(height: AppSpacing.xxl),
          ],
          if (homeState.isPharmacyOwner) ...[
            const HomeOwnerApplicationsSection(),
            const OwnerLegalHomeSection(),
            const SizedBox(height: AppSpacing.xxl),
            HomePharmaciesCard(pharmacies: homeState.pharmacies),
            const SizedBox(height: AppSpacing.md),
            HomeActionCard(
              icon: Icons.add_business_rounded,
              title: l10n.jobCreateTitle,
              subtitle: l10n.jobPublishRoleDesc,
              tone: AppTone.primary,
              onTap: () => context.push(AppRoutes.jobCreate),
            ),
            const SizedBox(height: AppSpacing.md),
            HomeActionCard(
              icon: Icons.add_alert_rounded,
              title: l10n.urgentOwnerTitle,
              subtitle: l10n.urgentOwnerSubtitle,
              tone: AppTone.warning,
              onTap: () => context.push(AppRoutes.urgentOwner),
            ),
            const SizedBox(height: AppSpacing.huge),
          ],
        ],
      ),
    );
    final refresh = onRefresh;
    if (refresh != null) {
      return RefreshIndicator(onRefresh: refresh, child: content);
    }
    return content;
  }
}
