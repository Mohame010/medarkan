import 'package:medarkan/core/router/app_routes.dart';

String? adminRouteRedirect({
  required bool isAdmin,
  required bool isAal2,
  required String location,
}) {
  if (!isAdmin) return AppRoutes.home;
  if (!isAal2) {
    return location == AppRoutes.adminMfa ? null : AppRoutes.adminMfa;
  }
  return location == AppRoutes.adminMfa ? AppRoutes.adminQueue : null;
}

bool isValidUuid(String value) => RegExp(
  r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-5][0-9a-fA-F]{3}-[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}$',
).hasMatch(value);
