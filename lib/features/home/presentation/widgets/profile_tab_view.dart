import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medarkan/core/di/injection_container.dart';
import 'package:medarkan/core/l10n/cubit/locale_cubit.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/router/app_routes.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/theme/cubit/theme_cubit.dart';
import 'package:medarkan/core/widgets/app_icon_box.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_entry_cubit.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_entry_state.dart';
import 'package:medarkan/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:medarkan/features/auth/presentation/cubit/auth_state.dart';
import 'package:medarkan/features/home/domain/entities/user_profile.dart';
import 'package:medarkan/features/home/presentation/cubit/home_state.dart';
import 'package:medarkan/features/home/presentation/widgets/home_action_card.dart';
import 'package:medarkan/features/home/presentation/widgets/profile_account_actions.dart';
import 'package:medarkan/features/home/presentation/widgets/profile_identity_card.dart';
import 'package:medarkan/features/home/presentation/widgets/profile_preferences_card.dart';
import 'package:medarkan/features/home/presentation/widgets/profile_support_card.dart';
import 'package:medarkan/features/plans/presentation/widgets/profile_plan_summary_card.dart';

class ProfileTabView extends StatelessWidget {
  const ProfileTabView({
    required this.profile,
    required this.homeState,
    required this.onVerificationReturn,
    required this.onRefresh,
    super.key,
    this.latestRequestStatus,
  });

  final UserProfile profile;
  final HomeState homeState;
  final String? latestRequestStatus;
  final Future<void> Function() onVerificationReturn;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final authState = context.watch<AuthCubit>().state;
    final localeCubit = sl.isRegistered<LocaleCubit>()
        ? sl<LocaleCubit>()
        : null;
    final themeCubit = sl.isRegistered<ThemeCubit>() ? sl<ThemeCubit>() : null;
    final userPhone = authState is Authenticated ? authState.user.phone : null;
    final userEmail = authState is Authenticated ? authState.user.email : null;

    final content = SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ProfileIdentityCard(
            profile: profile,
            homeState: homeState,
            latestRequestStatus: latestRequestStatus,
            userPhone: userPhone,
            userEmail: userEmail,
            onVerificationReturn: onVerificationReturn,
          ),
          const SizedBox(height: AppSpacing.xxl),
          const ProfilePlanSummaryCard(),
          // if (homeState.roles.contains('pharmacist') ||
          //     homeState.isPharmacyOwner) ...[
          //   const SizedBox(height: AppSpacing.md),
          //   HomeActionCard(
          //     icon: Icons.support_agent_outlined,
          //     title: l10n.careerTitle,
          //     subtitle: l10n.careerCreate,
          //     onTap: () => context.push(AppRoutes.careerConsultations),
          //   ),
          // ],
          // const SizedBox(height: AppSpacing.xxl),
          if (localeCubit != null && themeCubit != null) ...[
            ProfilePreferencesCard(
              localeCubit: localeCubit,
              themeCubit: themeCubit,
            ),
            const SizedBox(height: AppSpacing.xxl),
          ],
          Text(
            l10n.profilePersonalDetails,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (homeState.roles.contains('pharmacist') ||
              homeState.roles.contains('intern')) ...[
            HomeActionCard(
              icon: Icons.bookmarks_outlined,
              title: l10n.savedJobsTitle,
              subtitle: l10n.savedJobsHomeSubtitle,
              onTap: () => context.push(AppRoutes.savedJobs),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          if (homeState.isPharmacyOwner) ...[
            HomeActionCard(
              icon: Icons.local_pharmacy_outlined,
              title: l10n.homeMyPharmaciesTitle,
              subtitle: l10n.homeMyPharmaciesSubtitle,
              tone: AppTone.primary,
              onTap: () => context.push(AppRoutes.pharmacies),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          BlocBuilder<AdminEntryCubit, AdminEntryState>(
            builder: (context, adminState) {
              if (!adminState.isAdmin) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: HomeActionCard(
                  icon: Icons.admin_panel_settings_outlined,
                  title: l10n.adminReviewEntry,
                  subtitle: l10n.adminReviewEntrySubtitle,
                  tone: AppTone.neutral,
                  onTap: () => context.push(AppRoutes.adminQueue),
                ),
              );
            },
          ),
          const SizedBox(height: AppSpacing.md),
          const ProfileSupportCard(),
          const SizedBox(height: AppSpacing.xl),
          HomeActionCard(
            icon: Icons.privacy_tip_outlined,
            title: l10n.privacyPolicyTitle,
            subtitle: l10n.privacyPolicySubtitle,
            tone: AppTone.neutral,
            onTap: () => context.push(AppRoutes.privacyPolicy),
          ),
          const SizedBox(height: AppSpacing.xl),
          const ProfileAccountActions(),
          const SizedBox(height: AppSpacing.xxl),
        ],
      ),
    );

    return RefreshIndicator(onRefresh: onRefresh, child: content);
  }
}
