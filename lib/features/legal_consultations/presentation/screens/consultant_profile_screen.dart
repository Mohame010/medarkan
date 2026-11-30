import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_button.dart';
import 'package:medarkan/core/widgets/app_loading_skeleton.dart';
import 'package:medarkan/core/widgets/app_snack_bar.dart';
import 'package:medarkan/core/widgets/app_state_view.dart';
import 'package:medarkan/core/widgets/app_text_field.dart';
import 'package:medarkan/core/widgets/screen_wrapper.dart';
import 'package:medarkan/features/legal_consultations/presentation/cubit/legal_consultant_cubits.dart';
import 'package:medarkan/features/legal_consultations/presentation/utils/legal_consultation_l10n.dart';
import 'package:medarkan/features/legal_consultations/presentation/utils/legal_consultation_memory_holder.dart';
import 'package:medarkan/features/lookups/domain/entities/legal_specialty.dart';

class ConsultantProfileScreen extends StatefulWidget {
  const ConsultantProfileScreen({
    required this.specialties,
    required this.holder,
    super.key,
  });
  final List<LegalSpecialty> specialties;
  final LegalConsultationMemoryHolder holder;
  @override
  State<ConsultantProfileScreen> createState() =>
      _ConsultantProfileScreenState();
}

class _ConsultantProfileScreenState extends State<ConsultantProfileScreen> {
  final _bio = TextEditingController();
  final _rate = TextEditingController();
  final Set<String> _selected = {};
  bool _prefilled = false;
  @override
  void dispose() {
    _bio.dispose();
    _rate.dispose();
    super.dispose();
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocConsumer<ConsultantProfileCubit, ConsultantProfileState>(
    listener: (context, state) {
      if (state.errorCode != null) {
        AppSnackBar.error(
          context,
          legalConsultationError(context.l10n, state.errorCode),
        );
      }
    },
    builder: (context, state) {
      if (state.status == LegalLoadStatus.loading) {
        return const Scaffold(
          body: SafeArea(
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.xl),
              child: AppLoadingSkeleton(rows: 8),
            ),
          ),
        );
      }
      final profile = widget.holder.profile;
      if (profile == null) {
        return Scaffold(
          body: SafeArea(
            child: AppStateView(
              icon: Icons.error_outline,
              title: context.l10n.notificationsErrorTitle,
              body: context.l10n.unexpectedError,
              actionLabel: context.l10n.retryButton,
              onAction: context.read<ConsultantProfileCubit>().load,
            ),
          ),
        );
      }
      if (!_prefilled) {
        _prefilled = true;
        _bio.text = profile.bio;
        _rate.text = (profile.hourlyRatePiasters ~/ 100).toString();
        _selected.addAll(profile.specialties);
      }
      final locale = Localizations.localeOf(context).languageCode;
      return ScreenWrapper(
        appBar: AppBar(title: Text(context.l10n.legalMyProfileTitle)),
        bottomNavigationBar: AppButton(
          text: context.l10n.legalSave,
          isLoading: state.saving,
          onPressed: state.saving
              ? null
              : () => context.read<ConsultantProfileCubit>().save(
                  specialties: _selected.toList(growable: false),
                  bio: _bio.text,
                  rateEgp: _rate.text,
                ),
        ),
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
                      context.l10n.legalPublicPreview,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Text(profile.fullName),
                    Text(
                      '${profile.ratingAverage.toStringAsFixed(2)} ★ (${profile.ratingCount})',
                    ),
                    Text(profile.bio),
                    Text(
                      context.l10n.legalRateValue(
                        profile.hourlyRatePiasters ~/ 100,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(context.l10n.legalLockedBarFields),
                    SelectableText(profile.barNumber),
                    Text(profile.barGrade),
                    Text(profile.firstRegistrationYear.toString()),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              controller: _bio,
              label: context.l10n.legalBioLabel,
              maxLines: 4,
              inputFormatters: [LengthLimitingTextInputFormatter(300)],
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              controller: _rate,
              label: context.l10n.legalHourlyRateLabel,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(context.l10n.legalSpecialtiesLabel),
            Wrap(
              spacing: AppSpacing.xs,
              children: widget.specialties
                  .map(
                    (specialty) => FilterChip(
                      label: Text(specialty.localizedName(locale)),
                      selected: _selected.contains(specialty.code),
                      onSelected: (_) => setState(() {
                        if (!_selected.remove(specialty.code) &&
                            _selected.length < 5) {
                          _selected.add(specialty.code);
                        }
                      }),
                    ),
                  )
                  .toList(growable: false),
            ),
            const Divider(height: AppSpacing.xxxl),
            Text(
              context.l10n.legalReceivedReviews,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            for (final review in state.reviews)
              ListTile(
                leading: Text('${review.stars} ★'),
                title: Text(
                  review.comment.isEmpty
                      ? context.l10n.legalNoReviewComment
                      : review.comment,
                ),
                subtitle: Text(
                  '${review.reviewerFirstName} · ${locale == 'ar' ? review.governorateNameAr : review.governorateNameEn}',
                ),
              ),
            if (state.hasMoreReviews)
              TextButton(
                onPressed: state.loadingMore
                    ? null
                    : context.read<ConsultantProfileCubit>().loadMoreReviews,
                child: state.loadingMore
                    ? const CircularProgressIndicator()
                    : Text(context.l10n.legalLoadMore),
              ),
            const Divider(height: AppSpacing.xxxl),
            Text(
              context.l10n.legalPlansTitle,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Text(context.l10n.legalPlansManual),
            for (final plan in state.plans)
              Card(
                child: ListTile(
                  title: Text(locale == 'ar' ? plan.nameAr : plan.nameEn),
                  subtitle: Text(
                    context.l10n.legalPlanDetails(
                      plan.proposals,
                      plan.durationDays,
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
