import 'package:medarkan/core/verification/verification_upload_path.dart';
import 'package:medarkan/features/notifications/domain/entities/notification_action.dart';
import 'package:medarkan/features/notifications/domain/entities/notification_entities.dart';

abstract final class NotificationPayloadParser {
  static const _applicationStatuses = {'shortlisted', 'rejected', 'hired'};
  static const _verificationStatuses = {
    'approved',
    'rejected',
    'needs_resubmission',
  };

  static NotificationAction? parse(Map<String, String?>? payload) {
    if (payload == null) return null;
    final eventType = payload['event_type'];
    if (eventType == null ||
        !NotificationEventTypes.values.contains(eventType)) {
      return null;
    }
    final allowed = switch (eventType) {
      NotificationEventTypes.newApplication => {
        'notification_id',
        'event_type',
        'entity_id',
        'job_id',
      },
      NotificationEventTypes.applicationStatusChanged => {
        'notification_id',
        'event_type',
        'entity_id',
        'job_id',
        'status',
      },
      NotificationEventTypes.practitionerVerificationDecided => {
        'notification_id',
        'event_type',
        'entity_id',
        'status',
      },
      NotificationEventTypes.pharmacyVerificationDecided => {
        'notification_id',
        'event_type',
        'entity_id',
        'pharmacy_id',
        'status',
      },
      NotificationEventTypes.consultantVerificationDecided => {
        'notification_id',
        'event_type',
        'entity_id',
        'status',
      },
      NotificationEventTypes.urgentRequestNew ||
      NotificationEventTypes.urgentPaymentConfirmed ||
      NotificationEventTypes.urgentResponseReceived ||
      NotificationEventTypes.urgentResponseChosen ||
      NotificationEventTypes.urgentResponseNotChosen ||
      NotificationEventTypes.urgentRequestCancelled ||
      NotificationEventTypes.urgentRequestExpired => {
        'notification_id',
        'event_type',
        'entity_id',
        'request_id',
      },
      NotificationEventTypes.legalRequestNew ||
      NotificationEventTypes.legalDirectInquiry ||
      NotificationEventTypes.legalProposalReceived ||
      NotificationEventTypes.legalProposalChosen ||
      NotificationEventTypes.legalProposalNotChosen ||
      NotificationEventTypes.legalRequestCancelled ||
      NotificationEventTypes.legalRequestExpired ||
      NotificationEventTypes.legalReviewReceived ||
      NotificationEventTypes.legalRequestCompleted => {
        'notification_id',
        'event_type',
        'entity_id',
        'request_id',
      },
      NotificationEventTypes.careerConsultationCompleted => {
        'notification_id',
        'event_type',
        'entity_id',
      },
      _ => const <String>{},
    };
    if (payload.keys.any((key) => !allowed.contains(key))) return null;
    if (!payload.keys.toSet().containsAll(allowed)) return null;
    if (payload.values.any((value) => value == null || value.isEmpty)) {
      return null;
    }
    final notificationId = payload['notification_id']!;
    final entityId = payload['entity_id']!;
    if (!isUuid(notificationId) || !isUuid(entityId)) return null;
    final jobId = payload['job_id'];
    final pharmacyId = payload['pharmacy_id'];
    final requestId = payload['request_id'];
    if (jobId != null && !isUuid(jobId)) return null;
    if (pharmacyId != null && !isUuid(pharmacyId)) return null;
    if (requestId != null && !isUuid(requestId)) return null;
    final status = payload['status'];
    if (eventType == NotificationEventTypes.applicationStatusChanged &&
        !_applicationStatuses.contains(status)) {
      return null;
    }
    if ((eventType == NotificationEventTypes.practitionerVerificationDecided ||
            eventType == NotificationEventTypes.pharmacyVerificationDecided ||
            eventType ==
                NotificationEventTypes.consultantVerificationDecided) &&
        !_verificationStatuses.contains(status)) {
      return null;
    }
    return NotificationAction(
      notificationId: notificationId,
      eventType: eventType,
      entityId: entityId,
      data: {
        for (final entry in payload.entries)
          if (!const {
            'notification_id',
            'event_type',
            'entity_id',
          }.contains(entry.key))
            entry.key: entry.value!,
      },
    );
  }
}
