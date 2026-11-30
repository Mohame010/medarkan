import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/router/app_routes.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_loading_skeleton.dart';
import 'package:medarkan/core/widgets/app_section_card.dart';
import 'package:medarkan/core/widgets/app_section_header.dart';
import 'package:medarkan/core/widgets/app_state_view.dart';
import 'package:medarkan/features/legal_consultations/presentation/cubit/legal_consultant_cubits.dart';
import 'package:medarkan/features/legal_consultations/presentation/widgets/consultant_home_cards.dart';

class ConsultantHomeSection extends StatelessWidget {
  const ConsultantHomeSection({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<ConsultantDashboardCubit, ConsultantDashboardState>(
        builder: (context, state) {
          if (state.status == LegalLoadStatus.loading ||
              state.status == LegalLoadStatus.initial) {
            return const AppLoadingSkeleton(rows: 4);
          }
          if (state.status == LegalLoadStatus.failure) {
            return AppSectionCard(
              padding: EdgeInsetsDirectional.zero,
              child: ListTile(
                leading: const Icon(Icons.error_outline),
                title: Text(context.l10n.unexpectedError),
                trailing: IconButton(
                  tooltip: context.l10n.retryButton,
                  onPressed: context.read<ConsultantDashboardCubit>().load,
                  icon: const Icon(Icons.refresh),
                ),
              ),
            );
          }

          final entitlement = state.entitlements!;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ConsultantProposalBalanceCard(entitlement: entitlement),
              const SizedBox(height: AppSpacing.xxl),
              if (state.latestUrgentRequest != null) ...[
                AppSectionHeader(
                  title: context.l10n.legalLatestUrgentTitle,
                  actionLabel: context.l10n.homeSectionViewAll,
                  onAction: () =>
                      context.push('${AppRoutes.legalRequests}?urgency=urgent'),
                ),
                const SizedBox(height: AppSpacing.sm),
                ConsultantConsultationCard(request: state.latestUrgentRequest!),
                const SizedBox(height: AppSpacing.xxl),
              ],
              AppSectionHeader(
                title: context.l10n.legalLatestRequestsTitle,
                actionLabel: context.l10n.homeSectionViewAll,
                onAction: () => context.push(AppRoutes.legalRequests),
              ),
              const SizedBox(height: AppSpacing.sm),
              if (state.recentRequests.isEmpty)
                AppStateView(
                  icon: Icons.balance_outlined,
                  title: context.l10n.legalRequestsEmpty,
                  body: context.l10n.legalRequestsEmptyBody,
                )
              else
                for (final request in state.recentRequests) ...[
                  ConsultantConsultationCard(request: request),
                  const SizedBox(height: AppSpacing.sm),
                ],
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  Expanded(
                    child: ConsultantShortcutCard(
                      icon: Icons.balance_outlined,
                      title: context.l10n.legalRequestsCount(state.newRequests),
                      onTap: () => context.push(AppRoutes.legalRequests),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: ConsultantShortcutCard(
                      icon: Icons.mark_email_unread_outlined,
                      title: context.l10n.legalDirectCount(
                        state.directInquiries,
                      ),
                      onTap: () => context.push(AppRoutes.legalDirectInquiries),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              ConsultantShortcutCard(
                icon: Icons.description_outlined,
                title: context.l10n.legalMyProposalsTitle,
                onTap: () => context.push(AppRoutes.legalProposals),
              ),
              const SizedBox(height: AppSpacing.sm),
              ConsultantShortcutCard(
                icon: Icons.person_outline,
                title: context.l10n.legalMyProfileTitle,
                onTap: () => context.push(AppRoutes.consultantProfile),
              ),
            ],
          );
        },
      );
}
