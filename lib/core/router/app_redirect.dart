import 'package:medarkan/core/config/app_config.dart';
import 'package:medarkan/core/router/app_routes.dart';
import 'package:medarkan/features/auth/presentation/cubit/auth_state.dart';

String? appRedirect({required AuthState authState, required String location}) {
  if (authState is AuthInitial) {
    if (location != AppRoutes.splash) {
      return AppRoutes.splash;
    }
    return null;
  }

  if (authState is Unauthenticated) {
    const unauthenticatedAllowedRoutes = [
      AppRoutes.onboarding,
      AppRoutes.phoneLogin,
      AppRoutes.emailLogin,
      AppRoutes.otpVerification,
      AppRoutes.registerPharmacist,
      AppRoutes.registerIntern,
      AppRoutes.registerPharmacyOwner,
      AppRoutes.registerLegalConsultant,
      AppRoutes.privacyPolicy,
    ];
    if (location.startsWith('/verification')) return AppRoutes.onboarding;

    if (unauthenticatedAllowedRoutes.contains(location)) {
      return null;
    }
    return AppRoutes.onboarding;
  }

  if (authState is Authenticated) {
    switch (authState.registrationStatus) {
      case RegistrationStatus.resolving:
        // Keep the user on their current route while resolution / submission runs.
        return null;

      case RegistrationStatus.error:
        if (location != AppRoutes.roleResolutionError) {
          return AppRoutes.roleResolutionError;
        }
        return null;

      case RegistrationStatus.incomplete:
        const incompleteAllowedRoutes = [
          AppRoutes.onboarding,
          AppRoutes.phoneLogin,
          AppRoutes.emailLogin,
          AppRoutes.registerPharmacist,
          AppRoutes.registerIntern,
          AppRoutes.registerPharmacyOwner,
          AppRoutes.registerLegalConsultant,
          AppRoutes.otpVerification,
        ];
        if (location.startsWith('/verification')) return AppRoutes.onboarding;
        if (incompleteAllowedRoutes.contains(location)) {
          return null;
        }
        return AppRoutes.onboarding;

      case RegistrationStatus.complete:
        const authAndOnboardingRoutes = [
          AppRoutes.splash,
          AppRoutes.onboarding,
          AppRoutes.phoneLogin,
          AppRoutes.emailLogin,
          AppRoutes.otpVerification,
          AppRoutes.registerPharmacist,
          AppRoutes.registerIntern,
          AppRoutes.registerPharmacyOwner,
          AppRoutes.registerLegalConsultant,
          AppRoutes.roleResolutionError,
        ];
        if (authAndOnboardingRoutes.contains(location)) {
          return AppConfig.isAdminApp ? AppRoutes.adminQueue : AppRoutes.home;
        }
        if (AppConfig.isAdminApp && location == AppRoutes.home) {
          return AppRoutes.adminQueue;
        }
        return null;
    }
  }

  return null;
}
