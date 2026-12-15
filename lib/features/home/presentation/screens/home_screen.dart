import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/notifications/notification_tap_coordinator.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_loading_skeleton.dart';
import 'package:medarkan/core/widgets/screen_wrapper.dart';
import 'package:medarkan/features/home/presentation/cubit/home_cubit.dart';
import 'package:medarkan/features/home/presentation/cubit/home_state.dart';
import 'package:medarkan/features/home/presentation/widgets/home_error_view.dart';
import 'package:medarkan/features/home/presentation/widgets/home_navigation_bar.dart';
import 'package:medarkan/features/home/presentation/widgets/home_screen_body.dart';
import 'package:medarkan/features/jobs/presentation/cubit/job_list_cubit.dart';
import 'package:medarkan/features/jobs/presentation/cubit/job_list_state.dart';
import 'package:medarkan/features/jobs/presentation/cubit/seeker_job_search_cubit.dart';
import 'package:medarkan/features/jobs/presentation/cubit/seeker_job_search_state.dart';
import 'package:medarkan/features/notifications/presentation/widgets/notification_badge_button.dart';
import 'package:medarkan/features/verification/presentation/cubit/verification_status_cubit.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  bool _isBottomNavigationBarVisible = true;
  bool _hasMoreJobsContentBelow = false;

  void _onVerificationStatusChanged() => unawaited(_refreshVerification());

  @override
  void initState() {
    super.initState();
    NotificationTapCoordinator.verificationStatusChangedTick.addListener(
      _onVerificationStatusChanged,
    );
  }

  @override
  void dispose() {
    NotificationTapCoordinator.verificationStatusChangedTick.removeListener(
      _onVerificationStatusChanged,
    );
    super.dispose();
  }

  void _updateScrollState({bool? showNavigationBar, bool? hasMoreJobs}) {
    void apply() {
      if (!mounted) return;
      final nextNav = showNavigationBar ?? _isBottomNavigationBarVisible;
      final nextMore = hasMoreJobs ?? _hasMoreJobsContentBelow;
      if (nextNav == _isBottomNavigationBarVisible &&
          nextMore == _hasMoreJobsContentBelow) {
        return;
      }
      setState(() {
        _isBottomNavigationBarVisible = nextNav;
        _hasMoreJobsContentBelow = nextMore;
      });
    }

    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) => apply());
    } else {
      apply();
    }
  }

  bool _onScrollNotification(ScrollNotification notification) {
    if (notification.metrics.axis != Axis.vertical) return false;

    final hasMore = notification.metrics.extentAfter > AppSpacing.xxl;
    if (_currentIndex == 1 && hasMore != _hasMoreJobsContentBelow) {
      _updateScrollState(hasMoreJobs: hasMore);
    }
    final homeState = context.read<HomeCubit>().state;
    final profileIndex =
        !homeState.isLegalConsultant && homeState.isPharmacist ? 4 : 3;
    if (_currentIndex == profileIndex) {
      if (!_isBottomNavigationBarVisible) {
        _updateScrollState(showNavigationBar: true);
      }
      return false;
    }
    if (notification.metrics.pixels <= 0 && !_isBottomNavigationBarVisible) {
      _updateScrollState(showNavigationBar: true);
      return false;
    }
    if (notification is! UserScrollNotification) return false;
    final shouldShow = switch (notification.direction) {
      ScrollDirection.forward => true,
      ScrollDirection.reverse => false,
      ScrollDirection.idle => _isBottomNavigationBarVisible,
    };
    if (shouldShow != _isBottomNavigationBarVisible) {
      _updateScrollState(showNavigationBar: shouldShow);
    }
    return false;
  }

  void _selectTab(int index) {
    setState(() {
      _currentIndex = index;
      _isBottomNavigationBarVisible = true;
      _hasMoreJobsContentBelow = false;
    });
  }

  Future<void> _refreshVerification() => Future.wait([
    context.read<HomeCubit>().loadProfile(),
    context.read<VerificationStatusCubit>().load(),
  ]);

  String _resolveTitle(
    BuildContext context,
    int index, {
    required bool isPharmacyOwner,
    required bool isPharmacist,
    required bool isLegalConsultant,
  }) {
    final l10n = context.l10n;
    final hasPharmacistConsultations = !isLegalConsultant && isPharmacist;
    return switch (index) {
      0 => l10n.homeTitle,
      1 =>
        isLegalConsultant
            ? l10n.legalConsultantRequestsTab
            : isPharmacyOwner
            ? l10n.homeMyJobsTitle
            : l10n.navJobs,
      2 =>
        isLegalConsultant
            ? l10n.legalConsultantMyProposalsTab
            : hasPharmacistConsultations
            ? l10n.applicationsMyTitle
            : isPharmacyOwner
            ? l10n.legalOwnerMyRequests
            : l10n.applicationsMyTitle,
      3 =>
        hasPharmacistConsultations
            ? l10n.legalOwnerMyRequests
            : l10n.navProfile,
      4 => l10n.navProfile,
      _ => l10n.homeTitle,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<HomeCubit>();

    return BlocConsumer<HomeCubit, HomeState>(
      listenWhen: (prev, curr) =>
          prev.isPractitioner != curr.isPractitioner ||
          prev.isPharmacyOwner != curr.isPharmacyOwner ||
          prev.isLegalConsultant != curr.isLegalConsultant ||
          prev.status != curr.status,
      listener: (context, state) {
        if (state.isPractitioner && !state.isLegalConsultant) {
          final seekerCubit = context.read<SeekerJobSearchCubit>();
          if (seekerCubit.state.status == SeekerJobSearchStatus.initial ||
              seekerCubit.state.status == SeekerJobSearchStatus.failure) {
            seekerCubit.load();
          }
        }
        if (state.isPharmacyOwner && !state.isLegalConsultant) {
          final jobListCubit = context.read<JobListCubit>();
          if (jobListCubit.state.status == JobListStatus.initial ||
              jobListCubit.state.status == JobListStatus.failure) {
            jobListCubit.load();
          }
        }
      },
      builder: (context, state) {
        if (state.isLoading) {
          return ScreenWrapper(
            appBar: AppBar(title: const Text('')),
            child: const AppLoadingSkeleton(rows: 6),
          );
        }
        if (state.status == HomeStatus.error) {
          return ScreenWrapper(
            appBar: AppBar(title: Text(l10n.homeTitle)),
            child: HomeErrorView(onRetry: cubit.loadProfile),
          );
        }
        final profile = state.profile;
        if (profile == null) return const SizedBox.shrink();

        return BlocBuilder<VerificationStatusCubit, VerificationStatusState>(
          builder: (context, verificationState) {
            final latestStatus = verificationState is VerificationStatusLoaded
                ? verificationState.request?.status
                : null;
            final latestReason = verificationState is VerificationStatusLoaded
                ? verificationState.request?.reasonCode
                : null;
            final renewalAvailable =
                verificationState is VerificationStatusLoaded &&
                verificationState.renewalAvailable;

            return ScreenWrapper(
              scrollable: false,
              paddedBottomBar: false,
              padding: EdgeInsetsDirectional.zero,
              appBar: AppBar(
                title: Text(
                  _resolveTitle(
                    context,
                    _currentIndex,
                    isPharmacyOwner: state.isPharmacyOwner,
                    isPharmacist: state.isPharmacist,
                    isLegalConsultant: state.isLegalConsultant,
                  ),
                ),
                actions: const [NotificationBadgeButton()],
              ),
              bottomNavigationBar: HomeNavigationBar(
                currentIndex: _currentIndex,
                isVisible: _isBottomNavigationBarVisible,
                homeState: state,
                onDestinationSelected: _selectTab,
              ),
              child: HomeScreenBody(
                currentIndex: _currentIndex,
                profile: profile,
                homeState: state,
                latestStatus: latestStatus,
                latestReason: latestReason,
                renewalAvailable: renewalAvailable,
                showMoreJobsPill:
                    _currentIndex == 1 &&
                    !_isBottomNavigationBarVisible &&
                    _hasMoreJobsContentBelow,
                moreJobsLabel: l10n.jobsMoreContentHint,
                onScrollNotification: _onScrollNotification,
                onRefreshVerification: _refreshVerification,
              ),
            );
          },
        );
      },
    );
  }
}
