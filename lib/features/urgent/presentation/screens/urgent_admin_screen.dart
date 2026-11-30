import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_snack_bar.dart';
import 'package:medarkan/core/widgets/screen_wrapper.dart';
import 'package:medarkan/features/urgent/domain/entities/urgent_entities.dart';
import 'package:medarkan/features/urgent/presentation/cubit/urgent_admin_cubit.dart';
import 'package:medarkan/features/urgent/presentation/urgent_l10n.dart';

class UrgentAdminScreen extends StatefulWidget {
  const UrgentAdminScreen({super.key});
  @override
  State<UrgentAdminScreen> createState() => _UrgentAdminScreenState();
}

class _UrgentAdminScreenState extends State<UrgentAdminScreen> {
  @override
  void initState() {
    super.initState();
    context.read<UrgentAdminCubit>().load();
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<UrgentAdminCubit, UrgentAdminState>(
        listenWhen: (a, b) => a.errorCode != b.errorCode,
        listener: (context, state) {
          if (state.errorCode != null) {
            AppSnackBar.error(
              context,
              urgentErrorMessage(context.l10n, state.errorCode),
            );
          }
        },
        builder: (context, state) => DefaultTabController(
          length: 2,
          child: ScreenWrapper(
            scrollable: false,
            appBar: AppBar(
              title: Text(context.l10n.urgentAdminTitle),
              bottom: TabBar(
                tabs: [
                  Tab(text: context.l10n.urgentAwaitingPayments),
                  Tab(text: context.l10n.urgentRefundsDue),
                ],
              ),
            ),
            child: state.loading
                ? const Center(child: CircularProgressIndicator())
                : TabBarView(
                    children: [
                      _Queue(
                        items: state.awaiting,
                        refund: false,
                        actingId: state.actingId,
                      ),
                      _Queue(
                        items: state.refunds,
                        refund: true,
                        actingId: state.actingId,
                      ),
                    ],
                  ),
          ),
        ),
      );
}

class _Queue extends StatelessWidget {
  const _Queue({
    required this.items,
    required this.refund,
    required this.actingId,
  });
  final List<UrgentPaymentItem> items;
  final bool refund;
  final String? actingId;
  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Center(child: Text(context.l10n.urgentAdminEmpty));
    }
    return RefreshIndicator(
      onRefresh: context.read<UrgentAdminCubit>().load,
      child: ListView.separated(
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
        itemBuilder: (context, index) {
          final item = items[index];
          final amount = NumberFormat.decimalPattern(
            context.l10n.localeName,
          ).format(item.pricePiasters / 100);
          return Card(
            child: Padding(
              padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    item.pharmacyName,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(item.ownerName),
                  Text(context.l10n.urgentFee(amount)),
                  Text(
                    DateFormat.yMMMd(
                      context.l10n.localeName,
                    ).add_jm().format(item.createdAt.toLocal()),
                  ),
                  SelectableText(
                    item.reference,
                    textDirection: ui.TextDirection.ltr,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  FilledButton(
                    onPressed: actingId == null
                        ? () => _confirmAction(context, item, amount)
                        : null,
                    child: Text(
                      refund
                          ? context.l10n.urgentMarkRefunded
                          : context.l10n.urgentConfirmPayment,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _confirmAction(
    BuildContext context,
    UrgentPaymentItem item,
    String amount,
  ) async {
    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          refund
              ? context.l10n.urgentMarkRefunded
              : context.l10n.urgentConfirmPayment,
        ),
        content: Text(
          refund
              ? context.l10n.urgentRefundConfirm(amount, item.reference)
              : context.l10n.urgentPaymentConfirm(amount, item.reference),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(context.l10n.cancelButton),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              refund
                  ? context.l10n.urgentMarkRefunded
                  : context.l10n.urgentConfirmPayment,
            ),
          ),
        ],
      ),
    );
    if (accepted != true || !context.mounted) return;
    if (refund) {
      await context.read<UrgentAdminCubit>().refund(item.requestId);
    } else {
      await context.read<UrgentAdminCubit>().confirm(item.requestId);
    }
  }
}
