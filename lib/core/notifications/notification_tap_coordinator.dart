import 'package:go_router/go_router.dart';
import 'package:flutter/foundation.dart';
import 'package:medarkan/core/router/app_routes.dart';
import 'package:medarkan/features/notifications/domain/entities/notification_action.dart';
import 'package:medarkan/features/notifications/domain/entities/notification_entities.dart';
import 'package:medarkan/features/notifications/domain/services/notification_payload_parser.dart';

class NotificationTapCoordinator {
  static final ValueNotifier<int> verificationStatusChangedTick =
      ValueNotifier<int>(0);
  GoRouter? _router;
  bool _navigationReady = false;
  Map<String, String?>? _pendingPayload;
  final Set<String> _handledIds = <String>{};
  bool _isInboxActive = false;

  bool get isInboxActive => _isInboxActive;

  void setInboxActive(bool active) {
    _isInboxActive = active;
  }

  void attachRouter(GoRouter router, {bool navigationReady = true}) {
    _router = router;
    _navigationReady = navigationReady;
    if (navigationReady) _drainPending();
  }

  void setNavigationReady(bool ready) {
    _navigationReady = ready;
    if (ready) _drainPending();
  }

  void clearPending() => _pendingPayload = null;

  void _drainPending() {
    final pending = _pendingPayload;
    _pendingPayload = null;
    if (pending != null) handlePayload(pending);
  }

  void detachRouter(GoRouter router) {
    if (identical(_router, router)) _router = null;
  }

  String? resolveDestination(Map<String, String?>? payload) {
    final action = NotificationPayloadParser.parse(payload);
    if (action == null) return null;
    return _destination(action);
  }

  void handlePayload(Map<String, String?>? payload, {bool force = false}) {
    final router = _router;
    if (router == null || !_navigationReady) {
      _pendingPayload = payload;
      return;
    }
    final action = NotificationPayloadParser.parse(payload);
    if (!force && action != null && !_handledIds.add(action.notificationId)) {
      return;
    }
    if (_handledIds.length > 100) _handledIds.remove(_handledIds.first);

    final destination = action != null ? _destination(action) : null;
    if (action != null &&
        (action.eventType ==
                NotificationEventTypes.practitionerVerificationDecided ||
            action.eventType ==
                NotificationEventTypes.consultantVerificationDecided) &&
        action.data['status'] == 'approved') {
      verificationStatusChangedTick.value++;
    }
    final isAlreadyAtInbox = _isInboxActive || _isCurrentRouteInbox(router);

    if (destination == null || destination == AppRoutes.notifications) {
      if (!isAlreadyAtInbox) {
        router.push(AppRoutes.notifications);
      }
      return;
    }

    if (!isAlreadyAtInbox) {
      router.push(AppRoutes.notifications);
    }

    router.push(destination);
  }

  bool _isCurrentRouteInbox(GoRouter router) {
    try {
      final currentLoc = router.routerDelegate.currentConfiguration.uri
          .toString();
      return currentLoc.startsWith(AppRoutes.notifications);
    } catch (_) {
      return false;
    }
  }

  static String? _destination(
    NotificationAction action,
  ) => switch (action.eventType) {
    NotificationEventTypes.newApplication =>
      action.data['job_id'] != null
          ? AppRoutes.ownerApplicationsLocation(action.data['job_id']!)
          : null,
    NotificationEventTypes.applicationStatusChanged => AppRoutes.myApplications,
    NotificationEventTypes.practitionerVerificationDecided => AppRoutes.home,
    NotificationEventTypes.pharmacyVerificationDecided =>
      action.data['pharmacy_id'] != null
          ? AppRoutes.pharmacyDetailsLocation(action.data['pharmacy_id']!)
          : null,
    NotificationEventTypes.consultantVerificationDecided => AppRoutes.home,
    NotificationEventTypes.legalRequestNew ||
    NotificationEventTypes.legalDirectInquiry =>
      action.data['request_id'] != null
          ? AppRoutes.legalRequestLocation(action.data['request_id']!)
          : null,
    NotificationEventTypes.legalProposalChosen =>
      action.data['request_id'] != null
          ? AppRoutes.legalMatchLocation(action.data['request_id']!)
          : null,
    NotificationEventTypes.legalProposalReceived ||
    NotificationEventTypes.legalRequestExpired =>
      action.data['request_id'] != null
          ? AppRoutes.legalOwnerRequestLocation(action.data['request_id']!)
          : null,
    NotificationEventTypes.legalProposalNotChosen ||
    NotificationEventTypes.legalRequestCancelled => AppRoutes.legalProposals,
    NotificationEventTypes.legalReviewReceived => AppRoutes.consultantProfile,
    NotificationEventTypes.legalRequestCompleted =>
      action.data['request_id'] != null
          ? AppRoutes.legalOwnerReviewLocation(action.data['request_id']!)
          : null,
    NotificationEventTypes.careerConsultationCompleted =>
      '${AppRoutes.careerConsultations}?rate=${action.entityId}',
    NotificationEventTypes.urgentRequestNew ||
    NotificationEventTypes.urgentResponseChosen ||
    NotificationEventTypes.urgentResponseNotChosen ||
    NotificationEventTypes.urgentRequestCancelled => AppRoutes.urgentRequests,
    NotificationEventTypes.urgentResponseReceived =>
      action.data['request_id'] != null
          ? AppRoutes.urgentOwnerApplicantsLocation(action.data['request_id']!)
          : null,
    NotificationEventTypes.urgentPaymentConfirmed ||
    NotificationEventTypes.urgentRequestExpired => AppRoutes.urgentOwner,
    _ => null,
  };
}
