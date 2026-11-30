import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medarkan/core/di/injection_container.dart';
import 'package:medarkan/core/l10n/cubit/locale_cubit.dart';
import 'package:medarkan/core/l10n/cubit/locale_state.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/router/app_routes.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_button.dart';
import 'package:medarkan/core/widgets/app_icon_box.dart';
import 'package:medarkan/core/widgets/app_status_badge.dart';
import 'package:medarkan/core/widgets/screen_wrapper.dart';
import 'package:medarkan/features/onboarding/domain/entities/user_role.dart';
import 'package:medarkan/features/onboarding/presentation/cubit/role_selection_cubit.dart';
import 'package:medarkan/features/onboarding/presentation/cubit/role_selection_state.dart';
import 'package:medarkan/features/onboarding/presentation/widgets/role_option_card.dart';
import 'package:medarkan/features/registration/domain/usecases/clear_registration_draft_use_case.dart';

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return ScreenWrapper(
      scrollable: false,
      appBar: AppBar(
        title: Text(
          l10n.appTitle,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: const [_LanguageToggleButton()],
      ),
      bottomNavigationBar: BlocBuilder<RoleSelectionCubit, RoleSelectionState>(
        buildWhen: (prev, curr) =>
            prev.hasValidationError != curr.hasValidationError,
        builder: (context, state) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (state.hasValidationError)
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                    bottom: AppSpacing.sm,
                  ),
                  child: Text(
                    l10n.pleaseSelectRole,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.error,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              AppButton(
                text: l10n.continueButton,
                onPressed: () {
                  final cubit = context.read<RoleSelectionCubit>();
                  final isValid = cubit.validateAndProceed();
                  if (isValid && context.mounted) {
                    final selectedRole = cubit.state.selectedRole;
                    if (selectedRole != null) {
                      final route = switch (selectedRole) {
                        UserRole.pharmacist => AppRoutes.registerPharmacist,
                        UserRole.intern => AppRoutes.registerIntern,
                        UserRole.pharmacyOwner =>
                          AppRoutes.registerPharmacyOwner,
                        UserRole.legalConsultant =>
                          AppRoutes.registerLegalConsultant,
                      };
                      context.push(route);
                    }
                  }
                },
              ),
              const SizedBox(height: AppSpacing.xs),
              TextButton(
                onPressed: () {
                  sl<ClearRegistrationDraftUseCase>()();
                  context.push(AppRoutes.phoneLogin);
                },
                child: Text(l10n.alreadyHaveAccount),
              ),
            ],
          );
        },
      ),
      child: const _RoleSelectionBody(),
    );
  }
}

class _RoleSelectionBody extends StatelessWidget {
  const _RoleSelectionBody();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return BlocBuilder<RoleSelectionCubit, RoleSelectionState>(
      buildWhen: (prev, curr) => prev.selectedRole != curr.selectedRole,
      builder: (context, state) {
        final cubit = context.read<RoleSelectionCubit>();

        return CustomScrollView(
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: [
                        Text(
                          l10n.chooseRoleTitle,
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        AppStatusBadge(
                          label: l10n.chooseRoleRequiredBadge,
                          icon: Icons.person_outline_rounded,
                          tone: AppTone.primary,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      l10n.chooseRoleSubtitle,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    RoleOptionCard(
                      badgeText: l10n.rolePharmacistBadge,
                      title: l10n.rolePharmacistTitle,
                      subtitle: l10n.rolePharmacistSubtitle,
                      description: l10n.rolePharmacistDesc,
                      icon: Icons.medical_services_outlined,
                      tags: [
                        l10n.rolePharmacistTagSyndicate,
                        l10n.rolePharmacistTagInsurance,
                      ],
                      isSelected: state.selectedRole == UserRole.pharmacist,
                      onTap: () => cubit.selectRole(UserRole.pharmacist),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    RoleOptionCard(
                      title: l10n.rolePharmacyOwnerTitle,
                      subtitle: l10n.rolePharmacyOwnerSubtitle,
                      description: l10n.rolePharmacyOwnerDesc,
                      icon: Icons.storefront_outlined,
                      tags: [l10n.rolePharmacyOwnerTagAvailability],
                      isSelected: state.selectedRole == UserRole.pharmacyOwner,
                      onTap: () => cubit.selectRole(UserRole.pharmacyOwner),
                    ),
                    // const SizedBox(height: AppSpacing.md),
                    // RoleOptionCard(
                    //   title: l10n.roleLegalConsultantTitle,
                    //   subtitle: l10n.roleLegalConsultantSubtitle,
                    //   description: l10n.roleLegalConsultantDesc,
                    //   icon: Icons.gavel_outlined,
                    //   tags: [
                    //     l10n.roleLegalConsultantTagVerified,
                    //     l10n.roleLegalConsultantTagSpecialties,
                    //   ],
                    //   isSelected: state.selectedRole == UserRole.legalConsultant,
                    //   onTap: () => cubit.selectRole(UserRole.legalConsultant),
                    // ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _LanguageToggleButton extends StatelessWidget {
  const _LanguageToggleButton();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LocaleCubit, LocaleState>(
      buildWhen: (prev, curr) => prev.locale != curr.locale,
      builder: (context, state) {
        return TextButton(
          onPressed: () => context.read<LocaleCubit>().toggleLocale(),
          child: Text(
            context.l10n.switchLanguage,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        );
      },
    );
  }
}
