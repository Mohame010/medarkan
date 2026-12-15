import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_loading_skeleton.dart';
import 'package:medarkan/core/widgets/app_section_card.dart';
import 'package:medarkan/core/widgets/app_snack_bar.dart';
import 'package:medarkan/core/widgets/app_state_view.dart';
import 'package:medarkan/core/widgets/screen_wrapper.dart';
import 'package:medarkan/features/legal_consultations/presentation/cubit/legal_owner_cubits.dart';
import 'package:medarkan/features/legal_consultations/presentation/utils/legal_consultation_l10n.dart';
import 'package:medarkan/features/legal_consultations/presentation/widgets/legal_owner_proposal_card.dart';

class LegalOwnerReviewScreen extends StatelessWidget {
  const LegalOwnerReviewScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<
        LegalOwnerRequestDetailsCubit,
        LegalOwnerRequestDetailsState
      >(
        listenWhen: (previous, current) =>
            previous.errorCode != current.errorCode ||
            previous.action != current.action,
        listener: (context, state) {
          if (state.errorCode != null) {
            AppSnackBar.error(
              context,
              legalConsultationError(context.l10n, state.errorCode),
            );
          } else if (state.action == 'reviewed') {
            AppSnackBar.success(
              context,
              context.l10n.legalOwnerReviewSubmitted,
            );
            Navigator.of(context).pop();
          }
        },
        builder: (context, state) => ScreenWrapper(
          maxWidth: 560,
          appBar: AppBar(title: Text(context.l10n.legalOwnerReviewTitle)),
          child: _body(context, state),
        ),
      );

  Widget _body(BuildContext context, LegalOwnerRequestDetailsState state) {
    if (state.status == LegalOwnerLoad.loading && state.request == null) {
      return const AppLoadingSkeleton(rows: 4);
    }
    if (state.status == LegalOwnerLoad.failure && state.request == null) {
      return AppStateView(
        icon: Icons.error_outline_rounded,
        title: context.l10n.notificationsErrorTitle,
        body: legalConsultationError(context.l10n, state.errorCode),
        actionLabel: context.l10n.retryButton,
        onAction: context.read<LegalOwnerRequestDetailsCubit>().load,
      );
    }
    final request = state.request;
    if (request == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                request.title,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                request.description,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        LegalOwnerReviewForm(
          cubit: context.read<LegalOwnerRequestDetailsCubit>(),
        ),
      ],
    );
  }
}
