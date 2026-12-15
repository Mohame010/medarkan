import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:medarkan/core/notifications/notification_tap_coordinator.dart';
import 'package:medarkan/core/router/app_routes.dart';
import 'package:mocktail/mocktail.dart';

class _MockGoRouter extends Mock implements GoRouter {}

void main() {
  const notificationId = '11111111-1111-4111-8111-111111111111';
  const entityId = '22222222-2222-4222-8222-222222222222';
  const jobId = '33333333-3333-4333-8333-333333333333';
  const requestId = '44444444-4444-4444-8444-444444444444';

  Map<String, String?> newApplicationPayload() => const {
    'notification_id': notificationId,
    'event_type': 'new_application',
    'entity_id': entityId,
    'job_id': jobId,
  };

  test('routes a validated foreground action once with inbox backstack', () {
    final router = _MockGoRouter();
    when(() => router.push<Object?>(any())).thenAnswer((_) async => null);
    final coordinator = NotificationTapCoordinator()..attachRouter(router);

    coordinator
      ..handlePayload(newApplicationPayload())
      ..handlePayload(newApplicationPayload());

    verify(() => router.push<Object?>(AppRoutes.notifications)).called(1);
    verify(
      () => router.push<Object?>(AppRoutes.ownerApplicationsLocation(jobId)),
    ).called(1);
  });

  test('does not duplicate inbox screen when inbox is already active', () {
    final router = _MockGoRouter();
    when(() => router.push<Object?>(any())).thenAnswer((_) async => null);
    final coordinator = NotificationTapCoordinator()
      ..attachRouter(router)
      ..setInboxActive(true);

    coordinator.handlePayload(newApplicationPayload());

    verifyNever(() => router.push<Object?>(AppRoutes.notifications));
    verify(
      () => router.push<Object?>(AppRoutes.ownerApplicationsLocation(jobId)),
    ).called(1);
  });

  test('queues a cold-start action until a router is attached', () {
    final router = _MockGoRouter();
    when(() => router.push<Object?>(any())).thenAnswer((_) async => null);
    final coordinator = NotificationTapCoordinator()
      ..handlePayload(newApplicationPayload());

    verifyNever(() => router.push<Object?>(any()));
    coordinator.attachRouter(router);

    verify(
      () => router.push<Object?>(AppRoutes.ownerApplicationsLocation(jobId)),
    ).called(1);
  });

  test('keeps a cold-start action until authentication is ready', () {
    final router = _MockGoRouter();
    when(() => router.push<Object?>(any())).thenAnswer((_) async => null);
    final coordinator = NotificationTapCoordinator()
      ..handlePayload(newApplicationPayload())
      ..attachRouter(router, navigationReady: false);

    verifyNever(() => router.push<Object?>(any()));
    coordinator.setNavigationReady(true);

    verify(
      () => router.push<Object?>(AppRoutes.ownerApplicationsLocation(jobId)),
    ).called(1);
  });

  test('can discard a pending action when the session is unauthenticated', () {
    final router = _MockGoRouter();
    when(() => router.push<Object?>(any())).thenAnswer((_) async => null);
    NotificationTapCoordinator()
      ..handlePayload(newApplicationPayload())
      ..attachRouter(router, navigationReady: false)
      ..clearPending()
      ..setNavigationReady(true);

    verifyNever(() => router.push<Object?>(any()));
  });

  test('invalid and imprecise actions fall back to inbox when not active', () {
    final router = _MockGoRouter();
    when(() => router.push<Object?>(any())).thenAnswer((_) async => null);
    final coordinator = NotificationTapCoordinator()..attachRouter(router);

    coordinator.handlePayload({'event_type': 'unknown'});
    coordinator.handlePayload(const {
      'notification_id': notificationId,
      'event_type': 'application_status_changed',
      'entity_id': entityId,
      'job_id': jobId,
      'status': 'hired',
    });

    verify(() => router.push<Object?>(AppRoutes.notifications)).called(2);
  });

  test('invalid and imprecise actions do not push when inbox is active', () {
    final router = _MockGoRouter();
    when(() => router.push<Object?>(any())).thenAnswer((_) async => null);
    final coordinator = NotificationTapCoordinator()
      ..attachRouter(router)
      ..setInboxActive(true);

    coordinator.handlePayload({'event_type': 'unknown'});
    coordinator.handlePayload(const {
      'notification_id': notificationId,
      'event_type': 'application_status_changed',
      'entity_id': entityId,
      'job_id': jobId,
      'status': 'hired',
    });

    verifyNever(() => router.push<Object?>(any()));
  });

  test('resolveDestination returns destination or null', () {
    final coordinator = NotificationTapCoordinator();

    expect(
      coordinator.resolveDestination(newApplicationPayload()),
      AppRoutes.ownerApplicationsLocation(jobId),
    );
    expect(
      coordinator.resolveDestination(const {
        'notification_id': notificationId,
        'event_type': 'application_status_changed',
        'entity_id': entityId,
        'job_id': jobId,
        'status': 'hired',
      }),
      isNull,
    );
    expect(coordinator.resolveDestination(null), isNull);
  });

  test('routes urgent owner and pharmacist events safely', () {
    final router = _MockGoRouter();
    when(() => router.push<Object?>(any())).thenAnswer((_) async => null);
    final coordinator = NotificationTapCoordinator()..attachRouter(router);

    coordinator.handlePayload(const {
      'notification_id': notificationId,
      'event_type': 'urgent_request_new',
      'entity_id': requestId,
      'request_id': requestId,
    });
    verify(() => router.push<Object?>(AppRoutes.urgentRequests)).called(1);

    coordinator.handlePayload(const {
      'notification_id': '55555555-5555-4555-8555-555555555555',
      'event_type': 'urgent_response_received',
      'entity_id': requestId,
      'request_id': requestId,
    });
    verify(
      () => router.push<Object?>(
        AppRoutes.urgentOwnerApplicantsLocation(requestId),
      ),
    ).called(1);
  });
}
