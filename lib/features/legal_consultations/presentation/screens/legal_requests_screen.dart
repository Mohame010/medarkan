import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_loading_skeleton.dart';
import 'package:medarkan/core/widgets/app_snack_bar.dart';
import 'package:medarkan/core/widgets/app_state_view.dart';
import 'package:medarkan/core/widgets/screen_wrapper.dart';
import 'package:medarkan/features/legal_consultations/domain/entities/legal_consultant_entities.dart';
import 'package:medarkan/features/legal_consultations/presentation/cubit/legal_consultant_cubits.dart';
import 'package:medarkan/features/legal_consultations/presentation/utils/legal_consultation_l10n.dart';
import 'package:medarkan/features/legal_consultations/presentation/utils/legal_consultation_memory_holder.dart';
import 'package:medarkan/features/legal_consultations/presentation/widgets/legal_request_card.dart';
import 'package:medarkan/features/legal_consultations/presentation/widgets/legal_request_filters_bar.dart';

export 'package:medarkan/features/legal_consultations/presentation/widgets/legal_request_filters_bar.dart'
    show LegalRequestLookups;

class LegalRequestsScreen extends StatelessWidget {
  const LegalRequestsScreen({
    required this.holder,
    this.directOnly = false,
    super.key,
  });

  final LegalConsultationMemoryHolder holder;
  final bool directOnly;

  @override
  Widget build(BuildContext context) => ScreenWrapper(
    scrollable: false,
    padding: EdgeInsetsDirectional.zero,
    appBar: AppBar(
      title: Text(
        directOnly
            ? context.l10n.legalDirectInquiriesTitle
            : context.l10n.legalRequestsTitle,
      ),
    ),
    child: LegalRequestsContent(holder: holder, directOnly: directOnly),
  );
}

class LegalRequestsContent extends StatelessWidget {
  const LegalRequestsContent({
    required this.holder,
    this.directOnly = false,
    super.key,
  });

  final LegalConsultationMemoryHolder holder;
  final bool directOnly;

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<LegalRequestListCubit, LegalRequestListState>(
        listenWhen: (previous, current) =>
            previous.errorCode != current.errorCode &&
            current.errorCode != null,
        listener: (context, state) => AppSnackBar.error(
          context,
          legalConsultationError(context.l10n, state.errorCode),
        ),
        builder: (context, state) {
          if (state.status == LegalLoadStatus.loading && state.items.isEmpty) {
            return Column(
              children: [
                if (!directOnly) LegalRequestFiltersBar(filters: state.filters),
                const Expanded(
                  child: Padding(
                    padding: EdgeInsets.all(AppSpacing.xl),
                    child: AppLoadingSkeleton(rows: 6),
                  ),
                ),
              ],
            );
          }
          if (state.status == LegalLoadStatus.failure && state.items.isEmpty) {
            return AppStateView(
              icon: Icons.error_outline,
              title: context.l10n.notificationsErrorTitle,
              body: legalConsultationError(context.l10n, state.errorCode),
              actionLabel: context.l10n.retryButton,
              onAction: context.read<LegalRequestListCubit>().load,
            );
          }

          return Column(
            children: [
              if (!directOnly) LegalRequestFiltersBar(filters: state.filters),
              Expanded(child: _requestBody(context, state)),
            ],
          );
        },
      );

  Widget _requestBody(BuildContext context, LegalRequestListState state) {
    if (state.status == LegalLoadStatus.failure && state.items.isEmpty) {
      return const SizedBox.shrink();
    }
    if (state.items.isEmpty) {
      return _scrollableStateView(
        context,
        AppStateView(
          icon: Icons.inbox_outlined,
          title: state.filters.query?.isNotEmpty == true
              ? context.l10n.legalRequestsSearchEmpty
              : context.l10n.legalRequestsEmpty,
          body: context.l10n.legalRequestsEmptyBody,
          actionLabel: state.filters.query?.isNotEmpty == true
              ? context.l10n.legalClearFilters
              : context.l10n.retryButton,
          onAction: state.filters.query?.isNotEmpty == true
              ? () => context.read<LegalRequestListCubit>().applyFilters(
                  LegalRequestFilters(
                    category: state.filters.category,
                    governorateId: state.filters.governorateId,
                    urgency: state.filters.urgency,
                  ),
                )
              : context.read<LegalRequestListCubit>().load,
        ),
      );
    }

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.metrics.extentAfter < 250) {
          context.read<LegalRequestListCubit>().loadMore();
        }
        return false;
      },
      child: RefreshIndicator(
        onRefresh: () =>
            context.read<LegalRequestListCubit>().load(refresh: true),
        child: ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
          itemCount: state.items.length + (state.loadingMore ? 1 : 0),
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
          itemBuilder: (context, index) {
            if (index == state.items.length) {
              return const Padding(
                padding: EdgeInsets.all(AppSpacing.md),
                child: Center(child: CircularProgressIndicator.adaptive()),
              );
            }
            final item = state.items[index];
            return LegalRequestCard(
              item: item,
              description: holder.description(item.id),
            );
          },
        ),
      ),
    );
  }

  Widget _scrollableStateView(BuildContext context, Widget child) =>
      LayoutBuilder(
        builder: (context, constraints) => RefreshIndicator(
          onRefresh: context.read<LegalRequestListCubit>().load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: child,
              ),
            ],
          ),
        ),
      );
}
