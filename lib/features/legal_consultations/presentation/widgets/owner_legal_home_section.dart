import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medarkan/core/config/trial_mode_config.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/router/app_routes.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_loading_skeleton.dart';
import 'package:medarkan/features/legal_consultations/presentation/cubit/legal_owner_cubits.dart';

class OwnerLegalHomeSection extends StatefulWidget {
  const OwnerLegalHomeSection({super.key});

  @override
  State<OwnerLegalHomeSection> createState() => _OwnerLegalHomeSectionState();
}

class _OwnerLegalHomeSectionState extends State<OwnerLegalHomeSection> {
  late final Future<bool> _trialModeEnabled;

  @override
  void initState() {
    super.initState();
    _trialModeEnabled = TrialModeConfig.isEnabled();
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<LegalOwnerEntitlementsCubit, LegalOwnerEntitlementsState>(
    builder: (context, state) {
      if (state.status == LegalOwnerLoad.loading) {
        return const AppLoadingSkeleton(rows: 1);
      }
      if (state.entitlements == null) return const SizedBox.shrink();
      final e = state.entitlements!;
      final theme = Theme.of(context);
      return Card(
        margin: EdgeInsets.zero,
        elevation: 0,
        color: theme.colorScheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          side: BorderSide(
            color: theme.colorScheme.outlineVariant.withValues(alpha: .5),
            width: .75,
          ),
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: AppSpacing.huge,
                    height: AppSpacing.huge,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    ),
                    child: Icon(
                      Icons.gavel_rounded,
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.l10n.legalOwnerHomeTitle,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          context.l10n.legalOwnerHomeSubtitle,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              if (!e.canCreate)
                InkWell(
                  onTap: () => context.push(AppRoutes.pharmacies),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  child: Container(
                    padding: const EdgeInsetsDirectional.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.verified_outlined,
                          color: theme.colorScheme.onSecondaryContainer,
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                context.l10n.legalOwnerVerifyPharmacy,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                context.l10n.legalOwnerVerifyPharmacyBody,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        const Icon(Icons.arrow_forward_rounded),
                      ],
                    ),
                  ),
                )
              else ...[
                FutureBuilder<bool>(
                  future: _trialModeEnabled,
                  builder: (context, snapshot) {
                    if (snapshot.data == true) return const SizedBox.shrink();
                    return Padding(
                      padding: const EdgeInsetsDirectional.only(
                        bottom: AppSpacing.lg,
                      ),
                      child: Container(
                        padding: const EdgeInsetsDirectional.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusMd,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.info_outline_rounded,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Text(
                                context.l10n.legalOwnerLimits(
                                  e.dailyRemaining,
                                  e.openRemaining,
                                ),
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  height: 1.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                FilledButton.icon(
                  onPressed: () => context.push(AppRoutes.legalOwnerCreate),
                  icon: const Icon(Icons.add_rounded),
                  label: Text(context.l10n.legalOwnerNewRequest),
                ),
                const SizedBox(height: AppSpacing.sm),
                OutlinedButton.icon(
                  onPressed: () => context.push(AppRoutes.legalOwnerRequests),
                  icon: const Icon(Icons.list_alt_rounded),
                  label: Text(context.l10n.legalOwnerMyRequests),
                ),
              ],
            ],
          ),
        ),
      );
    },
  );
}
