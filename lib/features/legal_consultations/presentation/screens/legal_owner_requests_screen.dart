import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/router/app_routes.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_loading_skeleton.dart';
import 'package:medarkan/core/widgets/app_state_view.dart';
import 'package:medarkan/core/widgets/screen_wrapper.dart';
import 'package:medarkan/features/legal_consultations/presentation/cubit/legal_owner_cubits.dart';
import 'package:medarkan/features/legal_consultations/presentation/utils/legal_consultation_l10n.dart';

class LegalOwnerRequestsScreen extends StatelessWidget {
  const LegalOwnerRequestsScreen({super.key});
  @override
  Widget build(BuildContext context) => ScreenWrapper(
    scrollable: false,
    appBar: AppBar(title: Text(context.l10n.legalOwnerMyRequests)),
    bottomNavigationBar: _NewConsultationButton(
      onPressed: () => _openCreateRequest(context),
    ),
    child: const LegalOwnerRequestsView(showCreateAction: false),
  );
}

class LegalOwnerRequestsView extends StatelessWidget {
  const LegalOwnerRequestsView({this.showCreateAction = true, super.key});

  final bool showCreateAction;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (showCreateAction)
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.xl,
            AppSpacing.md,
            AppSpacing.xl,
            AppSpacing.sm,
          ),
          child: _NewConsultationButton(
            onPressed: () => _openCreateRequest(context),
          ),
        ),
      Expanded(
        child:
            BlocBuilder<LegalOwnerRequestListCubit, LegalOwnerRequestListState>(
              builder: (context, state) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      AppSpacing.xl,
                      AppSpacing.md,
                      AppSpacing.xl,
                      AppSpacing.sm,
                    ),
                    child: Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: [
                        ChoiceChip(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                          label: Text(context.l10n.legalOwnerRequestsFilterAll),
                          selected: state.filters.status == null,
                          onSelected: (_) => context
                              .read<LegalOwnerRequestListCubit>()
                              .setStatusFilter(null),
                        ),
                        ChoiceChip(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                          label: Text(
                            context.l10n.legalOwnerRequestsFilterOpen,
                          ),
                          selected: state.filters.status == 'open',
                          onSelected: (selected) {
                            if (selected) {
                              context
                                  .read<LegalOwnerRequestListCubit>()
                                  .setStatusFilter('open');
                            }
                          },
                        ),
                        ChoiceChip(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                          label: Text(
                            context.l10n.legalOwnerRequestsFilterCancelled,
                          ),
                          selected: state.filters.status == 'cancelled',
                          onSelected: (selected) {
                            if (selected) {
                              context
                                  .read<LegalOwnerRequestListCubit>()
                                  .setStatusFilter('cancelled');
                            }
                          },
                        ),
                        ChoiceChip(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                          label: Text(
                            context.l10n.legalOwnerRequestsFilterExpired,
                          ),
                          selected: state.filters.status == 'expired',
                          onSelected: (selected) {
                            if (selected) {
                              context
                                  .read<LegalOwnerRequestListCubit>()
                                  .setStatusFilter('expired');
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                  Expanded(child: _requestBody(context, state)),
                ],
              ),
            ),
      ),
    ],
  );

  Widget _requestBody(BuildContext context, LegalOwnerRequestListState state) {
    if (state.status == LegalOwnerLoad.loading) {
      return const AppLoadingSkeleton(rows: 6);
    }
    if (state.status == LegalOwnerLoad.failure) {
      return _scrollableStateView(
        context,
        AppStateView(
          icon: Icons.error_outline,
          title: context.l10n.notificationsErrorTitle,
          body: state.errorCode ?? context.l10n.unexpectedError,
          actionLabel: context.l10n.retryButton,
          onAction: context.read<LegalOwnerRequestListCubit>().load,
        ),
      );
    }
    if (state.items.isEmpty) {
      return _scrollableStateView(
        context,
        AppStateView(
          icon: Icons.inbox_outlined,
          title: state.filters.status == null
              ? context.l10n.legalRequestsEmpty
              : context.l10n.legalOwnerRequestsFilterEmptyTitle,
          body: state.filters.status == null
              ? context.l10n.legalRequestsEmptyBody
              : context.l10n.legalOwnerRequestsFilterEmptyBody,
          actionLabel: context.l10n.retryButton,
          onAction: context.read<LegalOwnerRequestListCubit>().load,
        ),
      );
    }
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.metrics.extentAfter < 240 && state.hasMore) {
          context.read<LegalOwnerRequestListCubit>().loadMore();
        }
        return false;
      },
      child: RefreshIndicator(
        onRefresh: context.read<LegalOwnerRequestListCubit>().load,
        child: ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
          itemCount: state.items.length + (state.loadingMore ? 1 : 0),
          separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
          itemBuilder: (context, i) {
            if (i == state.items.length) {
              return const Padding(
                padding: EdgeInsets.all(AppSpacing.md),
                child: Center(child: CircularProgressIndicator()),
              );
            }

            final r = state.items[i];
            return Card(
              child: ListTile(
                leading: Icon(_icon(r.status)),
                title: Text(r.title),
                subtitle: Text(
                  '${legalSpecialtyName(context.l10n, r.category)} · ${_status(context, r.status)}',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () =>
                    context.push(AppRoutes.legalOwnerRequestLocation(r.id)),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _scrollableStateView(BuildContext context, Widget child) =>
      LayoutBuilder(
        builder: (context, constraints) => RefreshIndicator(
          onRefresh: context.read<LegalOwnerRequestListCubit>().load,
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

  static IconData _icon(String status) => switch (status) {
    'open' => Icons.schedule,
    'matched' => Icons.handshake_outlined,
    'completed' => Icons.check_circle_outline,
    'cancelled' => Icons.cancel_outlined,
    'expired' => Icons.timer_off_outlined,
    _ => Icons.description_outlined,
  };
  String _status(BuildContext c, String s) => switch (s) {
    'open' => c.l10n.legalOwnerStatusOpen,
    'matched' => c.l10n.legalOwnerStatusMatched,
    'completed' => c.l10n.legalOwnerStatusCompleted,
    'cancelled' => c.l10n.legalOwnerStatusCancelled,
    'expired' => c.l10n.legalOwnerStatusExpired,
    _ => s,
  };
}

class _NewConsultationButton extends StatelessWidget {
  const _NewConsultationButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(
      minHeight: AppSpacing.minTouchTarget,
      minWidth: double.infinity,
    ),
    child: ElevatedButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.add_rounded),
      label: Text(context.l10n.legalOwnerNewRequest),
    ),
  );
}

Future<void> _openCreateRequest(BuildContext context) async {
  await context.push(AppRoutes.legalOwnerCreate);
  if (!context.mounted) return;
  await context.read<LegalOwnerRequestListCubit>().load(refresh: true);
}
