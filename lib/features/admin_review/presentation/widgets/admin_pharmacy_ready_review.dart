import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_breakpoints.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_decision.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_review_kind_descriptor.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_pharmacy_review_cubit.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_pharmacy_review_state.dart';
import 'package:medarkan/features/admin_review/presentation/widgets/admin_decision_bar.dart';
import 'package:medarkan/features/admin_review/presentation/widgets/admin_evidence_section.dart';
import 'package:medarkan/features/admin_review/presentation/widgets/admin_lease_banner.dart';
import 'package:medarkan/features/admin_review/presentation/widgets/admin_pharmacy_details_card.dart';
import 'package:medarkan/features/admin_review/presentation/widgets/admin_review_checklist.dart';

class AdminPharmacyReadyReview extends StatelessWidget {
  const AdminPharmacyReadyReview({
    required this.state,
    required this.onLeave,
    required this.onDecision,
    super.key,
  });

  final AdminPharmacyReviewState state;
  final VoidCallback onLeave;
  final void Function(AdminDecision decision) onDecision;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AdminPharmacyReviewCubit>();
    final claim = state.claim!;
    final evidence = _EvidenceColumn(state: state, cubit: cubit);
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.adminPharmacyReviewTitle),
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: onLeave,
          icon: const BackButtonIcon(),
        ),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth >= AppBreakpoints.wide) {
              return Align(
                alignment: AlignmentDirectional.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppBreakpoints.reviewMaxWidth,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 4,
                          child: SingleChildScrollView(
                            child: Column(
                              children: [
                                AdminLeaseBanner(remaining: state.remaining),
                                const SizedBox(height: AppSpacing.xxl),
                                AdminPharmacyDetailsCard(
                                  claim: claim,
                                  governorate: state.governorate,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xxl),
                        Expanded(flex: 6, child: evidence),
                      ],
                    ),
                  ),
                ),
              );
            }
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
              child: ListView(
                children: [
                  const SizedBox(height: AppSpacing.md),
                  AdminLeaseBanner(remaining: state.remaining),
                  const SizedBox(height: AppSpacing.xxl),
                  AdminPharmacyDetailsCard(
                    claim: claim,
                    governorate: state.governorate,
                    collapsible: true,
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  _EvidenceContents(state: state, cubit: cubit),
                ],
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        child: AdminDecisionBar(
          descriptor: AdminReviewKindDescriptor.pharmacy,
          canApprove: state.allChecked,
          isSubmitting: state.isSubmitting,
          onApprove: () => onDecision(AdminDecision.approve),
          onResubmit: () => onDecision(AdminDecision.needsResubmission),
          onReject: () => onDecision(AdminDecision.reject),
        ),
      ),
    );
  }
}

class _EvidenceColumn extends StatelessWidget {
  const _EvidenceColumn({required this.state, required this.cubit});
  final AdminPharmacyReviewState state;
  final AdminPharmacyReviewCubit cubit;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: _EvidenceContents(state: state, cubit: cubit),
  );
}

class _EvidenceContents extends StatelessWidget {
  const _EvidenceContents({required this.state, required this.cubit});
  final AdminPharmacyReviewState state;
  final AdminPharmacyReviewCubit cubit;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        context.l10n.adminEvidenceTitle,
        style: Theme.of(context).textTheme.titleLarge,
      ),
      const SizedBox(height: AppSpacing.md),
      for (final slot in state.evidenceStatus.keys) ...[
        AdminEvidenceSection(
          descriptor: AdminReviewKindDescriptor.pharmacy,
          slot: slot,
          status: state.evidenceStatus[slot]!,
          holder: cubit.evidence,
          challengeCode:
              slot == AdminReviewKindDescriptor.pharmacy.challengeSlot
              ? state.claim!.challengeCode
              : null,
          onRetry: () => cubit.loadEvidence(slot),
        ),
        const SizedBox(height: AppSpacing.xxl),
      ],
      AdminReviewChecklist(
        descriptor: AdminReviewKindDescriptor.pharmacy,
        values: state.checks,
        onChanged: cubit.setCheck,
      ),
      const SizedBox(height: AppSpacing.huge),
    ],
  );
}
