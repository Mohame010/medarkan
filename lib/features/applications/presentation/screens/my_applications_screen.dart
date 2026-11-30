import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/router/app_routes.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_loading_skeleton.dart';
import 'package:medarkan/core/widgets/app_snack_bar.dart';
import 'package:medarkan/core/widgets/app_state_view.dart';
import 'package:medarkan/core/widgets/screen_wrapper.dart';
import 'package:medarkan/features/applications/presentation/cubit/my_applications_cubit.dart';
import 'package:medarkan/features/applications/presentation/utils/application_l10n.dart';
import 'package:medarkan/features/applications/presentation/widgets/application_quota_card.dart';
import 'package:medarkan/features/applications/presentation/widgets/application_status_filter.dart';
import 'package:medarkan/features/applications/presentation/widgets/my_application_card.dart';
import 'package:medarkan/features/applications/presentation/widgets/my_applications_urgent_section.dart';

class MyApplicationsScreen extends StatelessWidget {
  const MyApplicationsScreen({super.key});

  @override
  Widget build(BuildContext context) => ScreenWrapper(
    scrollable: false,
    padding: EdgeInsetsDirectional.zero,
    appBar: AppBar(title: Text(context.l10n.applicationsMyTitle)),
    child: const MyApplicationsView(),
  );
}

class MyApplicationsView extends StatefulWidget {
  const MyApplicationsView({
    this.padding = const EdgeInsetsDirectional.all(AppSpacing.xl),
    super.key,
  });

  final EdgeInsetsDirectional padding;

  @override
  State<MyApplicationsView> createState() => _MyApplicationsViewState();
}

class _MyApplicationsViewState extends State<MyApplicationsView> {
  @override
  void initState() {
    super.initState();
    final cubit = context.read<MyApplicationsCubit>();
    if (cubit.state.status == ApplicationsListStatus.initial) {
      cubit.load();
    }
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<MyApplicationsCubit, MyApplicationsState>(
        listenWhen: (previous, current) =>
            previous.actionErrorCode != current.actionErrorCode ||
            previous.actionSucceeded != current.actionSucceeded,
        listener: (context, state) {
          if (state.actionSucceeded) {
            AppSnackBar.success(
              context,
              context.l10n.applicationsWithdrawSuccess,
            );
          } else if (state.actionErrorCode != null) {
            AppSnackBar.error(
              context,
              applicationErrorMessage(context.l10n, state.actionErrorCode),
            );
          }
        },
        builder: (context, state) => _body(context, state),
      );

  Widget _body(BuildContext context, MyApplicationsState state) {
    if (state.status == ApplicationsListStatus.loading && state.items.isEmpty) {
      return Padding(
        padding: widget.padding,
        child: const AppLoadingSkeleton(rows: 5),
      );
    }
    if ((state.status == ApplicationsListStatus.failure ||
            state.status == ApplicationsListStatus.offline) &&
        state.items.isEmpty) {
      return Padding(
        padding: widget.padding,
        child: AppStateView(
          icon: state.status == ApplicationsListStatus.offline
              ? Icons.cloud_off_outlined
              : Icons.error_outline,
          title: applicationErrorMessage(context.l10n, state.errorCode),
          body: applicationErrorMessage(context.l10n, state.errorCode),
          actionLabel: context.l10n.retryButton,
          onAction: context.read<MyApplicationsCubit>().load,
        ),
      );
    }
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.metrics.extentAfter < 240) {
          context.read<MyApplicationsCubit>().loadMore();
        }
        return false;
      },
      child: RefreshIndicator(
        onRefresh: context.read<MyApplicationsCubit>().load,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: widget.padding,
              sliver: SliverToBoxAdapter(
                child: Column(
                  children: [
                    ApplicationQuotaCard(
                      entitlements: state.entitlements,
                      errorCode: state.entitlementsErrorCode,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    const MyApplicationsUrgentSection(),
                    const SizedBox(height: AppSpacing.lg),
                    ApplicationStatusFilter(
                      value: state.filter,
                      onChanged: context.read<MyApplicationsCubit>().setFilter,
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                ),
              ),
            ),
            if (state.items.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: widget.padding,
                  child: AppStateView(
                    icon: Icons.assignment_outlined,
                    title: context.l10n.applicationsEmptyTitle,
                    body: context.l10n.applicationsEmptyBody,
                  ),
                ),
              )
            else
              SliverPadding(
                padding: EdgeInsetsDirectional.only(
                  start: widget.padding.start,
                  end: widget.padding.end,
                  bottom: widget.padding.bottom,
                ),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final application = state.items[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: MyApplicationCard(
                        application: application,
                        acting: state.actingApplicationId == application.id,
                        onTap: application.isJobAvailable
                            ? () => context.push(
                                AppRoutes.seekerJobDetailsLocation(
                                  application.jobId,
                                ),
                              )
                            : null,
                        onWithdraw: () => context
                            .read<MyApplicationsCubit>()
                            .withdraw(application.id),
                      ),
                    );
                  }, childCount: state.items.length),
                ),
              ),
            if (state.status == ApplicationsListStatus.loadingMore)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(AppSpacing.md),
                  child: Center(child: CircularProgressIndicator()),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
