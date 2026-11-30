import 'package:flutter/material.dart';
import 'package:medarkan/core/l10n/cubit/locale_cubit.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/theme/cubit/theme_cubit.dart';
import 'package:medarkan/core/widgets/app_section_card.dart';

class ProfilePreferencesCard extends StatelessWidget {
  const ProfilePreferencesCard({
    required this.localeCubit,
    required this.themeCubit,
    super.key,
  });

  final LocaleCubit localeCubit;
  final ThemeCubit themeCubit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.profilePreferences,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        AppSectionCard(
          padding: EdgeInsetsDirectional.zero,
          child: Column(
            children: [
              ListTile(
                minTileHeight: 56,
                leading: const Icon(Icons.language_rounded),
                title: Text(l10n.profileLanguage),
                subtitle: Text(
                  localeCubit.state.isArabic
                      ? l10n.profileLanguageArabic
                      : l10n.profileLanguageEnglish,
                ),
                trailing: const Icon(Icons.swap_horiz_rounded),
                onTap: localeCubit.toggleLocale,
              ),
              const Padding(
                padding: EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacing.lg,
                ),
                child: Divider(),
              ),
              ListTile(
                minTileHeight: 56,
                leading: const Icon(Icons.contrast_rounded),
                title: Text(l10n.profileTheme),
                trailing: DropdownButton<ThemeMode>(
                  value: themeCubit.state,
                  underline: const SizedBox.shrink(),
                  items: [
                    DropdownMenuItem(
                      value: ThemeMode.system,
                      child: Text(l10n.profileThemeSystem),
                    ),
                    DropdownMenuItem(
                      value: ThemeMode.light,
                      child: Text(l10n.profileThemeLight),
                    ),
                    DropdownMenuItem(
                      value: ThemeMode.dark,
                      child: Text(l10n.profileThemeDark),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) themeCubit.setMode(value);
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
