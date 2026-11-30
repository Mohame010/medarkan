import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/utils/app_contact_actions.dart';
import 'package:medarkan/core/widgets/app_loading_skeleton.dart';
import 'package:medarkan/core/widgets/app_snack_bar.dart';
import 'package:medarkan/core/widgets/app_state_view.dart';
import 'package:medarkan/core/widgets/screen_wrapper.dart';
import 'package:medarkan/features/legal_consultations/presentation/cubit/legal_consultant_cubits.dart';
import 'package:medarkan/features/legal_consultations/presentation/utils/legal_consultation_memory_holder.dart';

class LegalMatchScreen extends StatelessWidget {
  const LegalMatchScreen({required this.holder, super.key});
  final LegalConsultationMemoryHolder holder;

  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<LegalMatchCubit, LegalLoadStatus>(
    builder: (context, status) {
      if (status == LegalLoadStatus.loading) {
        return const Scaffold(
          body: SafeArea(
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.xl),
              child: AppLoadingSkeleton(rows: 6),
            ),
          ),
        );
      }
      final match = holder.match;
      if (status == LegalLoadStatus.failure || match == null) {
        return Scaffold(
          body: SafeArea(
            child: AppStateView(
              icon: Icons.error_outline,
              title: context.l10n.notificationsErrorTitle,
              body: context.l10n.unexpectedError,
              actionLabel: context.l10n.retryButton,
              onAction: context.read<LegalMatchCubit>().load,
            ),
          ),
        );
      }
      return ScreenWrapper(
        appBar: AppBar(title: Text(context.l10n.legalMatchTitle)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      match.title,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(match.description),
                    if (match.pharmacyName != null) ...[
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        '${context.l10n.legalPharmacyLabel}: ${match.pharmacyName}',
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Card(
              child: ListTile(
                title: Text(context.l10n.legalOwnerPhone),
                subtitle: SelectableText(
                  match.counterpartPhone,
                  textDirection: TextDirection.ltr,
                ),
                leading: const Icon(Icons.phone_outlined),
                trailing: Wrap(
                  spacing: AppSpacing.xs,
                  children: [
                    IconButton(
                      tooltip: context.l10n.legalCopyPhone,
                      onPressed: () async {
                        await Clipboard.setData(
                          ClipboardData(text: match.counterpartPhone),
                        );
                        if (context.mounted) {
                          AppSnackBar.success(
                            context,
                            context.l10n.legalPhoneCopied,
                          );
                        }
                      },
                      icon: const Icon(Icons.copy_outlined),
                    ),
                    IconButton(
                      tooltip: context.l10n.legalCallPhone,
                      onPressed: () =>
                          AppContactActions.dial(match.counterpartPhone),
                      icon: const Icon(Icons.call_outlined),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              context.l10n.legalAttachmentsTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            if (match.attachmentCount == 0)
              Text(context.l10n.legalNoAttachments)
            else if (holder.attachmentPages.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Text(context.l10n.legalAttachmentsBackendUnavailable),
                ),
              )
            else
              for (final page in holder.attachmentPages)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: Semantics(
                    label: context.l10n.legalAttachmentPage(page),
                    image: true,
                    child: InteractiveViewer(
                      minScale: 1,
                      maxScale: 5,
                      child: Image.memory(
                        holder.attachment(page)!,
                        gaplessPlayback: false,
                      ),
                    ),
                  ),
                ),
          ],
        ),
      );
    },
  );
}
