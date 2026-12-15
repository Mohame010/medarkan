import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/config/trial_mode_config.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/payments/online_payments_availability.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_loading_skeleton.dart';
import 'package:medarkan/core/widgets/app_snack_bar.dart';
import 'package:medarkan/core/widgets/app_state_view.dart';
import 'package:medarkan/core/widgets/screen_wrapper.dart';
import 'package:medarkan/features/applications/presentation/cubit/my_applications_cubit.dart';
import 'package:medarkan/features/applications/presentation/widgets/application_quota_card.dart';
import 'package:medarkan/features/plans/domain/entities/plan_entities.dart';
import 'package:medarkan/features/plans/presentation/cubit/plans_cubit.dart';
import 'package:medarkan/features/plans/presentation/widgets/active_plan_card.dart';
import 'package:medarkan/features/plans/presentation/widgets/plan_option_card.dart';
import 'package:medarkan/core/payments/fawaterak_payment_screen.dart';

class PlansScreen extends StatefulWidget {
  const PlansScreen({super.key});

  @override
  State<PlansScreen> createState() => _PlansScreenState();
}

class _PlansScreenState extends State<PlansScreen> {
  late final Future<bool> _shouldShowPlans;

  @override
  void initState() {
    super.initState();
    _shouldShowPlans = _checkAvailability();
  }

  Future<bool> _checkAvailability() async {
    final results = await Future.wait([
      OnlinePaymentsAvailability.isEnabled(),
      TrialModeConfig.isEnabled(),
    ]);
    return results[0] && !results[1];
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<bool>(
    future: _shouldShowPlans,
    builder: (context, snapshot) {
      if (snapshot.data != true) return const SizedBox.shrink();
      return ScreenWrapper(
        scrollable: false,
        padding: EdgeInsetsDirectional.zero,
        appBar: AppBar(title: Text(context.l10n.plansTitle)),
        child: const _PlansView(),
      );
    },
  );
}

class _PlansView extends StatelessWidget {
  const _PlansView();

  Future<void> _openPayment(BuildContext context, PlanOption plan) async {
    final cubit = context.read<PlansCubit>();
    final invoice = await cubit.startPayment(plan.code);
    if (!context.mounted) return;
    if (invoice == null) {
      AppSnackBar.error(context, context.l10n.planPaymentFailed);
      return;
    }
    final result = await Navigator.of(context).push<FawaterakPaymentResult>(
      MaterialPageRoute(
        builder: (_) => FawaterakPaymentScreen(
          paymentUrl: invoice.paymentUrl,
          orderId: invoice.orderId,
          invoiceId: invoice.invoiceId.toString(),
          checkPaymentStatus: () => cubit.isPaymentConfirmed(invoice.orderId),
        ),
      ),
    );
    if (!context.mounted || result == null) return;
    if (result.isSuccess) {
      AppSnackBar.success(context, context.l10n.planPaymentSuccess);
      await cubit.load();
    } else if (result.isPending) {
      AppSnackBar.custom(
        context,
        content: Text(context.l10n.planPaymentPending),
      );
      await cubit.load();
    } else if (!result.isCancelled) {
      AppSnackBar.error(context, context.l10n.planPaymentFailed);
    }
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<PlansCubit, PlansState>(
    builder: (context, state) {
      if (state.status == PlansStatus.loading && state.overview == null) {
        return const Padding(
          padding: EdgeInsetsDirectional.all(AppSpacing.xl),
          child: AppLoadingSkeleton(rows: 6),
        );
      }
      if (state.status == PlansStatus.failure && state.overview == null) {
        return Padding(
          padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
          child: AppStateView(
            icon: Icons.error_outline,
            title: context.l10n.plansLoadError,
            body: context.l10n.plansLoadError,
            actionLabel: context.l10n.retryButton,
            onAction: context.read<PlansCubit>().load,
          ),
        );
      }
      final overview =
          state.overview ?? const PlanOverview(available: [], active: []);
      return RefreshIndicator(
        onRefresh: context.read<PlansCubit>().load,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.xl,
                AppSpacing.xl,
                AppSpacing.xl,
                AppSpacing.md,
              ),
              sliver: SliverToBoxAdapter(
                child: Text(
                  context.l10n.plansSubtitle,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.xl,
                0,
                AppSpacing.xl,
                AppSpacing.md,
              ),
              sliver: SliverToBoxAdapter(
                child: BlocBuilder<MyApplicationsCubit, MyApplicationsState>(
                  buildWhen: (previous, current) =>
                      previous.entitlements != current.entitlements ||
                      previous.entitlementsLoading !=
                          current.entitlementsLoading ||
                      previous.entitlementsErrorCode !=
                          current.entitlementsErrorCode,
                  builder: (context, applicationsState) {
                    if (applicationsState.entitlementsLoading &&
                        applicationsState.entitlements == null) {
                      return const AppLoadingSkeleton(rows: 2);
                    }
                    return ApplicationQuotaCard(
                      entitlements: applicationsState.entitlements,
                      errorCode: applicationsState.entitlementsErrorCode,
                      openPlansOnTap: false,
                    );
                  },
                ),
              ),
            ),
            _PlanSection(
              title: context.l10n.plansCurrentTitle,
              emptyText: context.l10n.plansNoActive,
              count: overview.active.length,
              itemBuilder: (context, index) =>
                  ActivePlanCard(subscription: overview.active[index]),
            ),
            _PlanSection(
              title: context.l10n.plansAvailableTitle,
              emptyText: context.l10n.plansNoAvailable,
              count: overview.available.length,
              itemBuilder: (context, index) {
                final plan = overview.available[index];
                return PlanOptionCard(
                  plan: plan,
                  isLoading: state.purchasingPlanCode == plan.code,
                  onSelect: () => _openPayment(context, plan),
                );
              },
            ),
            const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xxl)),
          ],
        ),
      );
    },
  );
}

class _PlanSection extends StatelessWidget {
  const _PlanSection({
    required this.title,
    required this.emptyText,
    required this.count,
    required this.itemBuilder,
  });

  final String title;
  final String emptyText;
  final int count;
  final IndexedWidgetBuilder itemBuilder;

  @override
  Widget build(BuildContext context) => SliverMainAxisGroup(
    slivers: [
      SliverPadding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.xl,
          AppSpacing.md,
          AppSpacing.xl,
          AppSpacing.md,
        ),
        sliver: SliverToBoxAdapter(
          child: Text(title, style: Theme.of(context).textTheme.titleMedium),
        ),
      ),
      if (count == 0)
        SliverPadding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.xl,
          ),
          sliver: SliverToBoxAdapter(child: Text(emptyText)),
        )
      else
        SliverPadding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.xl,
          ),
          sliver: SliverList.separated(
            itemCount: count,
            itemBuilder: itemBuilder,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
          ),
        ),
    ],
  );
}
