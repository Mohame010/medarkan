import 'package:equatable/equatable.dart';

abstract final class NotificationEventTypes {
  static const newApplication = 'new_application';
  static const applicationStatusChanged = 'application_status_changed';
  static const practitionerVerificationDecided =
      'practitioner_verification_decided';
  static const pharmacyVerificationDecided = 'pharmacy_verification_decided';
  static const urgentRequestNew = 'urgent_request_new';
  static const urgentPaymentConfirmed = 'urgent_payment_confirmed';
  static const urgentResponseReceived = 'urgent_response_received';
  static const urgentResponseChosen = 'urgent_response_chosen';
  static const urgentResponseNotChosen = 'urgent_response_not_chosen';
  static const urgentRequestCancelled = 'urgent_request_cancelled';
  static const urgentRequestExpired = 'urgent_request_expired';
  static const legalRequestNew = 'legal_request_new';
  static const legalDirectInquiry = 'legal_direct_inquiry';
  static const legalProposalReceived = 'legal_proposal_received';
  static const legalProposalChosen = 'legal_proposal_chosen';
  static const legalProposalNotChosen = 'legal_proposal_not_chosen';
  static const legalRequestCancelled = 'legal_request_cancelled';
  static const legalRequestExpired = 'legal_request_expired';
  static const legalReviewReceived = 'legal_review_received';
  static const legalRequestCompleted = 'legal_request_completed';
  static const careerConsultationCompleted = 'career_consultation_completed';
  static const consultantVerificationDecided =
      'consultant_verification_decided';

  static const values = {
    newApplication,
    applicationStatusChanged,
    practitionerVerificationDecided,
    pharmacyVerificationDecided,
    urgentRequestNew,
    urgentPaymentConfirmed,
    urgentResponseReceived,
    urgentResponseChosen,
    urgentResponseNotChosen,
    urgentRequestCancelled,
    urgentRequestExpired,
    legalRequestNew,
    legalDirectInquiry,
    legalProposalReceived,
    legalProposalChosen,
    legalProposalNotChosen,
    legalRequestCancelled,
    legalRequestExpired,
    legalReviewReceived,
    legalRequestCompleted,
    careerConsultationCompleted,
    consultantVerificationDecided,
  };
}

final class NotificationCursor extends Equatable {
  const NotificationCursor({required this.createdAtRaw, required this.id});

  final String createdAtRaw;
  final String id;

  @override
  List<Object?> get props => [createdAtRaw, id];
}

final class AppNotification extends Equatable {
  const AppNotification({
    required this.id,
    required this.eventType,
    required this.entityId,
    required this.data,
    required this.createdAtRaw,
    required this.createdAt,
    this.readAt,
  });

  final String id;
  final String eventType;
  final String entityId;
  final Map<String, String> data;
  final String createdAtRaw;
  final DateTime createdAt;
  final DateTime? readAt;

  bool get isRead => readAt != null;

  AppNotification copyWith({DateTime? Function()? readAt}) => AppNotification(
    id: id,
    eventType: eventType,
    entityId: entityId,
    data: data,
    createdAtRaw: createdAtRaw,
    createdAt: createdAt,
    readAt: readAt == null ? this.readAt : readAt(),
  );

  @override
  List<Object?> get props => [
    id,
    eventType,
    entityId,
    data,
    createdAtRaw,
    createdAt,
    readAt,
  ];
}

final class NotificationPage extends Equatable {
  const NotificationPage({required this.items, required this.nextCursor});

  final List<AppNotification> items;
  final NotificationCursor? nextCursor;

  @override
  List<Object?> get props => [items, nextCursor];
}

final class NotificationPreferences extends Equatable {
  const NotificationPreferences({
    required this.pushEnabled,
    required this.newApplicationPush,
    required this.applicationStatusPush,
    required this.verificationPush,
    required this.urgentRequestsPush,
    required this.legalRequestsPush,
    required this.legalUpdatesPush,
  });

  const NotificationPreferences.enabled()
    : pushEnabled = true,
      newApplicationPush = true,
      applicationStatusPush = true,
      verificationPush = true,
      urgentRequestsPush = true,
      legalRequestsPush = true,
      legalUpdatesPush = true;

  final bool pushEnabled;
  final bool newApplicationPush;
  final bool applicationStatusPush;
  final bool verificationPush;
  final bool urgentRequestsPush;
  final bool legalRequestsPush;
  final bool legalUpdatesPush;

  NotificationPreferences copyWith({
    bool? pushEnabled,
    bool? newApplicationPush,
    bool? applicationStatusPush,
    bool? verificationPush,
    bool? urgentRequestsPush,
    bool? legalRequestsPush,
    bool? legalUpdatesPush,
  }) => NotificationPreferences(
    pushEnabled: pushEnabled ?? this.pushEnabled,
    newApplicationPush: newApplicationPush ?? this.newApplicationPush,
    applicationStatusPush: applicationStatusPush ?? this.applicationStatusPush,
    verificationPush: verificationPush ?? this.verificationPush,
    urgentRequestsPush: urgentRequestsPush ?? this.urgentRequestsPush,
    legalRequestsPush: legalRequestsPush ?? this.legalRequestsPush,
    legalUpdatesPush: legalUpdatesPush ?? this.legalUpdatesPush,
  );

  @override
  List<Object?> get props => [
    pushEnabled,
    newApplicationPush,
    applicationStatusPush,
    verificationPush,
    urgentRequestsPush,
    legalRequestsPush,
    legalUpdatesPush,
  ];
}

enum NotificationPermissionState { allowed, denied }
