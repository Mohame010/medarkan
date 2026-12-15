import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_loading_skeleton.dart';
import 'package:medarkan/core/widgets/app_snack_bar.dart';
import 'package:medarkan/core/widgets/app_state_view.dart';
import 'package:medarkan/core/widgets/screen_wrapper.dart';
import 'package:medarkan/features/applications/presentation/cubit/my_applications_cubit.dart';
import 'package:medarkan/features/applications/presentation/cubit/owner_applications_cubit.dart';
import 'package:medarkan/features/applications/presentation/utils/application_l10n.dart';
import 'package:medarkan/features/applications/presentation/widgets/application_status_filter.dart';
import 'package:medarkan/features/applications/presentation/widgets/owner_application_card.dart';

class OwnerApplicationsScreen extends StatefulWidget {
  const OwnerApplicationsScreen({super.key});

  @override
  State<OwnerApplicationsScreen> createState() =>
      _OwnerApplicationsScreenState();
}

class _OwnerApplicationsScreenState extends State<OwnerApplicationsScreen> {
  @override
  void initState() {
    super.initState();
    context.read<OwnerApplicationsCubit>().load();
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<OwnerApplicationsCubit, OwnerApplicationsState>(
        listenWhen: (previous, current) =>
            previous.actionErrorCode != current.actionErrorCode ||
            previous.actionSucceeded != current.actionSucceeded,
        listener: (context, state) {
          if (state.actionSucceeded) {
            AppSnackBar.success(
              context,
              context.l10n.applicationsStatusChangedSuccess,
            );
          } else if (state.actionErrorCode != null) {
            AppSnackBar.error(
              context,
              applicationErrorMessage(context.l10n, state.actionErrorCode),
            );
          }
        },
        builder: (context, state) => ScreenWrapper(
          scrollable: false,
          appBar: AppBar(title: Text(context.l10n.applicationsOwnerTitle)),
          child: _body(context, state),
        ),
      );

  Widget _body(BuildContext context, OwnerApplicationsState state) {
    final l10n = context.l10n;
    final cubit = context.read<OwnerApplicationsCubit>();

    if (state.status == ApplicationsListStatus.loading && state.items.isEmpty) {
      return const AppLoadingSkeleton(rows: 5);
    }
    if ((state.status == ApplicationsListStatus.failure ||
            state.status == ApplicationsListStatus.offline) &&
        state.items.isEmpty) {
      return AppStateView(
        icon: state.status == ApplicationsListStatus.offline
            ? Icons.cloud_off_outlined
            : Icons.error_outline,
        title: applicationErrorMessage(l10n, state.errorCode),
        body: applicationErrorMessage(l10n, state.errorCode),
        actionLabel: l10n.retryButton,
        onAction: cubit.load,
      );
    }

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.metrics.extentAfter < 240) cubit.loadMore();
        return false;
      },
      child: RefreshIndicator(
        onRefresh: cubit.load,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsetsDirectional.only(
                  top: AppSpacing.sm,
                  bottom: AppSpacing.md,
                ),
                child: ApplicationStatusFilter(
                  value: state.filter,
                  onChanged: cubit.setFilter,
                ),
              ),
            ),
            if (state.items.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: AppStateView(
                  icon: Icons.people_outline,
                  title: l10n.applicationsOwnerEmptyTitle,
                  body: l10n.applicationsOwnerEmptyBody,
                ),
              )
            else
              SliverList.separated(
                itemCount: state.items.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.md),
                itemBuilder: (context, index) {
                  final application = state.items[index];
                  return OwnerApplicationCard(
                    application: application,
                    acting: state.actingApplicationId == application.id,
                  );
                },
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
