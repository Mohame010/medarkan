import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/router/app_routes.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_icon_box.dart';
import 'package:medarkan/core/widgets/app_loading_skeleton.dart';
import 'package:medarkan/core/widgets/app_section_card.dart';
import 'package:medarkan/features/applications/presentation/cubit/my_applications_cubit.dart';
import 'package:medarkan/features/applications/presentation/cubit/owner_applications_feed_cubit.dart';
import 'package:medarkan/features/applications/presentation/widgets/owner_application_feed_card.dart';

class HomeOwnerApplicationsSection extends StatelessWidget {
  const HomeOwnerApplicationsSection({super.key});

  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<OwnerApplicationsFeedCubit, OwnerApplicationsFeedState>(
    buildWhen: (previous, current) =>
        previous.status != current.status || previous.items != current.items,
    builder: (context, state) {
      final loading =
          state.status == ApplicationsListStatus.initial ||
          (state.status == ApplicationsListStatus.loading &&
              state.items.isEmpty);
      if (!loading && state.items.isEmpty) return const SizedBox.shrink();
      final items = state.items.take(3).toList(growable: false);
      final theme = Theme.of(context);

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AppIconBox(
                      icon: Icons.how_to_reg_outlined,
                      tone: AppTone.primary,
                      size: AppSpacing.huge,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.l10n.applicationsLatestTitle,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            context.l10n.applicationsLatestHelper,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                if (loading)
                  const AppLoadingSkeleton(rows: 3)
                else
                  for (var index = 0; index < items.length; index++) ...[
                    OwnerApplicationFeedCard(
                      key: ValueKey(items[index].id),
                      application: items[index],
                      onTap: () => context.push(
                        AppRoutes.ownerApplicationsLocation(
                          items[index].jobId,
                        ),
                      ),
                    ),
                    if (index != items.length - 1)
                      const SizedBox(height: AppSpacing.md),
                  ],
                const SizedBox(height: AppSpacing.md),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton.icon(
                    onPressed: () =>
                        context.push(AppRoutes.ownerApplicationsFeed),
                    iconAlignment: IconAlignment.end,
                    icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                    label: Text(context.l10n.homeSectionViewAll),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
        ],
      );
    },
  );
}
