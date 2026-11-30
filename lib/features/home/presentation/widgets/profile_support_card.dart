import 'package:flutter/material.dart';
import 'package:medarkan/core/config/support_contact_config.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/utils/app_contact_actions.dart';
import 'package:medarkan/core/widgets/app_icon_box.dart';
import 'package:medarkan/core/widgets/app_section_card.dart';
import 'package:medarkan/core/widgets/app_snack_bar.dart';

class ProfileSupportCard extends StatefulWidget {
  const ProfileSupportCard({super.key});

  @override
  State<ProfileSupportCard> createState() => _ProfileSupportCardState();
}

class _ProfileSupportCardState extends State<ProfileSupportCard> {
  late Future<SupportContactConfig> _contactFuture;

  @override
  void initState() {
    super.initState();
    _contactFuture = SupportContactConfig.load();
  }

  Future<void> _openWhatsApp(String phone) async {
    final opened = await AppContactActions.openWhatsApp(phone);
    if (!opened && mounted) {
      AppSnackBar.error(context, context.l10n.supportWhatsAppUnavailable);
    }
  }

  Future<void> _openEmail(String email) async {
    final opened = await AppContactActions.composeEmail(email);
    if (!opened && mounted) {
      AppSnackBar.error(context, context.l10n.supportEmailUnavailable);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return FutureBuilder<SupportContactConfig>(
      future: _contactFuture,
      builder: (context, snapshot) {
        final config = snapshot.data;
        final whatsapp =
            config?.whatsapp ?? SupportContactConfig.defaultWhatsApp;
        final email = config?.email ?? SupportContactConfig.defaultEmail;
        return AppSectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const AppIconBox(
                    icon: Icons.support_agent_rounded,
                    tone: AppTone.primary,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.supportTitle,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          l10n.supportSubtitle,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              const Divider(),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(
                  Icons.chat_rounded,
                  color: Color(0xFF25D366),
                ),
                title: Text(l10n.supportWhatsApp),
                subtitle: Text(whatsapp, textDirection: TextDirection.ltr),
                trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                onTap: () => _openWhatsApp(whatsapp),
              ),
              const Divider(),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.email_outlined),
                title: Text(l10n.supportEmail),
                subtitle: Text(email, textDirection: TextDirection.ltr),
                trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                onTap: () => _openEmail(email),
              ),
            ],
          ),
        );
      },
    );
  }
}
