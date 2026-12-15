import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/router/app_routes.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/screen_wrapper.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_pharmacy_queue_cubit.dart';
import 'package:medarkan/features/admin_review/presentation/widgets/admin_pharmacy_queue_view.dart';
import 'package:medarkan/features/admin_review/presentation/widgets/admin_practitioner_queue_view.dart';
import 'package:medarkan/core/di/injection_container.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_queue_cubit.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_review_kind_descriptor.dart';

enum _AdminQueueTab { practitioners, pharmacies, consultants }

class AdminQueueScreen extends StatefulWidget {
  const AdminQueueScreen({super.key});

  @override
  State<AdminQueueScreen> createState() => _AdminQueueScreenState();
}

class _AdminQueueScreenState extends State<AdminQueueScreen> {
  _AdminQueueTab _tab = _AdminQueueTab.practitioners;
  AdminQueueCubit? _consultantQueue;

  void _select(_AdminQueueTab tab) {
    if (_tab == tab) return;
    if (tab == _AdminQueueTab.pharmacies) {
      context.read<AdminPharmacyQueueCubit>().loadIfNeeded();
    } else if (tab == _AdminQueueTab.consultants && _consultantQueue == null) {
      final cubit = sl<AdminQueueCubit>(param1: AdminReviewKind.consultant);
      _consultantQueue = cubit;
      cubit.load();
    }
    setState(() => _tab = tab);
  }

  @override
  void dispose() {
    _consultantQueue?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return ScreenWrapper(
      scrollable: false,
      padding: EdgeInsetsDirectional.zero,
      appBar: AppBar(
        title: Text(l10n.adminQueueTitle),
        actions: [
          IconButton(
            tooltip: l10n.adminLegalTitle,
            onPressed: () => context.push(AppRoutes.adminLegalConsultations),
            icon: const Icon(Icons.balance_outlined),
          ),
          IconButton(
            tooltip: l10n.careerAdminTitle,
            onPressed: () => context.push(AppRoutes.adminCareerConsultations),
            icon: const Icon(Icons.support_agent_outlined),
          ),
          IconButton(
            tooltip: l10n.urgentAdminTitle,
            onPressed: () => context.push(AppRoutes.adminUrgentPayments),
            icon: const Icon(Icons.payments_outlined),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.xl,
              AppSpacing.md,
              AppSpacing.xl,
              AppSpacing.sm,
            ),
            child: _QueueSegmentControl(selected: _tab, onSelected: _select),
          ),
          Expanded(
            child: switch (_tab) {
              _AdminQueueTab.pharmacies => const AdminPharmacyQueueView(),
              _AdminQueueTab.consultants => AdminPractitionerQueueView(
                cubit: _consultantQueue!,
              ),
              _ => const AdminPractitionerQueueView(),
            },
          ),
        ],
      ),
    );
  }
}

class _QueueSegmentControl extends StatelessWidget {
  const _QueueSegmentControl({
    required this.selected,
    required this.onSelected,
  });
  final _AdminQueueTab selected;
  final ValueChanged<_AdminQueueTab> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Row(
        children: [
          Expanded(
            child: _SegmentButton(
              selected: selected == _AdminQueueTab.practitioners,
              label: context.l10n.adminQueuePractitionersTab,
              onTap: () => onSelected(_AdminQueueTab.practitioners),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: _SegmentButton(
              selected: selected == _AdminQueueTab.pharmacies,
              label: context.l10n.adminQueuePharmaciesTab,
              onTap: () => onSelected(_AdminQueueTab.pharmacies),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: _SegmentButton(
              selected: selected == _AdminQueueTab.consultants,
              label: context.l10n.adminQueueConsultantsTab,
              onTap: () => onSelected(_AdminQueueTab.consultants),
            ),
          ),
        ],
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.selected,
    required this.label,
    required this.onTap,
  });
  final bool selected;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    button: true,
    child: Material(
      color: selected
          ? Theme.of(context).colorScheme.primaryContainer
          : Colors.transparent,
      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSpacing.minTouchTarget,
          ),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              child: Text(label, textAlign: TextAlign.center, maxLines: 2),
            ),
          ),
        ),
      ),
    ),
  );
}
