import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_colors.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_button.dart';
import 'package:medarkan/features/urgent/domain/entities/urgent_entities.dart';
import 'package:medarkan/features/urgent/presentation/cubit/urgent_owner_cubit.dart';
import 'package:medarkan/features/urgent/presentation/urgent_l10n.dart';

class UrgentOwnerRequestSection extends StatefulWidget {
  const UrgentOwnerRequestSection({
    required this.title,
    required this.requests,
    required this.responses,
    required this.responsesRequestId,
    required this.choosingResponseId,
    required this.openingPaymentRequestId,
    required this.onlinePaymentsEnabled,
    required this.onOpenPayment,
    required this.onCancel,
    required this.onChooseApplicant,
    required this.onShowContact,
    this.onDeleteHistory,
    super.key,
  });

  final String title;
  final List<UrgentRequest> requests;
  final List<UrgentOwnerResponse> responses;
  final String? responsesRequestId;
  final String? choosingResponseId;
  final String? openingPaymentRequestId;
  final bool onlinePaymentsEnabled;
  final ValueChanged<String> onOpenPayment;
  final ValueChanged<String> onCancel;
  final void Function(String responseId, String applicantName)
  onChooseApplicant;
  final ValueChanged<String> onShowContact;
  final ValueChanged<String>? onDeleteHistory;

  @override
  State<UrgentOwnerRequestSection> createState() =>
      _UrgentOwnerRequestSectionState();
}

class _UrgentOwnerRequestSectionState extends State<UrgentOwnerRequestSection> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const SizedBox(height: AppSpacing.xxl),
      Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.xs,
        children: [
          Text(widget.title, style: Theme.of(context).textTheme.titleLarge),
          TextButton.icon(
            onPressed: () => setState(() => _expanded = !_expanded),
            icon: Icon(_expanded ? Icons.expand_less : Icons.expand_more),
            label: Text(
              _expanded
                  ? context.l10n.urgentCollapse
                  : context.l10n.urgentExpandCount(widget.requests.length),
            ),
          ),
        ],
      ),
      const SizedBox(height: AppSpacing.md),
      for (final request
          in (_expanded ? widget.requests : widget.requests.take(1)))
        _UrgentOwnerRequestTile(
          request: request,
          responses: widget.responsesRequestId == request.id
              ? widget.responses
              : const [],
          choosingResponseId: widget.choosingResponseId,
          openingPaymentRequestId: widget.openingPaymentRequestId,
          onlinePaymentsEnabled: widget.onlinePaymentsEnabled,
          onOpenPayment: widget.onOpenPayment,
          onCancel: widget.onCancel,
          onChooseApplicant: widget.onChooseApplicant,
          onShowContact: widget.onShowContact,
          onDeleteHistory: widget.onDeleteHistory,
        ),
    ],
  );
}

class _UrgentOwnerRequestTile extends StatelessWidget {
  const _UrgentOwnerRequestTile({
    required this.request,
    required this.responses,
    required this.choosingResponseId,
    required this.openingPaymentRequestId,
    required this.onlinePaymentsEnabled,
    required this.onOpenPayment,
    required this.onCancel,
    required this.onChooseApplicant,
    required this.onShowContact,
    required this.onDeleteHistory,
  });

  final UrgentRequest request;
  final List<UrgentOwnerResponse> responses;
  final String? choosingResponseId;
  final String? openingPaymentRequestId;
  final bool onlinePaymentsEnabled;
  final ValueChanged<String> onOpenPayment;
  final ValueChanged<String> onCancel;
  final void Function(String responseId, String applicantName)
  onChooseApplicant;
  final ValueChanged<String> onShowContact;
  final ValueChanged<String>? onDeleteHistory;

