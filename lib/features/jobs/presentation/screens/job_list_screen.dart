import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/router/app_routes.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_button.dart';
import 'package:medarkan/core/widgets/app_loading_skeleton.dart';
import 'package:medarkan/core/widgets/app_snack_bar.dart';
import 'package:medarkan/core/widgets/app_state_view.dart';
import 'package:medarkan/core/widgets/screen_wrapper.dart';
import 'package:medarkan/features/jobs/domain/entities/job_page.dart';
import 'package:medarkan/features/jobs/presentation/cubit/job_list_cubit.dart';
import 'package:medarkan/features/jobs/presentation/cubit/job_list_state.dart';
import 'package:medarkan/features/jobs/presentation/utils/job_l10n.dart';
import 'package:medarkan/features/jobs/presentation/widgets/jobs_empty_state.dart';
import 'package:medarkan/features/jobs/presentation/widgets/owner_job_card.dart';
import 'package:medarkan/features/jobs/presentation/widgets/owner_job_filters.dart';

class JobListScreen extends StatefulWidget {
  const JobListScreen({this.initialPharmacyId, super.key});
  final String? initialPharmacyId;

  @override
  State<JobListScreen> createState() => _JobListScreenState();
}

class _JobListScreenState extends State<JobListScreen> {
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_onScroll);
    final cubit = context.read<JobListCubit>();
    if (widget.initialPharmacyId == null) {
      cubit.load();
    } else {
      cubit.setPharmacy(widget.initialPharmacyId);
    }
  }

  void _onScroll() {
    if (_scrollController.position.extentAfter < 240) {
      context.read<JobListCubit>().loadMore();
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ScreenWrapper(
    scrollable: false,
    appBar: AppBar(title: Text(context.l10n.jobsTitle)),
    bottomNavigationBar: AppButton(
      text: context.l10n.jobsPostAction,
      onPressed: () async {
        await context.push(AppRoutes.jobCreateLocation());
        if (context.mounted) context.read<JobListCubit>().load(refresh: true);
      },
    ),
    child: BlocConsumer<JobListCubit, JobListState>(
      listener: (context, state) {
        if ((state.status == JobListStatus.failure ||
                state.status == JobListStatus.offline) &&
            state.items.isNotEmpty) {
          AppSnackBar.error(
            context,
            jobErrorMessage(context.l10n, state.errorCode),
          );
        }
      },
      builder: (context, state) {
        if (state.status == JobListStatus.initial ||
            (state.status == JobListStatus.loading && state.items.isEmpty)) {
          return const AppLoadingSkeleton(rows: 5);
        }
        if ((state.status == JobListStatus.failure ||
                state.status == JobListStatus.offline) &&
            state.items.isEmpty) {
          return AppStateView(
            icon: state.status == JobListStatus.offline
                ? Icons.cloud_off_outlined
                : Icons.error_outline,
            title: jobErrorMessage(context.l10n, state.errorCode),
            body: jobErrorMessage(context.l10n, state.errorCode),
            actionLabel: context.l10n.retryButton,
            onAction: context.read<JobListCubit>().load,
          );
        }
        return Column(
          children: [
            OwnerJobFilters(state: state),
            const SizedBox(height: AppSpacing.md),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () =>
                    context.read<JobListCubit>().load(refresh: true),
                child: state.items.isEmpty
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          JobsEmptyState(pharmacies: state.pharmacies),
                        ],
                      )
                    : ListView.separated(
                        controller: _scrollController,
                        physics: const AlwaysScrollableScrollPhysics(),
                        itemCount: state.items.length +
                            (state.status == JobListStatus.loadingMore
                                ? 1
                                : 0),
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: AppSpacing.md),
                        itemBuilder: (context, index) {
                          if (index == state.items.length) {
                            return const Padding(
                              padding: EdgeInsets.all(AppSpacing.md),
                              child: Center(
                                child: CircularProgressIndicator(),
                              ),
                            );
                          }
                          final job = state.items[index];
                          return OwnerJobCard(
                            job: job,
                            onTap: () async {
                              await context.push(
                                AppRoutes.jobDetailsLocation(job.id),
                              );
                              if (context.mounted) {
                                context.read<JobListCubit>().load(refresh: true);
                              }
                            },
                          );
                        },
                      ),
              ),
            ),
          ],
        );
      },
    ),
  );
}
