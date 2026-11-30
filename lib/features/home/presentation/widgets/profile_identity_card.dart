import 'package:flutter/material.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_section_card.dart';
import 'package:medarkan/features/home/domain/entities/user_profile.dart';
import 'package:medarkan/features/home/presentation/cubit/home_state.dart';
import 'package:medarkan/features/home/presentation/widgets/home_verification_badge.dart';

class ProfileIdentityCard extends StatelessWidget {
  const ProfileIdentityCard({
    required this.profile,
    required this.homeState,
    required this.onVerificationReturn,
    super.key,
    this.latestRequestStatus,
    this.userPhone,
    this.userEmail,
  });

  final UserProfile profile;
  final HomeState homeState;
  final String? latestRequestStatus;
  final String? userPhone;
  final String? userEmail;
  final Future<void> Function() onVerificationReturn;

  String _resolveRoleName(BuildContext context, String role) {
    final l10n = context.l10n;
    return switch (role) {
      'pharmacist' => l10n.adminKindPharmacist,
      'intern' => l10n.chooseRoleSubtitle,
      'pharmacy_owner' => l10n.urgentPharmacy,
      'legal_consultant' => l10n.adminKindLegalConsultant,
      _ => role,
    };
  }

  IconData _resolveRoleIcon(String role) => switch (role) {
    'pharmacist' => Icons.medication_outlined,
    'intern' => Icons.school_outlined,
    'pharmacy_owner' => Icons.local_pharmacy_outlined,
    'legal_consultant' => Icons.gavel_outlined,
    _ => Icons.badge_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final initial = profile.fullName.trim().isNotEmpty
        ? profile.fullName.trim().characters.first
        : '';
    final contact = userPhone ?? userEmail;

    return AppSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: theme.colorScheme.primary.withAlpha(50),
                    width: 1.5,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  initial,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: theme.colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      profile.fullName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (contact != null && contact.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        contact,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textDirection: TextDirection.ltr,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (homeState.roles.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final role in homeState.roles)
                  _ProfileRoleChip(
                    icon: _resolveRoleIcon(role),
                    label: _resolveRoleName(context, role),
                  ),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          const Divider(),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              Text(
                l10n.homePersonalVerificationLabel,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
              HomeVerificationBadge(
                status: profile.verificationStatus,
                latestRequestStatus: latestRequestStatus,
                hasPractitionerRole: homeState.isPractitioner,
                isPharmacyOwner: homeState.isPharmacyOwner,
                isLegalConsultant: homeState.isLegalConsultant,
                onVerificationReturn: onVerificationReturn,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProfileRoleChip extends StatelessWidget {
  const _ProfileRoleChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs + 2,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
        border: Border.all(color: theme.colorScheme.outline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: theme.colorScheme.primary),
          const SizedBox(width: AppSpacing.xs),
          Flexible(
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
