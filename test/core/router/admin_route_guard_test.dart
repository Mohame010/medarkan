import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/router/admin_route_guard.dart';
import 'package:medarkan/core/router/app_routes.dart';

void main() {
  group('adminRouteRedirect', () {
    test('redirects non-admin to home', () {
      expect(
        adminRouteRedirect(
          isAdmin: false,
          isAal2: false,
          location: AppRoutes.adminQueue,
        ),
        AppRoutes.home,
      );
    });

    test('redirects aal1 admin to MFA', () {
      expect(
        adminRouteRedirect(
          isAdmin: true,
          isAal2: false,
          location: AppRoutes.adminQueue,
        ),
        AppRoutes.adminMfa,
      );
    });

    test('allows aal2 admin review route', () {
      expect(
        adminRouteRedirect(
          isAdmin: true,
          isAal2: true,
          location: '/admin/review/550e8400-e29b-41d4-a716-446655440000',
        ),
        isNull,
      );
    });
  });

  test(
    'UUID validation accepts canonical UUID and rejects arbitrary input',
    () {
      expect(isValidUuid('550e8400-e29b-41d4-a716-446655440000'), isTrue);
      expect(isValidUuid('not-a-request-id'), isFalse);
    },
  );
}
