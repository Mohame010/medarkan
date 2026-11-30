import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/router/app_routes.dart';

void main() {
  test('owner job routes accept only UUID job ids', () {
    expect(isValidJobRouteId('00000000-0000-4000-8000-000000000001'), isTrue);
    expect(isValidJobRouteId(null), isFalse);
    expect(isValidJobRouteId('not-a-uuid'), isFalse);
    expect(AppRoutes.jobDetailsLocation('id'), '/jobs/id');
    expect(AppRoutes.jobEditLocation('id'), '/jobs/id/edit');
    expect(AppRoutes.ownerApplicationsLocation('id'), '/jobs/id/applications');
  });

  test('seeker job routes keep ids as the only path data', () {
    expect(AppRoutes.seekerJobs, '/browse-jobs');
    expect(
      AppRoutes.seekerJobDetailsLocation(
        '00000000-0000-4000-8000-000000000001',
      ),
      '/browse-jobs/00000000-0000-4000-8000-000000000001',
    );
    expect(isValidJobRouteId('not-a-uuid'), isFalse);
    expect(AppRoutes.myApplications, '/applications');
    expect(AppRoutes.savedJobs, '/saved-jobs');
  });
}
