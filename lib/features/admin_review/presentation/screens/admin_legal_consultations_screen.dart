import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_loading_skeleton.dart';
import 'package:medarkan/core/widgets/app_snack_bar.dart';
import 'package:medarkan/core/widgets/app_state_view.dart';
import 'package:medarkan/core/widgets/screen_wrapper.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_legal_consultations_cubit.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_legal_consultations_state.dart';
import 'package:medarkan/features/admin_review/presentation/utils/admin_review_l10n.dart';
import 'package:medarkan/features/admin_review/presentation/widgets/admin_legal_consultation_card.dart';

class AdminLegalConsultationsScreen extends StatefulWidget {
  const AdminLegalConsultationsScreen({super.key});

  @override
  State<AdminLegalConsultationsScreen> createState() =>
      _AdminLegalConsultationsScreenState();
}

class _AdminLegalConsultationsScreenState
    extends State<AdminLegalConsultationsScreen> {
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients ||
        _scrollController.position.extentAfter > 300) {
      return;
    }
    context.read<AdminLegalConsultationsCubit>().loadMore();
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<
      AdminLegalConsultationsCubit,
      AdminLegalConsultationsState
    >(
      listenWhen: (previous, current) =>
          previous.errorCode != current.errorCode ||
          previous.action != current.action,
      listener: (context, state) {
        if (state.errorCode != null) {
          AppSnackBar.error(
            context,
            adminErrorMessage(l10n, state.errorCode),
          );
        } else if (state.action == 'accepted') {
          AppSnackBar.success(context, l10n.adminLegalAcceptedSuccess);
        } else if (state.action == 'completed') {
          AppSnackBar.success(context, l10n.adminLegalCompletedSuccess);
        }
      },
      builder: (context, state) => ScreenWrapper(
        scrollable: false,
        padding: EdgeInsetsDirectional.zero,
        appBar: AppBar(title: Text(l10n.adminLegalTitle)),
        child: Column(
          children: [
            _FilterBar(
              selected: state.filterStatus,
              onSelect: (status) =>
                  context.read<AdminLegalConsultationsCubit>().load(
                    status: status,
                  ),
            ),
            Expanded(child: _body(context, state)),
          ],
        ),
      ),
    );
  }

  Widget _body(BuildContext context, AdminLegalConsultationsState state) {
    final l10n = context.l10n;
    if (state.status == AdminLegalLoad.loading && state.items.isEmpty) {
      return const SingleChildScrollView(child: AppLoadingSkeleton(rows: 5));
    }
    if (state.status == AdminLegalLoad.failure && state.items.isEmpty) {
      return AppStateView(
        icon: Icons.error_outline_rounded,
        title: l10n.notificationsErrorTitle,
        body: adminErrorMessage(l10n, state.errorCode),
        actionLabel: l10n.retryButton,
        onAction: () => context.read<AdminLegalConsultationsCubit>().load(
          status: state.filterStatus,
        ),
      );
    }
    if (state.items.isEmpty) {
      return AppStateView(
        icon: Icons.balance_outlined,
        title: l10n.adminLegalEmptyTitle,
        body: l10n.adminLegalEmptyBody,
      );
    }

    return RefreshIndicator(
      onRefresh: () => context.read<AdminLegalConsultationsCubit>().load(
        status: state.filterStatus,
      ),
      child: ListView.separated(
        controller: _scrollController,
        padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
        itemCount: state.items.length + (state.loadingMore ? 1 : 0),
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
        itemBuilder: (context, index) {
          if (index == state.items.length) {
            return const Padding(
              padding: EdgeInsetsDirectional.all(AppSpacing.lg),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          final item = state.items[index];
          return AdminLegalConsultationCard(
            key: ValueKey(item.id),
            item: item,
            isActing: state.actingId == item.id,
            proposals: state.proposalsByRequestId[item.id],
            isLoadingProposals: state.loadingProposalsIds.contains(item.id),
            onLoadProposals: () => context
                .read<AdminLegalConsultationsCubit>()
                .loadProposals(item.id),
            onAccept: () =>
                context.read<AdminLegalConsultationsCubit>().accept(item.id),
            onComplete: () => _confirmComplete(context, item.id),
          );
        },
      ),
    );
  }

  Future<void> _confirmComplete(BuildContext context, String requestId) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.adminLegalCompleteAction),
        content: Text(l10n.adminLegalCompleteConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancelButton),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.adminLegalCompleteAction),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await context.read<AdminLegalConsultationsCubit>().complete(requestId);
    }
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({required this.selected, required this.onSelect});

  final String? selected;
  final ValueChanged<String?> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final filters = <(String?, String)>[
      (null, l10n.legalOwnerFilterAll),
      ('open', l10n.legalOwnerStatusOpen),
      ('matched', l10n.adminLegalStatusAccepted),
      ('completed', l10n.legalOwnerStatusCompleted),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.xl,
        AppSpacing.md,
        AppSpacing.xl,
        AppSpacing.sm,
      ),
      child: Row(
        children: [
          for (final (code, label) in filters)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
              child: ChoiceChip(
                label: Text(label),
                selected: selected == code,
                onSelected: (_) => onSelect(code),
              ),
            ),
        ],
      ),
    );
  }
}
