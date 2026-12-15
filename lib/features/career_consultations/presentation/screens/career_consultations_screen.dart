import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/widgets/app_snack_bar.dart';
import 'package:medarkan/features/career_consultations/domain/entities/career_consultation.dart';
import 'package:medarkan/features/career_consultations/presentation/cubit/career_consultations_cubit.dart';
import 'package:medarkan/features/career_consultations/presentation/widgets/career_create_dialog.dart';
import 'package:medarkan/features/career_consultations/presentation/widgets/career_admin_dialog.dart';
import 'package:medarkan/features/career_consultations/presentation/widgets/career_rating_dialog.dart';

class CareerConsultationsScreen extends StatefulWidget {
  const CareerConsultationsScreen({
    required this.admin,
    this.ratingId,
    super.key,
  });
  final bool admin;
  final String? ratingId;

  @override
  State<CareerConsultationsScreen> createState() =>
      _CareerConsultationsScreenState();
}

class _CareerConsultationsScreenState extends State<CareerConsultationsScreen> {
  bool _ratingOpened = false;

  void _onState(BuildContext context, CareerConsultationsState state) {
    if (state.errorCode != null) {
      AppSnackBar.error(
        context,
        state.errorCode == 'quota_exhausted'
            ? context.l10n.careerQuotaExhausted
            : context.l10n.careerRequestFailed,
      );
    }
    if (!_ratingOpened &&
        widget.ratingId != null &&
        !state.loading &&
        state.items.any(
          (item) =>
              item.id == widget.ratingId &&
              item.status == 'completed' &&
              item.rating == null,
        )) {
      _ratingOpened = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        showDialog<void>(
          context: context,
          builder: (_) => BlocProvider.value(
            value: context.read<CareerConsultationsCubit>(),
            child: CareerRatingDialog(id: widget.ratingId!),
          ),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<CareerConsultationsCubit, CareerConsultationsState>(
        listener: _onState,
        builder: (context, state) => Scaffold(
          appBar: AppBar(
            title: Text(
              widget.admin
                  ? context.l10n.careerAdminTitle
                  : context.l10n.careerTitle,
            ),
          ),
          floatingActionButton: !widget.admin && state.roles.isNotEmpty
              ? FloatingActionButton.extended(
                  onPressed: state.acting
                      ? null
                      : () => showDialog<void>(
                          context: context,
                          builder: (_) => BlocProvider.value(
                            value: context.read<CareerConsultationsCubit>(),
                            child: CareerCreateDialog(roles: state.roles),
                          ),
                        ),
                  icon: const Icon(Icons.add),
                  label: Text(context.l10n.careerCreate),
                )
              : null,
          body: RefreshIndicator(
            onRefresh: () => context.read<CareerConsultationsCubit>().load(),
            child: state.loading && state.items.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : state.items.isEmpty
                ? ListView(
                    children: [
                      SizedBox(height: MediaQuery.sizeOf(context).height * .3),
                      Center(child: Text(context.l10n.careerEmpty)),
                    ],
                  )
                : ListView.separated(
                    padding: const EdgeInsetsDirectional.all(16),
                    itemCount: state.items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) => _CareerCard(
                      item: state.items[index],
                      admin: widget.admin,
                    ),
                  ),
          ),
        ),
      );
}

class _CareerCard extends StatelessWidget {
  const _CareerCard({required this.item, required this.admin});
  final CareerConsultation item;
  final bool admin;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final color = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(item.title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(item.description),
            if (admin) ...[
              const Divider(),
              Text('${item.fullName ?? ''} · ${item.phone ?? ''}'),
              Text(
                item.role == 'pharmacy_owner'
                    ? l10n.careerOwnerRole
                    : l10n.careerPharmacistRole,
              ),
            ],
            const SizedBox(height: 12),
            _TimelineStep(label: l10n.careerSubmitted, active: true),
            _TimelineStep(
              label: l10n.careerReceived,
              active: item.status != 'submitted',
            ),
            _TimelineStep(
              label: l10n.careerCompleted,
              active: item.status == 'completed',
            ),
            if (item.responseMessage != null) ...[
              const Divider(),
              Text(
                l10n.careerTeamMessage,
                style: TextStyle(
                  color: color.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(item.responseMessage!),
            ],
            if (item.completionMethod != null)
              Text(
                item.completionMethod == 'phone'
                    ? l10n.careerByPhone
                    : l10n.careerByMessage,
              ),
            if (admin && item.status != 'completed')
              TextButton(
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (_) => BlocProvider.value(
                    value: context.read<CareerConsultationsCubit>(),
                    child: CareerAdminDialog(item: item),
                  ),
                ),
                child: Text(l10n.careerManage),
              ),
            if (!admin && item.status == 'completed' && item.rating == null)
              TextButton(
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (_) => BlocProvider.value(
                    value: context.read<CareerConsultationsCubit>(),
                    child: CareerRatingDialog(id: item.id),
                  ),
                ),
                child: Text(l10n.careerRate),
              ),
            if (item.rating != null) Text(l10n.careerRated(item.rating!)),
          ],
        ),
      ),
    );
  }
}

class _TimelineStep extends StatelessWidget {
  const _TimelineStep({required this.label, required this.active});
  final String label;
  final bool active;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(
        active ? Icons.check_circle : Icons.radio_button_unchecked,
        color: active
            ? Theme.of(context).colorScheme.primary
            : Theme.of(context).colorScheme.outline,
      ),
      const SizedBox(width: 8),
      Text(label),
    ],
  );
}
