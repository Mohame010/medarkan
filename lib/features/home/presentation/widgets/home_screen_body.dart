import 'package:flutter/material.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/features/home/domain/entities/user_profile.dart';
import 'package:medarkan/features/home/presentation/cubit/home_state.dart';
import 'package:medarkan/features/home/presentation/widgets/home_applications_tab_view.dart';
import 'package:medarkan/features/home/presentation/widgets/home_feed_tab_view.dart';
import 'package:medarkan/features/home/presentation/widgets/home_jobs_tab_view.dart';
import 'package:medarkan/features/home/presentation/widgets/profile_tab_view.dart';
import 'package:medarkan/features/legal_consultations/presentation/screens/legal_owner_requests_screen.dart';

class HomeScreenBody extends StatelessWidget {
  const HomeScreenBody({
    required this.currentIndex,
    required this.profile,
    required this.homeState,
    required this.latestStatus,
    required this.latestReason,
    required this.renewalAvailable,
    required this.showMoreJobsPill,
    required this.moreJobsLabel,
    required this.onScrollNotification,
    required this.onRefreshVerification,
    super.key,
  });

  final int currentIndex;
  final UserProfile profile;
  final HomeState homeState;
  final String? latestStatus;
  final String? latestReason;
  final bool renewalAvailable;
  final bool showMoreJobsPill;
  final String moreJobsLabel;
  final NotificationListenerCallback<ScrollNotification> onScrollNotification;
  final Future<void> Function() onRefreshVerification;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        NotificationListener<ScrollNotification>(
          onNotification: onScrollNotification,
          child: IndexedStack(
            index: currentIndex,
            children: [
              HomeFeedTabView(
                profile: profile,
                homeState: homeState,
                latestRequestStatus: latestStatus,
                latestReasonCode: latestReason,
                renewalAvailable: renewalAvailable,
                onVerificationReturn: onRefreshVerification,
                onRefresh: onRefreshVerification,
              ),
              HomeJobsTabView(homeState: homeState),
              HomeApplicationsTabView(
                isPharmacyOwner:
                    homeState.isPharmacyOwner && !homeState.isPharmacist,
                isLegalConsultant: homeState.isLegalConsultant,
              ),
              if (!homeState.isLegalConsultant && homeState.isPharmacist)
                const LegalOwnerRequestsView(),
              ProfileTabView(
                profile: profile,
                homeState: homeState,
                latestRequestStatus: latestStatus,
                onVerificationReturn: onRefreshVerification,
                onRefresh: onRefreshVerification,
              ),
            ],
          ),
        ),
        PositionedDirectional(
          top: AppSpacing.sm,
          start: 0,
          end: 0,
          child: IgnorePointer(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              child: showMoreJobsPill
                  ? Center(
                      key: const ValueKey('more-jobs-content'),
                      child: Semantics(
                        label: moreJobsLabel,
                        child: Material(
                          elevation: 2,
                          color: Theme.of(
                            context,
                          ).colorScheme.surfaceContainerHigh,
                          shape: const CircleBorder(),
                          child: const Padding(
                            padding: EdgeInsets.all(AppSpacing.sm),
                            child: Icon(Icons.keyboard_arrow_down_rounded),
                          ),
                        ),
                      ),
                    )
                  : const SizedBox.shrink(key: ValueKey('no-more-content')),
            ),
          ),
        ),
      ],
    );
  }
}
