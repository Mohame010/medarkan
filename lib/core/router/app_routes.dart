import 'package:medarkan/core/verification/verification_upload_path.dart';

bool isValidJobRouteId(String? id) => id != null && isUuid(id);

abstract final class AppRoutes {
  static const String splash = '/splash';
  static const String onboarding = '/onboarding';
  static const String phoneLogin = '/login/phone';
  static const String emailLogin = '/login/email';
  static const String otpVerification = '/login/otp';
  static const String registerPharmacist = '/register/pharmacist';
  static const String registerIntern = '/register/intern';
  static const String registerPharmacyOwner = '/register/pharmacy-owner';
  static const String registerLegalConsultant = '/register/legal-consultant';
  static const String roleResolutionError = '/error/roles';
  static const String home = '/home';
  static const String privacyPolicy = '/privacy-policy';
  static const String notifications = '/notifications';
  static const String notificationPreferences = '/notifications/preferences';
  static const String verification = '/verification';
  static const String verificationDetails = '/verification/details';
  static const String verificationCode = '/verification/code';
  static const String verificationCapture = '/verification/capture';
  static const String verificationStatus = '/verification/status';
  static const String consultantVerification = '/consultant-verification';
  static const String legalRequests = '/legal/requests';
  static const String legalDirectInquiries = '/legal/direct';
  static const String legalRequest = '/legal/requests/:requestId';
  static const String legalProposals = '/legal/proposals';
  static const String legalMatch = '/legal/match/:requestId';
  static const String consultantProfile = '/legal/profile';
  static const String legalOwnerRequests = '/legal/owner/requests';
  static const String legalOwnerCreate = '/legal/owner/new';
  static const String legalOwnerRequest = '/legal/owner/requests/:requestId';
  static const String legalOwnerReview =
      '/legal/owner/requests/:requestId/review';
  static const String legalDirectory = '/legal/directory';
  static const String legalDirectoryConsultant =
      '/legal/directory/:consultantId';
  static String legalOwnerRequestLocation(String id) =>
      '/legal/owner/requests/$id';
  static String legalOwnerReviewLocation(String id) =>
      '/legal/owner/requests/$id/review';
  static String legalDirectoryConsultantLocation(String id) =>
      '/legal/directory/$id';
  static String legalRequestLocation(String id) => '/legal/requests/$id';
  static String legalMatchLocation(String id) => '/legal/match/$id';
  static const String pharmacies = '/pharmacies';
  static const String pharmacyAdd = '/pharmacies/add';
  static const String pharmacyDetails = '/pharmacies/:pharmacyId';
  static const String pharmacyEdit = '/pharmacies/:pharmacyId/edit';
  static const String pharmacyLocation = '/pharmacies/:pharmacyId/location';
  static const String pharmacyVerification =
      '/pharmacies/:pharmacyId/verification';
  static String pharmacyDetailsLocation(String id) => '/pharmacies/$id';
  static String pharmacyEditLocation(String id) => '/pharmacies/$id/edit';
  static String pharmacyLocationLocation(String id) =>
      '/pharmacies/$id/location';
  static String pharmacyVerificationLocation(String id) =>
      '/pharmacies/$id/verification';
  static const String jobs = '/jobs';
  static const String jobCreate = '/jobs/new';
  static const String jobDetails = '/jobs/:jobId';
  static const String jobEdit = '/jobs/:jobId/edit';
  static String jobCreateLocation([String? pharmacyId]) => pharmacyId == null
      ? jobCreate
      : '$jobCreate?pharmacyId=${Uri.encodeQueryComponent(pharmacyId)}';
  static String jobsLocation([String? pharmacyId]) => pharmacyId == null
      ? jobs
      : '$jobs?pharmacyId=${Uri.encodeQueryComponent(pharmacyId)}';
  static String jobDetailsLocation(String id) => '/jobs/$id';
  static String jobEditLocation(String id) => '/jobs/$id/edit';
  static const String ownerApplications = '/jobs/:jobId/applications';
  static const String ownerApplicationsFeed = '/owner-applications';
  static String ownerApplicationsLocation(String id) =>
      '/jobs/$id/applications';
  static const String seekerJobs = '/browse-jobs';
  static const String seekerJobDetails = '/browse-jobs/:jobId';
  static String seekerJobDetailsLocation(String id) => '/browse-jobs/$id';
  static const String myApplications = '/applications';
  static const String plans = '/plans';
  static const String careerConsultations = '/career-consultations';
  static const String adminCareerConsultations = '/admin/career-consultations';
  static const String savedJobs = '/saved-jobs';
  static const String urgentRequests = '/urgent-requests';
  static const String urgentOwner = '/urgent-owner';
  static const String urgentOwnerApplicants =
      '/urgent-owner/:requestId/applicants';
  static String urgentOwnerApplicantsLocation(String id) =>
      '/urgent-owner/$id/applicants';
  static const String urgentResponses = '/urgent-responses';
  static const String adminMfa = '/admin/mfa';
  static const String adminQueue = '/admin/queue';
  static const String adminReview = '/admin/review/:requestId';
  static const String adminPharmacyReview = '/admin/pharmacy-review/:requestId';
  static const String adminConsultantReview =
      '/admin/consultant-review/:requestId';
  static const String adminUrgentPayments = '/admin/urgent-payments';
  static const String adminLegalConsultations = '/admin/legal-consultations';
  static String adminReviewLocation(String requestId) =>
      '/admin/review/$requestId';
  static String adminPharmacyReviewLocation(String requestId) =>
      '/admin/pharmacy-review/$requestId';
  static String adminConsultantReviewLocation(String requestId) =>
      '/admin/consultant-review/$requestId';
  static const String initial = splash;
}
