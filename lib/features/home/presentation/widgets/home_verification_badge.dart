import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/router/app_routes.dart';
import 'package:medarkan/core/widgets/app_icon_box.dart';
import 'package:medarkan/core/widgets/app_status_badge.dart';

class HomeVerificationBadge extends StatefulWidget {
  const HomeVerificationBadge({
    required this.status,
    required this.hasPractitionerRole,
    required this.isPharmacyOwner,
    required this.onVerificationReturn,
    super.key,
    this.latestRequestStatus,
    this.isLegalConsultant = false,
  });

  final String status;
  final String? latestRequestStatus;
  final bool hasPractitionerRole;
  final bool isPharmacyOwner;
  final bool isLegalConsultant;
  final Future<void> Function() onVerificationReturn;

  @override
  State<HomeVerificationBadge> createState() => _HomeVerificationBadgeState();
}

class _HomeVerificationBadgeState extends State<HomeVerificationBadge> {
  bool _isLoading = false;

  bool get _isPending =>
      widget.status == 'pending' || widget.latestRequestStatus == 'pending';

  bool get _isRejected =>
      widget.status == 'rejected' ||
      widget.status == 'needs_resubmission' ||
      widget.latestRequestStatus == 'rejected' ||
      widget.latestRequestStatus == 'needs_resubmission';

  bool get _isUnverified => widget.status == 'unverified';

  bool get _canOpenStatus => _isUnverified || _isPending || _isRejected;

  Future<void> _handleTap() async {
    if (!_canOpenStatus || _isLoading) return;
    setState(() => _isLoading = true);
    try {
      final location = widget.isLegalConsultant
          ? (_isUnverified
                ? AppRoutes.consultantVerification
                : '${AppRoutes.consultantVerification}?status=true')
          : _isUnverified
          ? AppRoutes.verification
          : AppRoutes.verificationStatus;
      await context.push(location);
      if (context.mounted) await widget.onVerificationReturn();
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (label, semantics, tone, icon) = switch (widget.status) {
      'verified' => (
        l10n.badgeVerified,
        l10n.badgeVerifiedSemantics,
        AppTone.gold,
        Icons.verified_rounded,
      ),
      'pending' => (
        l10n.badgePending,
        l10n.badgePendingSemantics,
        AppTone.warning,
        Icons.hourglass_empty_rounded,
      ),
      'rejected' => (
        l10n.badgeRejected,
        l10n.badgeRejectedSemantics,
        AppTone.error,
        Icons.cancel_outlined,
      ),
      _ => (
        l10n.badgeUnverified,
        l10n.badgeUnverifiedSemantics,
        AppTone.neutral,
        Icons.shield_outlined,
      ),
    };

    final showSpinner = _isLoading && !_isPending;
    final isRoleAware =
        widget.hasPractitionerRole || widget.isLegalConsultant;

    return Semantics(
      label: isRoleAware ? l10n.homePersonalVerificationLabel : semantics,
      button: _canOpenStatus,
      child: Tooltip(
        message: isRoleAware
            ? l10n.homePersonalVerificationLabel
            : l10n.badgeUnverifiedTooltip,
        child: InkWell(
          borderRadius: BorderRadius.circular(999.0),
          onTap: _canOpenStatus ? _handleTap : null,
          child: AppStatusBadge(
            label: label,
            icon: icon,
            tone: tone,
            isLoading: showSpinner,
          ),
        ),
      ),
    );
  }
}
