import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
import 'package:medarkan/features/legal_consultations/presentation/cubit/legal_consultant_cubits.dart';
import 'package:medarkan/features/legal_consultations/presentation/utils/legal_consultation_l10n.dart';
import 'package:medarkan/features/legal_consultations/presentation/utils/legal_consultation_memory_holder.dart';

class LegalRequestDetailsScreen extends StatelessWidget {
  const LegalRequestDetailsScreen({required this.holder, super.key});
  final LegalConsultationMemoryHolder holder;

  @override
  Widget build(
    BuildContext context,
  ) => BlocConsumer<LegalRequestDetailsCubit, LegalRequestDetailsState>(
    listener: (context, state) {
      if (state.errorCode != null) {
        AppSnackBar.error(
          context,
          legalConsultationError(context.l10n, state.errorCode),
        );
      }
      if (state.completedAction != null) {
        AppSnackBar.success(
          context,
          state.completedAction == 'declined'
              ? context.l10n.legalDeclinedSuccess
              : context.l10n.legalProposalSent,
        );
        context.pop();
      }
    },
    builder: (context, state) {
      if (state.status == LegalLoadStatus.loading) {
        return const Scaffold(
          body: SafeArea(
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.xl),
              child: AppLoadingSkeleton(rows: 6),
            ),
          ),
        );
      }
      if (state.status == LegalLoadStatus.failure || state.request == null) {
        return Scaffold(
          body: SafeArea(
            child: AppStateView(
              icon: Icons.error_outline,
              title: context.l10n.notificationsErrorTitle,
              body: legalConsultationError(context.l10n, state.errorCode),
              actionLabel: context.l10n.retryButton,
              onAction: context.read<LegalRequestDetailsCubit>().load,
            ),
          ),
        );
      }
      final request = state.request!;
      final description = holder.description(request.id);
      return ScreenWrapper(
        appBar: AppBar(title: Text(context.l10n.legalRequestDetailsTitle)),
        bottomNavigationBar: !state.isVerified
            ? AppButton(
                text: context.l10n.legalVerifyToView,
                onPressed: () => context.push(AppRoutes.consultantVerification),
              )
            : Row(
                children: [
                  if (request.isDirect)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: state.submitting
                            ? null
                            : context.read<LegalRequestDetailsCubit>().decline,
                        child: Text(context.l10n.legalDecline),
                      ),
                    ),
                  if (request.isDirect) const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: AppButton(
                      text: request.isDirect
                          ? context.l10n.legalAccept
                          : context.l10n.legalSendProposal,
                      onPressed: state.canPropose && !state.submitting
                          ? () => _proposalSheet(context, state)
                          : null,
                    ),
                  ),
                ],
              ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (request.isUrgent)
              Chip(
                avatar: const Icon(Icons.priority_high, color: Colors.red),
                label: Text(context.l10n.legalUrgent),
              ),
            Text(
              request.title,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(legalSpecialtyName(context.l10n, request.category)),
            if (request.pharmacyName?.trim().isNotEmpty == true) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                context.l10n.legalPharmacyLabel(request.pharmacyName!.trim()),
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ],
            const Divider(height: AppSpacing.xxl),
            if (description == null)
              Text(context.l10n.legalVerifyDetailsBody)
            else
              SelectableText(description),
            if (request.isDirect) ...[
              const SizedBox(height: AppSpacing.lg),
              Text(context.l10n.legalDirectNoQuota),
            ],
          ],
        ),
      );
    },
  );

  Future<void> _proposalSheet(
    BuildContext context,
    LegalRequestDetailsState state,
  ) async {
    final cubit = context.read<LegalRequestDetailsCubit>();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => BlocProvider.value(
        value: cubit,
        child: _ProposalSheet(
          state: state,
          onSubmit: (message, consent) {
            Navigator.pop(sheetContext);
            cubit.submit(message: message, consent: consent);
          },
        ),
      ),
    );
  }
}

class _ProposalSheet extends StatefulWidget {
  const _ProposalSheet({required this.state, required this.onSubmit});

  final LegalRequestDetailsState state;
  final void Function(String message, bool consent) onSubmit;

  @override
  State<_ProposalSheet> createState() => _ProposalSheetState();
}

class _ProposalSheetState extends State<_ProposalSheet> {
  final TextEditingController _controller = TextEditingController();
  bool _consent = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<LegalRequestDetailsCubit>();
    final state = widget.state;
    final validation = cubit.validateMessage(_controller.text);
    final quota = state.request!.isDirect
        ? context.l10n.legalDirectNoQuota
        : state.freeRemaining > 0
        ? context.l10n.legalQuotaUsesFree
        : state.subscriptionRemaining > 0
        ? context.l10n.legalQuotaUsesSubscription
        : context.l10n.legalServiceQuotaExhausted;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.xl,
        AppSpacing.xl,
        MediaQuery.viewInsetsOf(context).bottom + AppSpacing.xl,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.l10n.legalProposalTitle,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _controller,
              minLines: 4,
              maxLines: 6,
              inputFormatters: [LengthLimitingTextInputFormatter(1000)],
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: context.l10n.legalProposalMessage,
                helperText: context.l10n.legalProposalCharacterCount(
                  _controller.text.characters.length,
                ),
                errorText: switch (validation) {
                  'contact_info_not_allowed' =>
                    context.l10n.legalErrorContactInfo,
                  'invalid_proposal' =>
                    context.l10n.legalServiceInvalidProposal,
                  _ => null,
                },
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(quota),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _consent,
              onChanged: (value) => setState(() => _consent = value ?? false),
              title: Text(context.l10n.legalProposalConsent),
              controlAffinity: ListTileControlAffinity.leading,
            ),
            AppButton(
              text: context.l10n.legalSendProposal,
              onPressed: validation == null && _consent
                  ? () {
                      final message = _controller.text;
                      final consent = _consent;
                      widget.onSubmit(message, consent);
                    }
                  : null,
            ),
            if (!state.request!.isDirect &&
                state.freeRemaining == 0 &&
                state.subscriptionRemaining == 0)
              TextButton(
                onPressed: () => context.push(AppRoutes.consultantProfile),
                child: Text(context.l10n.legalViewPlans),
              ),
          ],
        ),
      ),
    );
  }
}
