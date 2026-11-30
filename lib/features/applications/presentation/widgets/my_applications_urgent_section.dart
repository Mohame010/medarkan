import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medarkan/core/di/injection_container.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/router/app_routes.dart';
import 'package:medarkan/core/theme/app_colors.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_loading_skeleton.dart';
import 'package:medarkan/core/widgets/app_snack_bar.dart';
import 'package:medarkan/features/urgent/domain/entities/urgent_entities.dart';
import 'package:medarkan/features/urgent/presentation/cubit/urgent_responses_cubit.dart';
import 'package:medarkan/features/urgent/presentation/urgent_l10n.dart';
import 'package:medarkan/features/urgent/presentation/widgets/urgent_contact_dialog.dart';
import 'package:medarkan/features/urgent/presentation/widgets/urgent_response_card.dart';

class MyApplicationsUrgentSection extends StatelessWidget {
  const MyApplicationsUrgentSection({this.cubit, super.key});

  final UrgentResponsesCubit? cubit;

  @override
  Widget build(BuildContext context) {
    if (cubit != null) {
      return BlocProvider<UrgentResponsesCubit>.value(
        value: cubit!,
        child: const _MyApplicationsUrgentContent(),
      );
    }
    return BlocProvider(
      create: (_) => sl<UrgentResponsesCubit>()..load(),
      child: const _MyApplicationsUrgentContent(),
    );
  }
}

class _MyApplicationsUrgentContent extends StatefulWidget {
  const _MyApplicationsUrgentContent();

  @override
  State<_MyApplicationsUrgentContent> createState() =>
      _MyApplicationsUrgentContentState();
}

class _MyApplicationsUrgentContentState
    extends State<_MyApplicationsUrgentContent> {
  Future<void> _showContact(UrgentMyResponse response) async {
    final result = await context.read<UrgentResponsesCubit>().matchContact(
      response.requestId,
    );
    if (!mounted) return;
    final phone = result.dataOrNull;
    if (phone == null) {
      AppSnackBar.error(context, context.l10n.urgentContactUnavailable);
      return;
    }
    await showUrgentContactDialog(context, phone);
  }

  Future<void> _confirmWithdraw(UrgentMyResponse response) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.urgentWithdrawConfirmTitle),
        content: Text(l10n.urgentWithdrawConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancelButton),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.urgentWithdraw),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await context.read<UrgentResponsesCubit>().withdraw(response.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return BlocConsumer<UrgentResponsesCubit, UrgentResponsesState>(
      listenWhen: (prev, current) => prev.errorCode != current.errorCode,
      listener: (context, state) {
        if (state.errorCode != null && state.items.isNotEmpty) {
          AppSnackBar.error(
            context,
            urgentErrorMessage(context.l10n, state.errorCode),
          );
        }
      },
      builder: (context, state) {
        if (state.loading && state.items.isEmpty) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: AppLoadingSkeleton(rows: 2),
          );
        }

        final items = state.items;

        return Card(
          elevation: 0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            side: BorderSide(
              color: isDark
                  ? theme.colorScheme.outlineVariant
                  : AppColors.outlineLight,
            ),
          ),
          color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
          child: Padding(
            padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: const Color(0xFFD97706).withAlpha(30),
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusMd,
                        ),
                      ),
                      child: const Icon(
                        Icons.bolt_rounded,
                        color: Color(0xFFD97706),
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.urgentMyResponsesSectionTitle,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (items.isNotEmpty)
                            Text(
                              l10n.urgentMyResponsesTab,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: isDark
                                    ? AppColors.textSecondaryDark
                                    : AppColors.textSecondaryLight,
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (items.isNotEmpty)
                      TextButton(
                        onPressed: () =>
                            context.push(AppRoutes.urgentResponses),
                        child: Text(l10n.urgentSeeAll),
                      ),
                  ],
                ),
                if (items.isEmpty) ...[
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    l10n.urgentResponsesEmptyBody,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: isDark
                          ? AppColors.textSecondaryDark
                          : AppColors.textSecondaryLight,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  OutlinedButton.icon(
                    onPressed: () => context.push(AppRoutes.urgentRequests),
                    icon: const Icon(Icons.search_rounded, size: 18),
                    label: Text(l10n.urgentBrowseAction),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(42),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusMd,
                        ),
                      ),
                    ),
                  ),
                ] else ...[
                  const SizedBox(height: AppSpacing.md),
                  for (final item in items.take(1)) ...[
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: UrgentResponseCard(
                        response: item,
                        onContact: () => _showContact(item),
                        onWithdraw: () => _confirmWithdraw(item),
                      ),
                    ),
                  ],
                  if (items.length > 1) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Center(
                      child: TextButton.icon(
                        onPressed: () =>
                            context.push(AppRoutes.urgentResponses),
                        icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                        label: Text(l10n.urgentViewAllResponses),
                      ),
                    ),
                  ],
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