  bool get _showFee =>
      request.isSuccessful || responses.any((r) => r.status == 'chosen');

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final feeEgp = (request.feePiasters / 100).toStringAsFixed(0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.bolt_outlined),
          title: Text(request.area),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(urgentStatusMessage(l10n, request.status)),
              if (_showFee) ...[
                const SizedBox(height: 2),
                Text(
                  '${l10n.urgentRequestFee(feeEgp)}  ·  ${l10n.urgentRequestDurationLabel(l10n.urgentDuration(request.durationHours))}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
          onTap: request.status == 'live' || request.isSuccessful
              ? () => context.read<UrgentOwnerCubit>().loadResponses(request.id)
              : null,
          trailing: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (request.status == 'live') const Icon(Icons.people_outline),
              if (request.status == 'live' ||
                  request.status == 'awaiting_payment')
                IconButton(
                  tooltip: l10n.urgentCancelRequest,
                  onPressed: () => onCancel(request.id),
                  icon: const Icon(Icons.cancel_outlined),
                ),
              if (request.isHistoryRecord && onDeleteHistory != null)
                IconButton(
                  tooltip: l10n.urgentDeleteHistory,
                  onPressed: () => onDeleteHistory!(request.id),
                  icon: Icon(
                    Icons.delete_outline,
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
            ],
          ),
        ),
        if (onlinePaymentsEnabled && request.requiresOnlinePayment) ...[
          AppButton(
            text: l10n.fawaterakCompletePayment,
            isLoading: openingPaymentRequestId == request.id,
            onPressed: openingPaymentRequestId == null
                ? () => onOpenPayment(request.id)
                : null,
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        for (final response in responses)
          Card(
            elevation: 0,
            child: ListTile(
              title: Text(response.fullName),
              subtitle: Text(
                l10n.urgentApplicantDetails(
                  response.graduationYear,
                  response.etaMinutes,
                ),
              ),
              onTap: response.status == 'submitted'
                  ? () => onChooseApplicant(response.id, response.fullName)
                  : response.status == 'chosen'
                  ? () => onShowContact(response.id)
                  : null,
              trailing: _UrgentResponseAction(
                response: response,
                choosingResponseId: choosingResponseId,
                onChooseApplicant: onChooseApplicant,
                onShowContact: onShowContact,
              ),
            ),
          ),
        if (request.canMarkOutcome(DateTime.now()))
          Wrap(
            spacing: AppSpacing.sm,
            children: [
              FilledButton.tonal(
                onPressed: () => context.read<UrgentOwnerCubit>().markOutcome(
                  request.id,
                  'completed',
                ),
                child: Text(l10n.urgentMarkCompleted),
              ),
              OutlinedButton(
                onPressed: () => context.read<UrgentOwnerCubit>().markOutcome(
                  request.id,
                  'no_show',
                ),
                child: Text(l10n.urgentMarkNoShow),
              ),
            ],
          ),
        const Divider(),
      ],
    );
  }
}

class _UrgentResponseAction extends StatelessWidget {
  const _UrgentResponseAction({
    required this.response,
    required this.choosingResponseId,
    required this.onChooseApplicant,
    required this.onShowContact,
  });

  final UrgentOwnerResponse response;
  final String? choosingResponseId;
  final void Function(String responseId, String applicantName)
  onChooseApplicant;
  final ValueChanged<String> onShowContact;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (response.status == 'submitted') {
      if (choosingResponseId == response.id) {
        return const SizedBox.square(
          dimension: AppSpacing.xxl,
          child: CircularProgressIndicator(),
        );
      }
      return IconButton.filled(
        tooltip: l10n.urgentChooseApplicant,
        onPressed: choosingResponseId == null
            ? () => onChooseApplicant(response.id, response.fullName)
            : null,
        icon: const Icon(
          Icons.person_add_alt_1,
          color: AppColors.backgroundLight,
        ),
      );
    }
    if (response.status == 'chosen') {
      return IconButton(
        tooltip: l10n.urgentContact,
        onPressed: () => onShowContact(response.id),
        icon: const Icon(Icons.call_outlined),
      );
    }
    return Text(urgentResponseStatusMessage(l10n, response.status));
  }
}
