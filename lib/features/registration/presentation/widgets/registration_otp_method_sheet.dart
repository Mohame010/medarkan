import 'package:flutter/material.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/features/registration/domain/entities/registration_otp_method.dart';
import 'package:medarkan/core/di/injection_container.dart';
import 'package:medarkan/core/widgets/app_snack_bar.dart';
import 'package:medarkan/features/auth/domain/usecases/get_otp_availability_use_case.dart';
import 'package:medarkan/core/utils/password_policy.dart';

Future<RegistrationOtpMethod?> showRegistrationOtpMethodSheet(
  BuildContext context, {
  required String password,
  required String confirmation,
}) async {
  final result = await sl<GetOtpAvailabilityUseCase>()();
  if (!context.mounted) return null;
  final availability = result.dataOrNull;
  if (availability == null) {
    AppSnackBar.error(context, context.l10n.networkError);
    return null;
  }
  if (!PasswordPolicy.isValid(password) || password != confirmation) {
    return RegistrationOtpMethod.none;
  }
  if (!availability.whatsApp && !availability.email) {
    return RegistrationOtpMethod.none;
  }
  if (availability.whatsApp && !availability.email) {
    return RegistrationOtpMethod.phone;
  }
  if (!availability.whatsApp && availability.email) {
    return RegistrationOtpMethod.email;
  }
  final theme = Theme.of(context);
  return showModalBottomSheet<RegistrationOtpMethod>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.l10n.registrationOtpMethodTitle,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(context.l10n.registrationOtpMethodSubtitle),
            const SizedBox(height: AppSpacing.md),
            _MethodTile(
              icon: Icons.chat_bubble_outline,
              title: context.l10n.registrationOtpWhatsApp,
              subtitle: context.l10n.registrationOtpWhatsAppSubtitle,
              onTap: () => Navigator.pop(context, RegistrationOtpMethod.phone),
            ),
            const SizedBox(height: AppSpacing.sm),
            _MethodTile(
              icon: Icons.email_outlined,
              title: context.l10n.registrationOtpEmail,
              subtitle: context.l10n.registrationOtpEmailSubtitle,
              onTap: () => Navigator.pop(context, RegistrationOtpMethod.email),
            ),
          ],
        ),
      ),
    ),
  );
}

class _MethodTile extends StatelessWidget {
  const _MethodTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Icon(icon, size: 28),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(subtitle),
                ],
              ),
            ),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    ),
  );
}
