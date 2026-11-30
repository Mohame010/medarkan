import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/router/app_routes.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_icon_box.dart';
import 'package:medarkan/core/widgets/app_status_badge.dart';
import 'package:medarkan/features/urgent/presentation/cubit/urgent_list_cubit.dart';
import 'package:medarkan/features/urgent/presentation/widgets/urgent_home_strip_skeleton.dart';
import 'package:medarkan/features/urgent/presentation/widgets/urgent_request_card.dart';

const _homeCardHeight = 325.0;

class UrgentHomeStrip extends StatefulWidget {
  const UrgentHomeStrip({super.key});

  @override
  State<UrgentHomeStrip> createState() => _UrgentHomeStripState();
}

class _UrgentHomeStripState extends State<UrgentHomeStrip> {
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    context.read<UrgentListCubit>().load();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return BlocBuilder<UrgentListCubit, UrgentListState>(
      buildWhen: (a, b) => a.status != b.status || a.items != b.items,
      builder: (context, state) {
        if (state.status == UrgentLoadStatus.loading ||
            state.status == UrgentLoadStatus.initial) {
          return const UrgentHomeStripSkeleton(cardHeight: _homeCardHeight);
        }

        if (state.items.isEmpty) return const SizedBox.shrink();

        final items = state.items.take(5).toList(growable: false);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const AppIconBox(
                  icon: Icons.emergency_rounded,
                  tone: AppTone.error,
                  size: 32,
                  iconSize: 18,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    children: [
                      Text(
                        l10n.urgentTitle,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      AppStatusBadge(
                        label: l10n.urgentLiveLabel,
                        icon: Icons.circle,
                        tone: AppTone.error,
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () => context.push(AppRoutes.urgentRequests),
                  child: Text(l10n.urgentSeeAll),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Container(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                ),
                child: Text(
                  l10n.urgentNearYou(
                    state.liveCount > 0 ? state.liveCount : items.length,
                  ),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onPrimaryContainer,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              height: MediaQuery.textScalerOf(context).scale(_homeCardHeight),
              child: PageView.builder(
                controller: _pageController,
                itemCount: items.length,
                itemBuilder: (context, index) => UrgentRequestCard(
                  request: items[index],
                  onRespond: () => context.push(AppRoutes.urgentRequests),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
        );
      },
    );
  }
}
