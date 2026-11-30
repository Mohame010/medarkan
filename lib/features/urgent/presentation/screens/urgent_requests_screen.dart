import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_colors.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_loading_skeleton.dart';
import 'package:medarkan/core/widgets/app_snack_bar.dart';
import 'package:medarkan/core/widgets/app_state_view.dart';
import 'package:medarkan/core/widgets/app_text_field.dart';
import 'package:medarkan/core/widgets/screen_wrapper.dart';
import 'package:medarkan/features/urgent/presentation/cubit/urgent_list_cubit.dart';
import 'package:medarkan/features/urgent/presentation/urgent_l10n.dart';
import 'package:medarkan/features/urgent/presentation/widgets/urgent_request_card.dart';

class UrgentRequestsScreen extends StatefulWidget {
  const UrgentRequestsScreen({super.key});

  @override
  State<UrgentRequestsScreen> createState() => _UrgentRequestsScreenState();
}

class _UrgentRequestsScreenState extends State<UrgentRequestsScreen> {
  @override
  void initState() {
    super.initState();
    context.read<UrgentListCubit>().load();
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<UrgentListCubit, UrgentListState>(
        listenWhen: (a, b) =>
            a.errorCode != b.errorCode ||
            a.actionSucceeded != b.actionSucceeded,
        listener: (context, state) {
          if (state.actionSucceeded) {
            AppSnackBar.success(context, context.l10n.urgentResponseSuccess);
          } else if (state.errorCode != null) {
            AppSnackBar.error(
              context,
              urgentErrorMessage(context.l10n, state.errorCode),
            );
          }
        },
        builder: (context, state) => ScreenWrapper(
          scrollable: false,
          appBar: AppBar(title: Text(context.l10n.urgentTitle)),
          child: _body(context, state),
        ),
      );

  Widget _body(BuildContext context, UrgentListState state) {
    if (state.status == UrgentLoadStatus.loading && state.items.isEmpty) {
      return const AppLoadingSkeleton(rows: 4);
    }
    if ((state.status == UrgentLoadStatus.error ||
            state.status == UrgentLoadStatus.offline) &&
        state.items.isEmpty) {
      return AppStateView(
        icon: state.status == UrgentLoadStatus.offline
            ? Icons.cloud_off_outlined
            : Icons.error_outline,
        title: context.l10n.urgentLoadError,
        body: context.l10n.urgentLoadError,
        actionLabel: context.l10n.retryButton,
        onAction: context.read<UrgentListCubit>().load,
      );
    }
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.metrics.extentAfter < 240) {
          context.read<UrgentListCubit>().loadMore();
        }
        return false;
      },
      child: RefreshIndicator(
        onRefresh: context.read<UrgentListCubit>().load,
        child: state.items.isEmpty
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  AppStateView(
                    icon: Icons.bolt_outlined,
                    title: context.l10n.urgentEmptyTitle,
                    body: context.l10n.urgentEmptyBody,
                  ),
                ],
              )
            : ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: state.items.length +
                    (state.status == UrgentLoadStatus.loadingMore ? 1 : 0),
                separatorBuilder: (_, __) =>
                    const SizedBox(height: AppSpacing.md),
                itemBuilder: (context, index) {
                  if (index == state.items.length) {
                    return const Padding(
                      padding: EdgeInsets.all(AppSpacing.md),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  final request = state.items[index];
                  return UrgentRequestCard(
                    request: request,
                    busy: state.actingId == request.id,
                    onRespond: () => _showResponseSheet(context, request.id),
                  );
                },
              ),
      ),
    );
  }

  Future<void> _showResponseSheet(
    BuildContext context,
    String requestId,
  ) async {
    final cubit = context.read<UrgentListCubit>();
    var eta = 30;
    var consent = false;
    var contactPhone = '';
    final response = await showModalBottomSheet<
        ({int etaMinutes, bool consent, String? contactPhone})>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusXl),
        ),
      ),
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setLocalState) => SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsetsDirectional.fromSTEB(
              AppSpacing.xl,
              AppSpacing.xl,
              AppSpacing.xl,
              AppSpacing.xl + MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  context.l10n.urgentEta,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.sm,
                  children: [
                    for (final value in const [15, 30, 60, 90, 120])
                      ChoiceChip(
                        label: Text(context.l10n.urgentEtaMinutes(value)),
                        selected: eta == value,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusFull),
                        ),
                        onSelected: (_) => setLocalState(() => eta = value),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: consent,
                  onChanged: (value) =>
                      setLocalState(() => consent = value ?? false),
                  title: Text(
                    context.l10n.urgentConsent,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                Text(
                  context.l10n.urgentOwnerChooses,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textMutedLight,
                      ),
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  label: context.l10n.urgentOptionalContactPhone,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.done,
                  onChanged: (value) => contactPhone = value,
                ),
                const SizedBox(height: AppSpacing.lg),
                SizedBox(
                  height: 48,
                  child: FilledButton(
                    onPressed: consent
                        ? () {
                            final normalizedPhone = contactPhone.trim();
                            Navigator.pop(sheetContext, (
                              etaMinutes: eta,
                              consent: consent,
                              contactPhone: normalizedPhone.isEmpty
                                  ? null
                                  : normalizedPhone,
                            ));
                          }
                        : null,
                    child: Text(context.l10n.urgentAvailableAction),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (response == null || !mounted) return;
    await cubit.respond(
      requestId,
      response.etaMinutes,
      response.consent,
      contactPhone: response.contactPhone,
    );
  }
}
