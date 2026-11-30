import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_loading_skeleton.dart';
import 'package:medarkan/core/widgets/app_snack_bar.dart';
import 'package:medarkan/core/widgets/app_state_view.dart';
import 'package:medarkan/core/widgets/screen_wrapper.dart';
import 'package:medarkan/features/urgent/domain/entities/urgent_entities.dart';
import 'package:medarkan/features/urgent/presentation/cubit/urgent_responses_cubit.dart';
import 'package:medarkan/features/urgent/presentation/urgent_l10n.dart';
import 'package:medarkan/features/urgent/presentation/widgets/urgent_contact_dialog.dart';
import 'package:medarkan/features/urgent/presentation/widgets/urgent_response_card.dart';
import 'package:medarkan/features/urgent/presentation/widgets/urgent_responses_filter_bar.dart';

class UrgentResponsesScreen extends StatefulWidget {
  const UrgentResponsesScreen({super.key});

  @override
  State<UrgentResponsesScreen> createState() => _UrgentResponsesScreenState();
}

class _UrgentResponsesScreenState extends State<UrgentResponsesScreen> {
  UrgentResponseFilter _selectedFilter = UrgentResponseFilter.all;

  @override
  void initState() {
    super.initState();
    context.read<UrgentResponsesCubit>().load();
  }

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

  List<UrgentMyResponse> _filterAndSortItems(List<UrgentMyResponse> items) {
    final sorted = [...items]..sort((a, b) {
        if (a.isChosen && !b.isChosen) return -1;
        if (!a.isChosen && b.isChosen) return 1;
        return b.startsAt.compareTo(a.startsAt);
      });

    return switch (_selectedFilter) {
      UrgentResponseFilter.chosen =>
        sorted.where((i) => i.isChosen).toList(growable: false),
      UrgentResponseFilter.pending => sorted
          .where((i) => i.status == 'submitted')
          .toList(growable: false),
      UrgentResponseFilter.all => sorted,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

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
        final appBar = AppBar(title: Text(l10n.urgentMyResponses));

        if (state.loading && state.items.isEmpty) {
          return ScreenWrapper(
            scrollable: false,
            maxWidth: 560.0,
            appBar: appBar,
            child: const AppLoadingSkeleton(rows: 4),
          );
        }

        if (state.errorCode != null && state.items.isEmpty) {
          return ScreenWrapper(
            scrollable: false,
            maxWidth: 560.0,
            appBar: appBar,
            child: AppStateView(
              icon: Icons.error_outline_rounded,
              title: urgentErrorMessage(l10n, state.errorCode),
              body: l10n.urgentLoadError,
              actionLabel: l10n.retryButton,
              onAction: context.read<UrgentResponsesCubit>().load,
            ),
          );
        }

        if (state.items.isEmpty) {
          return ScreenWrapper(
            scrollable: false,
            maxWidth: 560.0,
            appBar: appBar,
            child: AppStateView(
              icon: Icons.history_rounded,
              title: l10n.urgentResponsesEmptyTitle,
              body: l10n.urgentResponsesEmptyBody,
            ),
          );
        }

        var chosenCount = 0;
        var pendingCount = 0;
        for (final item in state.items) {
          if (item.isChosen) chosenCount++;
          if (item.status == 'submitted') pendingCount++;
        }

        final filteredItems = _filterAndSortItems(state.items);

        return ScreenWrapper(
          scrollable: false,
          maxWidth: 560.0,
          appBar: appBar,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              UrgentResponsesFilterBar(
                selected: _selectedFilter,
                allCount: state.items.length,
                chosenCount: chosenCount,
                pendingCount: pendingCount,
                onSelected: (filter) =>
                    setState(() => _selectedFilter = filter),
              ),
              const SizedBox(height: AppSpacing.lg),
              Expanded(
                child: _ResponsesListView(
                  items: filteredItems,
                  onRefresh: context.read<UrgentResponsesCubit>().load,
                  onContact: _showContact,
                  onWithdraw: _confirmWithdraw,
                  onResetFilter: () => setState(
                    () => _selectedFilter = UrgentResponseFilter.all,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ResponsesListView extends StatelessWidget {
  const _ResponsesListView({
    required this.items,
    required this.onRefresh,
    required this.onContact,
    required this.onWithdraw,
    required this.onResetFilter,
  });

  final List<UrgentMyResponse> items;
  final RefreshCallback onRefresh;
  final ValueChanged<UrgentMyResponse> onContact;
  final ValueChanged<UrgentMyResponse> onWithdraw;
  final VoidCallback onResetFilter;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: items.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                const SizedBox(height: AppSpacing.xxl),
                AppStateView(
                  icon: Icons.filter_list_off_rounded,
                  title: l10n.urgentResponsesFilteredEmptyTitle,
                  body: l10n.urgentResponsesFilteredEmptyBody,
                  actionLabel: l10n.urgentFilterAll,
                  onAction: onResetFilter,
                ),
              ],
            )
          : ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: items.length,
              separatorBuilder: (_, __) =>
                  const SizedBox(height: AppSpacing.md),
              itemBuilder: (context, index) {
                final item = items[index];
                return UrgentResponseCard(
                  key: ValueKey(item.id),
                  response: item,
                  onContact: () => onContact(item),
                  onWithdraw: () => onWithdraw(item),
                );
              },
            ),
    );
  }
}
