import 'package:flutter/material.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/features/home/presentation/cubit/home_state.dart';

class HomeNavigationBar extends StatelessWidget {
  const HomeNavigationBar({
    required this.currentIndex,
    required this.isVisible,
    required this.homeState,
    required this.onDestinationSelected,
    super.key,
  });

  final int currentIndex;
  final bool isVisible;
  final HomeState homeState;
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    final showPharmacistConsultations =
        !homeState.isLegalConsultant && homeState.isPharmacist;

    return ClipRect(
      child: AnimatedAlign(
        alignment: Alignment.topCenter,
        heightFactor: isVisible ? 1 : 0,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: theme.colorScheme.outline),
            ),
          ),
          child: NavigationBar(
            selectedIndex: currentIndex,
            onDestinationSelected: onDestinationSelected,
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.home_outlined),
                selectedIcon: const Icon(Icons.home_rounded),
                label: l10n.navHome,
              ),
              NavigationDestination(
                icon: Icon(
                  homeState.isLegalConsultant
                      ? Icons.balance_outlined
                      : Icons.work_outline_rounded,
                ),
                selectedIcon: Icon(
                  homeState.isLegalConsultant
                      ? Icons.balance_rounded
                      : Icons.work_rounded,
                ),
                label: homeState.isLegalConsultant
                    ? l10n.legalConsultantRequestsTab
                    : homeState.isPharmacyOwner
                    ? l10n.homeMyJobsTitle
                    : l10n.navJobs,
              ),
              if (showPharmacistConsultations) ...[
                NavigationDestination(
                  icon: const Icon(Icons.assignment_outlined),
                  selectedIcon: const Icon(Icons.assignment_rounded),
                  label: l10n.applicationsMyTitle,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.gavel_outlined),
                  selectedIcon: const Icon(Icons.gavel_rounded),
                  label: l10n.legalOwnerMyRequests,
                ),
              ] else
                NavigationDestination(
                  icon: Icon(
                    homeState.isLegalConsultant
                        ? Icons.forum_outlined
                        : homeState.isPharmacyOwner
                        ? Icons.gavel_outlined
                        : Icons.assignment_outlined,
                  ),
                  selectedIcon: Icon(
                    homeState.isLegalConsultant
                        ? Icons.forum_rounded
                        : homeState.isPharmacyOwner
                        ? Icons.gavel_rounded
                        : Icons.assignment_rounded,
                  ),
                  label: homeState.isLegalConsultant
                      ? l10n.legalConsultantMyProposalsTab
                      : homeState.isPharmacyOwner
                      ? l10n.legalOwnerMyRequests
                      : l10n.applicationsMyTitle,
                ),
              NavigationDestination(
                icon: const Icon(Icons.person_outline_rounded),
                selectedIcon: const Icon(Icons.person_rounded),
                label: l10n.navProfile,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
