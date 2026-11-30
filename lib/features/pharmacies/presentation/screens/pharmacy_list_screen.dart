import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/router/app_routes.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_button.dart';
import 'package:medarkan/core/widgets/app_loading_skeleton.dart';
import 'package:medarkan/core/widgets/app_state_view.dart';
import 'package:medarkan/core/widgets/screen_wrapper.dart';
import 'package:medarkan/features/pharmacies/presentation/cubit/pharmacy_list_cubit.dart';
import 'package:medarkan/features/pharmacies/presentation/cubit/pharmacy_list_state.dart';
import 'package:medarkan/features/pharmacies/presentation/widgets/pharmacy_status_chip.dart';

class PharmacyListScreen extends StatefulWidget {
  const PharmacyListScreen({super.key});

  @override
  State<PharmacyListScreen> createState() => _PharmacyListScreenState();
}

class _PharmacyListScreenState extends State<PharmacyListScreen> {
  @override
  void initState() {
    super.initState();
    context.read<PharmacyListCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<PharmacyListCubit, PharmacyListState>(
      builder: (context, state) => ScreenWrapper(
        appBar: AppBar(title: Text(l10n.pharmaciesTitle)),
        scrollable: false,
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (state.limitReached) ...[
              Text(
                l10n.pharmacyLimitReached,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
            AppButton(
              text: l10n.pharmacyAddAction,
              onPressed: state.limitReached
                  ? null
                  : () async {
                      await context.push(AppRoutes.pharmacyAdd);
                      if (context.mounted) {
                        context.read<PharmacyListCubit>().load(refresh: true);
                      }
                    },
            ),
          ],
        ),
        child: _PharmacyListBody(state: state),
      ),
    );
  }
}

class _PharmacyListBody extends StatelessWidget {
  const _PharmacyListBody({required this.state});
  final PharmacyListState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<PharmacyListCubit>();
    if (state.status == PharmacyListStatus.loading ||
        state.status == PharmacyListStatus.initial) {
      return ListView.separated(
        itemCount: 3,
        separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
        itemBuilder: (_, __) => const AppLoadingSkeleton(rows: 1),
      );
    }
    if (state.status == PharmacyListStatus.offline) {
      return AppStateView(
        icon: Icons.cloud_off_outlined,
        title: l10n.pharmacyOfflineTitle,
        body: l10n.pharmacyOfflineBody,
        actionLabel: l10n.retryButton,
        onAction: cubit.load,
      );
    }
    if (state.status == PharmacyListStatus.failure) {
      return AppStateView(
        icon: Icons.error_outline,
        title: l10n.pharmacyLoadErrorTitle,
        body: l10n.pharmacyLoadErrorBody,
        actionLabel: l10n.retryButton,
        onAction: cubit.load,
      );
    }
    if (state.pharmacies.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => cubit.load(refresh: true),
        child: ListView(
          children: [
            SizedBox(
              height: MediaQuery.sizeOf(context).height * 0.55,
              child: AppStateView(
                icon: Icons.local_pharmacy_outlined,
                title: l10n.pharmacyEmptyTitle,
                body: l10n.pharmacyEmptyBody,
              ),
            ),
          ],
        ),
      );
    }
    final language = Localizations.localeOf(context).languageCode;
    return RefreshIndicator(
      onRefresh: () => cubit.load(refresh: true),
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: state.pharmacies.length,
        separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
        itemBuilder: (context, index) {
          final pharmacy = state.pharmacies[index];
          final governorate = state.governorates
              .where((item) => item.id == pharmacy.governorateId)
              .firstOrNull;
          return Card(
            child: InkWell(
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              onTap: () =>
                  context.push(AppRoutes.pharmacyDetailsLocation(pharmacy.id)),
              child: Padding(
                padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pharmacy.name,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(governorate?.localizedName(language) ?? ''),
                    const SizedBox(height: AppSpacing.md),
                    PharmacyStatusChip(status: pharmacy.status),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
