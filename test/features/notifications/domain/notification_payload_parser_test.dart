import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/features/notifications/domain/entities/notification_entities.dart';
import 'package:medarkan/features/notifications/domain/services/notification_payload_parser.dart';

void main() {
  const notificationId = '00000000-0000-4000-8000-000000000001';
  const entityId = '00000000-0000-4000-8000-000000000002';
  const jobId = '00000000-0000-4000-8000-000000000003';
  const pharmacyId = '00000000-0000-4000-8000-000000000004';
  const requestId = '00000000-0000-4000-8000-000000000005';

  Map<String, String?> base(String type) => {
    'notification_id': notificationId,
    'event_type': type,
    'entity_id': entityId,
  };

  test('accepts every supported event with its exact fields', () {
    expect(
      NotificationPayloadParser.parse({
        ...base(NotificationEventTypes.newApplication),
        'job_id': jobId,
      }),
      isNotNull,
    );
    for (final type in const [
      NotificationEventTypes.urgentRequestNew,
      NotificationEventTypes.urgentPaymentConfirmed,
      NotificationEventTypes.urgentResponseReceived,
      NotificationEventTypes.urgentResponseChosen,
      NotificationEventTypes.urgentResponseNotChosen,
      NotificationEventTypes.urgentRequestCancelled,
      NotificationEventTypes.urgentRequestExpired,
      NotificationEventTypes.legalRequestNew,
      NotificationEventTypes.legalDirectInquiry,
      NotificationEventTypes.legalProposalReceived,
      NotificationEventTypes.legalProposalChosen,
      NotificationEventTypes.legalProposalNotChosen,
      NotificationEventTypes.legalRequestCancelled,
      NotificationEventTypes.legalRequestExpired,
      NotificationEventTypes.legalReviewReceived,
    ]) {
      expect(
        NotificationPayloadParser.parse({
          ...base(type),
          'request_id': requestId,
        }),
        isNotNull,
      );
    }
    expect(
      NotificationPayloadParser.parse({
        ...base(NotificationEventTypes.applicationStatusChanged),
        'job_id': jobId,
        'status': 'shortlisted',
      }),
      isNotNull,
    );
    expect(
      NotificationPayloadParser.parse({
        ...base(NotificationEventTypes.consultantVerificationDecided),
        'status': 'approved',
      }),
      isNotNull,
    );
    expect(
      NotificationPayloadParser.parse({
        ...base(NotificationEventTypes.practitionerVerificationDecided),
        'status': 'approved',
      }),
      isNotNull,
    );
    expect(
      NotificationPayloadParser.parse({
        ...base(NotificationEventTypes.legalRequestCompleted),
        'request_id': requestId,
      }),
      isNotNull,
    );
    expect(
      NotificationPayloadParser.parse({
        ...base(NotificationEventTypes.pharmacyVerificationDecided),
        'pharmacy_id': pharmacyId,
        'status': 'needs_resubmission',
      }),
      isNotNull,
    );
  });

  test(
    'rejects malformed UUID, unknown event, key, status, and missing key',
    () {
      expect(
        NotificationPayloadParser.parse({
          ...base(NotificationEventTypes.newApplication),
          'job_id': 'invalid',
        }),
        isNull,
      );
      expect(
        NotificationPayloadParser.parse({
          ...base(NotificationEventTypes.legalRequestNew),
          'request_id': requestId,
          'description': 'sensitive',
        }),
        isNull,
      );
      expect(NotificationPayloadParser.parse(base('unknown')), isNull);
      expect(
        NotificationPayloadParser.parse({
          ...base(NotificationEventTypes.newApplication),
          'job_id': jobId,
          'phone': '+201000000000',
        }),
        isNull,
      );
      expect(
        NotificationPayloadParser.parse({
          ...base(NotificationEventTypes.applicationStatusChanged),
          'job_id': jobId,
          'status': 'submitted',
        }),
        isNull,
      );
      expect(
        NotificationPayloadParser.parse(
          base(NotificationEventTypes.newApplication),
        ),
        isNull,
      );
      expect(
        NotificationPayloadParser.parse({
          ...base(NotificationEventTypes.urgentRequestNew),
          'request_id': 'invalid',
        }),
        isNull,
      );
    },
  );
}
