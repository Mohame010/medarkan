import 'package:flutter/material.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/router/app_routes.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_icon_box.dart';
import 'package:medarkan/features/home/presentation/widgets/home_action_card.dart';
import 'package:medarkan/features/legal_consultations/presentation/widgets/consultant_home_section.dart';
import 'package:medarkan/features/verification/presentation/utils/verification_reason_l10n.dart';

class HomeConsultantSection extends StatelessWidget {
  const HomeConsultantSection({
    required this.onOpenVerification,
    super.key,
    this.latestRequestStatus,
    this.latestReasonCode,
    this.renewalAvailable = false,
  });

  final String? latestRequestStatus;
  final String? latestReasonCode;
  final bool renewalAvailable;
  final Future<void> Function(String location) onOpenVerification;

  String _consultantActionTitle(BuildContext context) =>
      switch (latestRequestStatus) {
        'pending' => context.l10n.consultantVerificationPending,
        'needs_resubmission' ||
        'rejected' => context.l10n.consultantVerificationRetry,
        'approved' => context.l10n.consultantVerificationVerified,
        _ => context.l10n.consultantVerificationStart,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const ConsultantHomeSection(),
        const SizedBox(height: AppSpacing.xxl),
        if (renewalAvailable) ...[
          HomeActionCard(
            icon: Icons.event_repeat_outlined,
            title: l10n.consultantRenewalTitle,
            subtitle: l10n.consultantRenewalSubtitle,
            tone: AppTone.gold,
            onTap: () => onOpenVerification(
              '${AppRoutes.consultantVerification}?renew=true',
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        if (latestRequestStatus != 'approved')
          HomeActionCard(
            icon: Icons.verified_user_outlined,
            title: _consultantActionTitle(context),
            subtitle: latestReasonCode == null
                ? l10n.consultantVerificationHomeSubtitle
                : verificationReasonMessage(l10n, latestReasonCode),
            onTap: () => onOpenVerification(
              latestRequestStatus == 'pending'
                  ? '${AppRoutes.consultantVerification}?status=true'
                  : AppRoutes.consultantVerification,
            ),
          ),
      ],
    );
  }
}
