import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/features/notifications/domain/entities/notification_entities.dart';

String notificationTitle(AppLocalizations l10n, String eventType) =>
    switch (eventType) {
      NotificationEventTypes.newApplication =>
        l10n.notificationNewApplicationTitle,
      NotificationEventTypes.applicationStatusChanged =>
        l10n.notificationApplicationStatusTitle,
      NotificationEventTypes.practitionerVerificationDecided =>
        l10n.notificationPractitionerVerificationTitle,
      NotificationEventTypes.pharmacyVerificationDecided =>
        l10n.notificationPharmacyVerificationTitle,
      NotificationEventTypes.urgentRequestNew ||
      NotificationEventTypes.urgentResponseChosen ||
      NotificationEventTypes.urgentResponseNotChosen ||
      NotificationEventTypes.urgentRequestCancelled => l10n.urgentTitle,
      NotificationEventTypes.urgentPaymentConfirmed ||
      NotificationEventTypes.urgentResponseReceived ||
      NotificationEventTypes.urgentRequestExpired => l10n.urgentOwnerTitle,
      NotificationEventTypes.legalRequestNew ||
      NotificationEventTypes.legalDirectInquiry =>
        l10n.notificationLegalRequestTitle,
      NotificationEventTypes.legalProposalChosen ||
      NotificationEventTypes.legalProposalNotChosen ||
      NotificationEventTypes.legalRequestCancelled =>
        l10n.notificationLegalProposalTitle,
      NotificationEventTypes.legalReviewReceived =>
        l10n.notificationLegalReviewTitle,
      NotificationEventTypes.legalRequestCompleted =>
        l10n.legalOwnerReviewTitle,
      NotificationEventTypes.careerConsultationCompleted => l10n.careerRate,
      NotificationEventTypes.consultantVerificationDecided =>
        l10n.notificationConsultantVerificationTitle,
      _ => l10n.notificationsTitle,
    };

String notificationBody(
  AppLocalizations l10n,
  String eventType,
) => switch (eventType) {
  NotificationEventTypes.newApplication => l10n.notificationNewApplicationBody,
  NotificationEventTypes.applicationStatusChanged =>
    l10n.notificationApplicationStatusBody,
  NotificationEventTypes.practitionerVerificationDecided =>
    l10n.notificationPractitionerVerificationBody,
  NotificationEventTypes.pharmacyVerificationDecided =>
    l10n.notificationPharmacyVerificationBody,
  NotificationEventTypes.urgentRequestNew ||
  NotificationEventTypes.urgentPaymentConfirmed ||
  NotificationEventTypes.urgentResponseReceived ||
  NotificationEventTypes.urgentResponseChosen ||
  NotificationEventTypes.urgentResponseNotChosen ||
  NotificationEventTypes.urgentRequestCancelled ||
  NotificationEventTypes.urgentRequestExpired => l10n.notificationGenericBody,
  NotificationEventTypes.legalRequestNew ||
  NotificationEventTypes.legalDirectInquiry ||
  NotificationEventTypes.legalProposalReceived ||
  NotificationEventTypes.legalProposalChosen ||
  NotificationEventTypes.legalProposalNotChosen ||
  NotificationEventTypes.legalRequestCancelled ||
  NotificationEventTypes.legalRequestExpired ||
  NotificationEventTypes.legalReviewReceived ||
  NotificationEventTypes.consultantVerificationDecided =>
    l10n.notificationLegalGenericBody,
  NotificationEventTypes.legalRequestCompleted => l10n.careerRatePrompt,
  NotificationEventTypes.careerConsultationCompleted => l10n.careerRatePrompt,
  _ => l10n.notificationGenericBody,
};

String notificationErrorMessage(AppLocalizations l10n, String? code) =>
    code == 'offline'
    ? l10n.notificationsOfflineBody
    : l10n.notificationsErrorBody;
