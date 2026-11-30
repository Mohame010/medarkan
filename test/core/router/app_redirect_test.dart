import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/router/app_redirect.dart';
import 'package:medarkan/core/router/app_routes.dart';
import 'package:medarkan/features/auth/domain/entities/auth_user.dart';
import 'package:medarkan/features/auth/presentation/cubit/auth_state.dart';

void main() {
  group('appRedirect', () {
    const testUser = AuthUser(id: 'test-user-id', phone: '+201012345678');

    test('redirects to /splash when authState is AuthInitial', () {
      const state = AuthInitial();
      expect(
        appRedirect(authState: state, location: AppRoutes.onboarding),
        AppRoutes.splash,
      );
      expect(appRedirect(authState: state, location: AppRoutes.splash), isNull);
    });

    test('allows auth and registration routes when unauthenticated', () {
      const state = Unauthenticated();
      expect(
        appRedirect(authState: state, location: AppRoutes.onboarding),
        isNull,
      );
      expect(
        appRedirect(authState: state, location: AppRoutes.phoneLogin),
        isNull,
      );
      expect(
        appRedirect(authState: state, location: AppRoutes.emailLogin),
        isNull,
      );
      expect(
        appRedirect(authState: state, location: AppRoutes.otpVerification),
        isNull,
      );
      expect(
        appRedirect(authState: state, location: AppRoutes.registerPharmacist),
        isNull,
      );
      expect(
        appRedirect(authState: state, location: AppRoutes.registerIntern),
        isNull,
      );
      expect(
        appRedirect(
          authState: state,
          location: AppRoutes.registerPharmacyOwner,
        ),
        isNull,
      );
    });

    test('redirects protected routes to /onboarding when unauthenticated', () {
      const state = Unauthenticated();
      expect(
        appRedirect(authState: state, location: AppRoutes.home),
        AppRoutes.onboarding,
      );
      expect(
        appRedirect(authState: state, location: AppRoutes.splash),
        AppRoutes.onboarding,
      );
    });

    test(
      'keeps current route when registrationStatus is resolving (zero mid-submission redirect)',
      () {
        const state = Authenticated(
          user: testUser,
          registrationStatus: RegistrationStatus.resolving,
        );
        expect(
          appRedirect(authState: state, location: AppRoutes.otpVerification),
          isNull,
        );
        expect(
          appRedirect(authState: state, location: AppRoutes.registerPharmacist),
          isNull,
        );
      },
    );

    test('redirects to /error/roles when registrationStatus is error', () {
      const state = Authenticated(
        user: testUser,
        registrationStatus: RegistrationStatus.error,
      );
      expect(
        appRedirect(authState: state, location: AppRoutes.home),
        AppRoutes.roleResolutionError,
      );
      expect(
        appRedirect(authState: state, location: AppRoutes.roleResolutionError),
        isNull,
      );
    });

    test(
      'redirects to /onboarding when registrationStatus is incomplete (unless on registration flow)',
      () {
        const state = Authenticated(
          user: testUser,
          registrationStatus: RegistrationStatus.incomplete,
        );
        expect(
          appRedirect(authState: state, location: AppRoutes.home),
          AppRoutes.onboarding,
        );
        expect(
          appRedirect(authState: state, location: AppRoutes.onboarding),
          isNull,
        );
        expect(
          appRedirect(authState: state, location: AppRoutes.registerPharmacist),
          isNull,
        );
      },
    );

    test(
      'redirects auth routes to /home when authenticated with complete registration',
      () {
        const state = Authenticated(
          user: testUser,
          registrationStatus: RegistrationStatus.complete,
          roles: ['pharmacist'],
        );
        expect(
          appRedirect(authState: state, location: AppRoutes.onboarding),
          AppRoutes.home,
        );
        expect(
          appRedirect(authState: state, location: AppRoutes.phoneLogin),
          AppRoutes.home,
        );
        expect(
          appRedirect(authState: state, location: AppRoutes.splash),
          AppRoutes.home,
        );
        expect(
          appRedirect(authState: state, location: AppRoutes.registerPharmacist),
          AppRoutes.home,
        );
      },
    );

    test('allows /home when authenticated with complete registration', () {
      const state = Authenticated(
        user: testUser,
        registrationStatus: RegistrationStatus.complete,
        roles: ['pharmacist'],
      );
      expect(appRedirect(authState: state, location: AppRoutes.home), isNull);
    });
  });
}
