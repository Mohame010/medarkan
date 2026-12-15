// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'MedArkan';

  @override
  String get chooseRoleTitle => 'Choose your role to get started';

  @override
  String get chooseRoleRequiredBadge => 'Required';

  @override
  String get chooseRoleSubtitle =>
      'Select your professional role to start using MedArkan platform';

  @override
  String get rolePharmacistBadge => 'Verified by Pharmacists Syndicate';

  @override
  String get rolePharmacistTitle => 'Licensed Pharmacist';

  @override
  String get rolePharmacistSubtitle =>
      'Seeking pharmacy management and official assignment';

  @override
  String get rolePharmacistDesc =>
      'Browse professionally approved management opportunities, verify your practice license, and conclude official contracts protecting your rights.';

  @override
  String get rolePharmacistTagSyndicate => 'Active Syndicate Record';

  @override
  String get rolePharmacistTagInsurance => 'Liability Insurance';

  @override
  String get rolePharmacistTagContract => 'Automated Employment Contract';

  @override
  String get rolePharmacyOwnerTitle => 'Pharmacy Owner';

  @override
  String get rolePharmacyOwnerSubtitle =>
      'Looking for a responsible pharmacy manager';

  @override
  String get rolePharmacyOwnerDesc =>
      'Hire certified pharmacists for pharmacy management, professional presence, and operational compliance safely and quickly.';

  @override
  String get rolePharmacyOwnerTagInspection => 'Availability Verification';

  @override
  String get rolePharmacyOwnerTagAvailability => 'Availability Verification';

  @override
  String get roleInternTitle => 'Trainee Pharmacist';

  @override
  String get roleInternSubtitle =>
      'Seeking accredited pharmacy internship opportunities';

  @override
  String get roleInternDesc =>
      'Gain advanced professional experience in licensed pharmacies with direct supervision and logged training hours.';

  @override
  String get roleInternTagPractical => 'Logged Practical Training';

  @override
  String get roleInternTagSupervision => 'Direct Pharmacist Supervision';

  @override
  String get roleInternTagCertificate => 'Accredited Experience Certificate';

  @override
  String get continueButton => 'Continue';

  @override
  String get pleaseSelectRole => 'Please select at least one role to continue';

  @override
  String get alreadyHaveAccount => 'I already have an account';

  @override
  String get switchLanguage => 'العربية';

  @override
  String get phoneLoginTitle => 'Sign in with phone';

  @override
  String get phoneLoginSubtitle =>
      'Enter your Egyptian mobile number and password to sign in';

  @override
  String get phoneInputLabel => 'Mobile number';

  @override
  String get phoneInputHint => '01XXXXXXXXX';

  @override
  String get sendOtpButton => 'Send verification code';

  @override
  String get useEmailInstead => 'Use email instead';

  @override
  String get usePhoneInstead => 'Use phone number instead';

  @override
  String get emailLoginTitle => 'Sign in with email';

  @override
  String get emailLoginSubtitle =>
      'Enter your email address and password to sign in';

  @override
  String get emailInputLabel => 'Email address';

  @override
  String get emailInputHint => 'name@example.com';

  @override
  String get otpVerificationTitle => 'Verification code';

  @override
  String get otpVerificationSubtitlePhone =>
      'A 6-digit verification code was sent to your number via WhatsApp';

  @override
  String get otpVerificationSubtitleEmail =>
      'Enter the 6-digit code sent to your email';

  @override
  String get registrationOtpMethodTitle => 'Where should we send the code?';

  @override
  String get registrationOtpMethodSubtitle =>
      'A 6-digit code will confirm your new account.';

  @override
  String get registrationOtpWhatsApp => 'WhatsApp';

  @override
  String get registrationOtpWhatsAppSubtitle =>
      'Send the code to your registered phone';

  @override
  String get registrationOtpEmail => 'Email';

  @override
  String get registrationOtpEmailSubtitle =>
      'Send the code to your email address';

  @override
  String get emailOptionalLabel => 'Email (optional)';

  @override
  String get emailOptionalHint => 'example@email.com';

  @override
  String get emailRequiredForOtp => 'Enter your email to receive the code';

  @override
  String get accountNotFoundCreateAccount =>
      'No account was found for this email. Try creating an account first.';

  @override
  String get errorEmailAccountNotFound =>
      'No account is registered with this email. Try creating an account first.';

  @override
  String get verifyButton => 'Verify and continue';

  @override
  String get resendCodeButton => 'Resend code';

  @override
  String resendCountdown(int seconds) {
    return 'Resend code in ${seconds}s';
  }

  @override
  String get didNotReceiveCode => 'Did not receive code? Try via email';

  @override
  String get homeTitle => 'Home';

  @override
  String signedInAs(String identity) {
    return 'Signed in as: $identity';
  }

  @override
  String get signOutButton => 'Sign out';

  @override
  String get signOutConfirmTitle => 'Sign out?';

  @override
  String get signOutConfirmMessage =>
      'Are you sure you want to sign out of your account?';

  @override
  String get retryButton => 'Retry';

  @override
  String get errorInvalidPhone =>
      'Please enter a valid Egyptian mobile number (e.g. 010XXXXXXXX)';

  @override
  String get errorInvalidEmail => 'Please enter a valid email address';

  @override
  String get errorInvalidOrExpiredOtp => 'Invalid or expired verification code';

  @override
  String get errorRateLimit =>
      'Too many requests. Please wait a minute before retrying';

  @override
  String errorOtpHourlyRateLimit(int minutes) {
    return 'Three codes were sent within one hour. Try again in $minutes minutes';
  }

  @override
  String get errorSmsSendFailed =>
      'Failed to deliver SMS. Please try signing in with email';

  @override
  String get errorEmailSendFailed =>
      'Email verification is currently unavailable. Please try your phone number';

  @override
  String get unexpectedError =>
      'An unexpected error occurred. Please try again later';

  @override
  String get networkError =>
      'Network connection error. Please check your connectivity';

  @override
  String get registerPharmacistTitle => 'Pharmacist Registration';

  @override
  String get registerInternTitle => 'Intern Registration';

  @override
  String get registerOwnerTitle => 'Pharmacy Owner Registration';

  @override
  String get fullNameLabel => 'Full name';

  @override
  String get fullNameHintPharmacist =>
      'As on the syndicate card (four-part name)';

  @override
  String get fullNameHintIntern =>
      'As on the intern card or enrollment certificate';

  @override
  String get phoneLabel => 'Mobile number';

  @override
  String get phoneHint => '01XXXXXXXXX';

  @override
  String get graduationYearLabel => 'Graduation year';

  @override
  String get graduationYearHint => 'e.g. 2022';

  @override
  String get expectedGraduationYearLabel => 'Expected graduation year';

  @override
  String get expectedGraduationYearHint => 'e.g. 2025';

  @override
  String get universityLabel => 'University';

  @override
  String get selectUniversity => 'Select university';

  @override
  String get governorateLabel => 'Governorate';

  @override
  String get selectGovernorate => 'Select governorate';

  @override
  String get pharmacyNameLabel => 'Pharmacy name';

  @override
  String get pharmacyNameHint => 'Name shown on the pharmacy license';

  @override
  String get licenseHolderNameLabel => 'License holder name';

  @override
  String get licenseHolderNameHint => 'As in the license (four-part name)';

  @override
  String get managerNameLabel => 'Manager name';

  @override
  String get managerNameHint => 'As in the license (four-part name)';

  @override
  String get licenseNumberLabel => 'License number';

  @override
  String get licenseNumberHint => 'e.g. 12345/2020';

  @override
  String get detailedAddressLabel => 'Detailed address';

  @override
  String get detailedAddressHint => 'Street, district, city';

  @override
  String get createAccountButton => 'Create account';

  @override
  String get completeRegistrationButton => 'Complete registration';

  @override
  String get searchLookupHint => 'Search...';

  @override
  String get validationNameMinWords =>
      'Name must contain at least 3 parts (as on official card)';

  @override
  String get validationPhoneInvalid =>
      'Please enter a valid Egyptian mobile number';

  @override
  String get validationYearInvalid => 'Please enter a valid year';

  @override
  String get validationRequiredField => 'This field is required';

  @override
  String get validationLicenseInvalid =>
      'License number must be 2 to 50 characters (letters, digits, / or -)';

  @override
  String get validationAddressMinLength =>
      'Address must be at least 10 characters';

  @override
  String get errorInvalidName =>
      'Name is invalid. It must be at least 3 parts and contain only letters';

  @override
  String get errorInvalidYear => 'The graduation year is invalid';

  @override
  String get errorInvalidLicense => 'The license number is invalid';

  @override
  String get errorInvalidAddress =>
      'The address must be at least 10 characters';

  @override
  String get errorInvalidRole => 'The selected role is invalid';

  @override
  String get errorInvalidPharmacyName => 'The pharmacy name is invalid';

  @override
  String get errorInvalidLicenseNumber => 'The license number is invalid';

  @override
  String get errorPhoneMismatch =>
      'The verified phone does not match the registration form';

  @override
  String get errorUnknownReference =>
      'The selected governorate or university is not recognized';

  @override
  String get errorAlreadyRegistered =>
      'This phone number is already in use. Sign in instead of creating a new account';

  @override
  String get errorAccountNotFound =>
      'No account is registered with this phone number. Create an account first';

  @override
  String get errorRegistrationFailed => 'Registration failed. Please try again';

  @override
  String get errorLoadingRolesFailed =>
      'Could not load your account status. Please retry';

  @override
  String get badgeUnverified => 'Unverified';

  @override
  String get badgePending => 'Under review';

  @override
  String get badgeVerified => 'Verified';

  @override
  String get badgeRejected => 'Rejected';

  @override
  String get badgeUnverifiedTooltip =>
      'Your identity is not yet verified. Tap to start verification';

  @override
  String get badgeUnverifiedSemantics =>
      'Account unverified, tap to start identity verification';

  @override
  String get badgePendingSemantics => 'Identity verification is under review';

  @override
  String get badgeVerifiedSemantics => 'Identity verified';

  @override
  String get badgeRejectedSemantics => 'Identity verification was rejected';

  @override
  String get verificationStubTitle => 'Verify your identity';

  @override
  String get verificationStubMessage => 'Verification starts here';

  @override
  String get verificationStubInstruction =>
      'The full identity verification flow will be available in a future update';

  @override
  String get profileLoadFailed => 'Could not load your profile. Please retry';

  @override
  String get welcomeBack => 'Welcome back';

  @override
  String helloUser(String name) {
    return 'Hello, $name';
  }

  @override
  String get lookupLoadFailed => 'Could not load the list. Tap to retry';

  @override
  String get noResultsFound => 'No results found';

  @override
  String get verificationTitle => 'Professional Identity Verification';

  @override
  String verificationStepCounter(int current, int total, String title) {
    return 'Step $current of $total: $title';
  }

  @override
  String get verificationBadgeVerified => 'Official Verification';

  @override
  String get verificationStep1Title => 'Terms & Requirements';

  @override
  String get verificationIntroCardTitle => 'Account Verification Requirements';

  @override
  String get verificationIntroSubtitle =>
      'To verify your professional identity and enable job posting and applications, please prepare the following:';

  @override
  String get verificationReqDocument =>
      'Original professional license or valid syndicate card';

  @override
  String get verificationReqSelfie =>
      'Clear selfie holding your ID and the paper with the security code';

  @override
  String get verificationReqSecurity =>
      'Encrypted review, identity files are permanently deleted after audit';

  @override
  String get verificationConsentTitle => 'Consent & Privacy Agreement';

  @override
  String get verificationConsentLabel =>
      'I consent to collecting and reviewing identity documents for professional verification under the privacy policy.';

  @override
  String get verificationPrivacyLink =>
      'Read privacy and data protection policy';

  @override
  String get verificationPrivacyDialogTitle =>
      'Privacy Policy & Data Processing';

  @override
  String get verificationPrivacyDialogContent =>
      'Verification documents are collected solely for verifying professional practice and pharmacy licenses. Files are stored securely and encrypted in private storage and are not publicly accessible. Upon making a decision, document images are permanently deleted according to data protection regulations.';

  @override
  String get verificationContinue => 'Continue';

  @override
  String get verificationNext => 'Next';

  @override
  String get verificationStep2Title => 'Identity & License Details';

  @override
  String get verificationPractitionerCardTitle => 'Practitioner Information';

  @override
  String get verificationPractitionerSubtitle => 'Registered name in system';

  @override
  String get verificationDocTypeCardTitle => 'Verification Document Type';

  @override
  String get verificationDocTypeSyndicateCard => 'Pharmacist Syndicate Card';

  @override
  String get verificationDocTypeInternCard => 'Intern Pharmacist Card';

  @override
  String get verificationDocTypeEnrollmentCert => 'Enrollment Certificate';

  @override
  String get verificationLicenseCardTitle => 'License & Registration Data';

  @override
  String get verificationRegistrationNumberLabel =>
      'Syndicate Registration Number';

  @override
  String get verificationRegistrationNumberHint =>
      'Enter registration number printed on card';

  @override
  String get verificationRegistrationNumberSublabel =>
      'Number recorded in Syndicate registry';

  @override
  String get verificationSyndicateBranchLabel => 'Syndicate Branch';

  @override
  String get verificationSyndicateBranchHint => 'Select your syndicate branch';

  @override
  String get verificationSearchBranches => 'Search syndicate branches';

  @override
  String get verificationSearchBranchesHint => 'Search by branch name';

  @override
  String get verificationNoBranchesFound => 'No syndicate branches found';

  @override
  String get verificationCardExpiryLabel => 'Card Expiry Date';

  @override
  String get verificationCardExpiryHint => 'Select expiration date';

  @override
  String get verificationExpiryYearLabel => 'Graduation or Expiry Year';

  @override
  String get verificationExpiryYearHint => 'Enter graduation year (e.g. 2026)';

  @override
  String get verificationDetailsConsentLabel =>
      'I certify that the provided data is accurate and matches official documents';

  @override
  String get verificationSubmitting => 'Saving...';

  @override
  String get verificationStep3Title => 'Security Challenge Code';

  @override
  String get verificationCodeCardTitle => 'Liveness Challenge Code';

  @override
  String get verificationCodeInstruction =>
      'Write this code clearly in large handwriting on a white paper, and hold it beside your face and ID while taking the selfie.';

  @override
  String get verificationCodeExpiryNotice => 'Code expires in:';

  @override
  String get verificationCodeExpired =>
      'The code has expired, please request a new one';

  @override
  String get verificationCodeRenewButton => 'Request New Code';

  @override
  String get verificationContinueToPhotos => 'Continue to Document Capture';

  @override
  String get verificationBackToDetails => 'Back to Details';

  @override
  String get verificationStep4Title => 'Document Photos & Upload';

  @override
  String get verificationCaptureCardTitle => 'Required Verification Documents';

  @override
  String get verificationCaptureInstruction =>
      'Ensure images are sharp, avoid glare, and make sure the security code is readable in the selfie.';

  @override
  String get verificationSlotCardFront => 'Card Front Side';

  @override
  String get verificationSlotCardFrontDesc =>
      'Clear photo of the front of the syndicate card';

  @override
  String get verificationSlotCardBack => 'Card Back Side';

  @override
  String get verificationSlotCardBackDesc =>
      'Clear photo of the back of the syndicate card';

  @override
  String get verificationSlotSelfie => 'Selfie with Code & ID';

  @override
  String get verificationSlotSelfieDesc =>
      'Hold the paper with the code and your ID next to your face';

  @override
  String get verificationSlotCertificate => 'Enrollment Certificate';

  @override
  String get verificationSlotCertificateDesc =>
      'Clear and full photo of official certificate';

  @override
  String get verificationActionCapture => 'Capture Photo';

  @override
  String get verificationCameraUnavailable =>
      'Camera unavailable. Check camera permission and try again.';

  @override
  String get verificationSelfieStartInstruction =>
      'Start with your selfie. A fresh code will be created when you open the camera, then you can photograph the remaining documents.';

  @override
  String get verificationSelfiePaperInstruction =>
      'Write this code on white paper. Hold the paper and your ID beside your face so both are clearly visible.';

  @override
  String get verificationSessionExpired => 'Verification code expired';

  @override
  String get verificationSessionExpiredDetails =>
      'Generate a new code and take the selfie again. The new session also requires uploading all documents again.';

  @override
  String get verificationUploadDenied =>
      'Upload was denied. Check your connection and sign-in, then try again. If this persists, contact support.';

  @override
  String get verificationImageTooLarge =>
      'This photo is too large. Retake it and try again.';

  @override
  String get verificationActionRetake => 'Retake Photo';

  @override
  String get verificationActionUpload => 'Upload Document';

  @override
  String get verificationSlotUploaded => 'Uploaded successfully';

  @override
  String get verificationUploadTryAgain => 'Try again';

  @override
  String get verificationSlotUploading => 'Uploading...';

  @override
  String get verificationSubmitButton => 'Submit Verification';

  @override
  String get verificationStatusTitle => 'Verification Status';

  @override
  String get verificationStatusPendingTitle => 'Under Review & Audit';

  @override
  String get verificationStatusPendingDesc =>
      'Your verification documents have been received and are currently under review to ensure license validity. Auditing usually takes up to 24 business hours.';

  @override
  String get verificationStatusRejectedTitle => 'Verification Not Approved';

  @override
  String get verificationStatusRejectedDesc =>
      'The submitted documents could not be verified or have expired. Please review your data and submit a new request.';

  @override
  String get verificationStatusResubmitTitle => 'Resubmission Required';

  @override
  String get verificationStatusResubmitDesc =>
      'Please retake some documents for better clarity according to review guidelines.';

  @override
  String get verificationStatusRestartButton => 'Start Over';

  @override
  String get verificationBackToHome => 'Back to Home';

  @override
  String get close => 'Close';

  @override
  String get adminReviewEntry => 'Admin review';

  @override
  String get adminReviewEntrySubtitle => 'Review pending identity requests';

  @override
  String get adminGateLoading => 'Checking secure access';

  @override
  String get adminGateErrorTitle => 'Secure access is unavailable';

  @override
  String get adminGateErrorBody => 'Check your connection and try again.';

  @override
  String get adminQueueTitle => 'Verification queue';

  @override
  String get adminQueuePractitionersTab => 'Practitioners';

  @override
  String get adminQueuePharmaciesTab => 'Pharmacies';

  @override
  String get adminQueueEmptyTitle => 'The queue is clear';

  @override
  String get adminQueueEmptyBody =>
      'New verification requests will appear here.';

  @override
  String get adminQueueLoadError =>
      'The review queue could not be loaded. Try again.';

  @override
  String get adminQueueLoadMoreError => 'More requests could not be loaded.';

  @override
  String get adminClaimedByOther => 'Claimed by another reviewer';

  @override
  String get adminDuplicateClaims => 'Matching number on other requests';

  @override
  String get adminNumberAlreadyVerified => 'Number already verified';

  @override
  String get adminPharmacyQueueEmptyTitle => 'No pharmacy requests';

  @override
  String get adminPharmacyQueueEmptyBody =>
      'New pharmacy verification requests will appear here.';

  @override
  String get adminPharmacyQueueLoadError =>
      'The pharmacy review queue could not be loaded. Try again.';

  @override
  String adminPharmacyQueueSecondary(String relation, String time) {
    return '$relation · $time';
  }

  @override
  String adminPharmacyDuplicateClaims(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count matching claims',
      one: '1 matching claim',
    );
    return '$_temp0';
  }

  @override
  String get adminPharmacyLicenseAlreadyVerified => 'License already verified';

  @override
  String get adminKindPharmacist => 'Pharmacist';

  @override
  String get adminKindIntern => 'Intern';

  @override
  String adminQueueSecondary(String kind, String time) {
    return '$kind · $time';
  }

  @override
  String get adminSubmittedNow => 'Submitted now';

  @override
  String adminSubmittedMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes ago',
      one: '1 minute ago',
    );
    return 'Submitted $_temp0';
  }

  @override
  String adminSubmittedHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: '1 hour ago',
    );
    return 'Submitted $_temp0';
  }

  @override
  String adminSubmittedDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return 'Submitted $_temp0';
  }

  @override
  String get adminMfaTitle => 'Secure admin access';

  @override
  String get adminMfaIntro =>
      'Complete these steps before reviewing identity documents.';

  @override
  String get adminMfaStepOne => '1. Add the account to your authenticator app';

  @override
  String get adminMfaStepOneExisting => '1. Open your authenticator app';

  @override
  String get adminMfaSecretLabel => 'Manual setup secret';

  @override
  String get adminMfaSecretHelp =>
      'Enter this secret manually. Keep it private.';

  @override
  String get adminMfaCopySecret => 'Copy secret';

  @override
  String get adminMfaSecretCopied =>
      'Secret copied. The clipboard will be cleared shortly.';

  @override
  String get adminMfaStepTwo => '2. Enter the current 6-digit code';

  @override
  String get adminMfaVerify => 'Verify and open queue';

  @override
  String get adminMfaInvalidCode =>
      'That code was not accepted. Enter the newest code and try again.';

  @override
  String get adminMfaRateLimit =>
      'Too many attempts. Wait a moment before trying again.';

  @override
  String get adminMfaOffline =>
      'You appear to be offline. Reconnect and try again.';

  @override
  String get adminMfaError => 'Secure access could not be prepared. Try again.';

  @override
  String get adminReviewTitle => 'Review verification';

  @override
  String get adminPharmacyReviewTitle => 'Review pharmacy verification';

  @override
  String get adminPharmacySnapshotTitle => 'Submitted pharmacy details';

  @override
  String get adminPharmacySnapshotExpand => 'Show submitted details';

  @override
  String get adminPharmacySnapshotCollapse => 'Hide submitted details';

  @override
  String get adminPharmacyNameLabel => 'Pharmacy name';

  @override
  String get adminPharmacyLicenseHolderLabel => 'License holder';

  @override
  String get adminPharmacyManagerLabel => 'Manager';

  @override
  String get adminPharmacyLicenseNumberLabel => 'License number';

  @override
  String get adminPharmacyGovernorateLabel => 'Governorate';

  @override
  String get adminPharmacyAddressLabel => 'Address';

  @override
  String get adminPharmacyApplicantNameLabel => 'Applicant name';

  @override
  String get adminPharmacyApplicantRelationLabel => 'Applicant relation';

  @override
  String get adminPharmacyApplicantIdTypeLabel => 'Applicant ID type';

  @override
  String get adminPharmacyRelationLicenseHolder => 'License holder';

  @override
  String get adminPharmacyRelationManager => 'Manager';

  @override
  String get adminPharmacyRelationLesseePartner => 'Lessee or partner';

  @override
  String get adminPharmacyIdSyndicateCard => 'Syndicate card';

  @override
  String get adminPharmacyIdNationalId => 'National ID';

  @override
  String get adminRequestDetails => 'Claimed information';

  @override
  String get adminLabelName => 'Name';

  @override
  String get adminLabelKind => 'Role';

  @override
  String get adminLabelDocument => 'Document';

  @override
  String get adminLabelRegistration => 'Registration number';

  @override
  String get adminLabelBranch => 'Syndicate branch';

  @override
  String get adminLabelExpiry => 'Expiry date';

  @override
  String get adminValueUnavailable => 'Not provided';

  @override
  String get adminChallengeTitle => 'Challenge code in the selfie';

  @override
  String get adminEvidenceTitle => 'Evidence';

  @override
  String get adminEvidenceLoadError => 'This image could not be loaded.';

  @override
  String get adminEvidenceRetry => 'Retry image';

  @override
  String get adminEvidenceZoom => 'Tap to inspect';

  @override
  String get adminPharmacyChallengeTitle =>
      'Handwritten challenge code on the facade';

  @override
  String get adminPharmacyEvidenceIdFront => 'Applicant ID front';

  @override
  String get adminPharmacyEvidenceIdBack => 'Applicant ID back';

  @override
  String get adminPharmacyEvidenceLicense => 'Pharmacy license';

  @override
  String get adminPharmacyEvidenceFacade => 'Pharmacy facade';

  @override
  String get adminPharmacyEvidenceAuthorization => 'Authorization document';

  @override
  String adminLeaseRemaining(String time) {
    return 'Review session: $time remaining';
  }

  @override
  String adminLeaseEnding(String time) {
    return 'Review session ends soon: $time';
  }

  @override
  String get adminLeaseExpiredTitle => 'Review session expired';

  @override
  String get adminLeaseExpiredBody =>
      'Continue to claim the request again and reload its evidence.';

  @override
  String get adminLeaseContinue => 'Continue review';

  @override
  String get adminChecklistTitle => 'Review checklist';

  @override
  String get adminCheckName => 'Name matches the card';

  @override
  String get adminCheckNumber => 'Registration number matches';

  @override
  String get adminCheckPhotos => 'Photos match each other';

  @override
  String get adminCheckCode => 'Code is correct and handwritten';

  @override
  String get adminCheckGenuine => 'Document looks genuine and unaltered';

  @override
  String get adminPharmacyCheckApplicantName =>
      'The applicant name matches the ID exactly';

  @override
  String get adminPharmacyCheckIdentity =>
      'The ID is genuine and the photos are consistent';

  @override
  String get adminPharmacyCheckLicense =>
      'The license matches the submitted pharmacy name, number and governorate';

  @override
  String get adminPharmacyCheckRelation =>
      'The applicant relation is supported by the license or authorization';

  @override
  String get adminPharmacyCheckFacade =>
      'The facade matches the pharmacy and shows the correct handwritten code';

  @override
  String get adminApprove => 'Approve';

  @override
  String get adminApproveDisabledHelp =>
      'Complete all five checks before approving.';

  @override
  String get adminPharmacyApproveDisabledHelp =>
      'Complete all five pharmacy checks before approving.';

  @override
  String get adminRequestResubmission => 'Request resubmission';

  @override
  String get adminReject => 'Reject';

  @override
  String get adminChooseReason => 'Choose a reason';

  @override
  String get adminConfirmDecision => 'Confirm decision';

  @override
  String get adminConfirmApprove => 'Approve this verification request?';

  @override
  String get adminConfirmResubmit =>
      'Ask the user to submit new evidence for the selected reason?';

  @override
  String get adminConfirmReject =>
      'Reject this request for the selected reason?';

  @override
  String get adminDecisionSuccess => 'The review decision was saved.';

  @override
  String get adminPharmacyDecisionSuccess =>
      'The pharmacy review decision was saved.';

  @override
  String get adminPharmacyApproveWarningTitle =>
      'Review duplicate-license warning';

  @override
  String get adminPharmacyApproveVerifiedWarning =>
      'Another owner already has this license verified in this governorate.';

  @override
  String adminPharmacyApproveDuplicateWarning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'There are $count other pending or verified claims for this license.',
      one: 'There is 1 other pending or verified claim for this license.',
    );
    return '$_temp0';
  }

  @override
  String get adminPharmacyApproveWarningBody =>
      'You may continue, but the server makes the final decision and can reject the approval.';

  @override
  String get adminClaimConflict =>
      'This request is being reviewed by another admin.';

  @override
  String get adminOwnRequest =>
      'You cannot review your own verification request.';

  @override
  String get adminReturnQueue => 'Return to queue';

  @override
  String get adminReasonNameMismatch => 'The name does not match';

  @override
  String get adminReasonNumberMismatch =>
      'The registration number does not match';

  @override
  String get adminReasonPhotoMismatch => 'The photos do not match';

  @override
  String get adminReasonCodeInvalid => 'The challenge code is incorrect';

  @override
  String get adminReasonDocumentUnreadable => 'The document is unreadable';

  @override
  String get adminReasonDocumentSuspicious => 'The document appears altered';

  @override
  String get adminReasonDocumentExpired => 'The document has expired';

  @override
  String get adminReasonApplicantMismatch =>
      'The applicant identity or relation does not match';

  @override
  String get adminReasonLicenseMismatch =>
      'The pharmacy license details do not match';

  @override
  String get adminReasonFacadeMismatch => 'The pharmacy facade does not match';

  @override
  String get adminReasonAuthorizationMissing =>
      'The authorization is missing or invalid';

  @override
  String get adminReasonOther => 'Another verification issue';

  @override
  String get adminErrorForbidden =>
      'Your secure admin session ended. Verify again to continue.';

  @override
  String get adminErrorRequestNotFound =>
      'This request is no longer available.';

  @override
  String get adminErrorInvalidState =>
      'This request has already changed. Return to the queue.';

  @override
  String get adminErrorNotClaimed =>
      'Your review session ended. Continue to claim it again.';

  @override
  String get adminErrorInvalidDecision =>
      'That decision could not be submitted. Try again.';

  @override
  String get adminErrorInvalidReason => 'Choose a valid reason and try again.';

  @override
  String get adminErrorNumberTaken =>
      'This registration number is already verified for another account.';

  @override
  String get adminErrorInvalidExpiry =>
      'The claimed document expiry is no longer valid.';

  @override
  String get adminErrorLicenseTaken =>
      'Another owner already has this license verified in this governorate. Reject with license mismatch or suspicious document if the evidence supports it.';

  @override
  String get adminErrorGeneric =>
      'The action could not be completed. Try again.';

  @override
  String get verificationReasonTitle => 'What happened';

  @override
  String get verificationReasonNameMismatch =>
      'The submitted name did not match the document.';

  @override
  String get verificationReasonNumberMismatch =>
      'The registration number did not match the document.';

  @override
  String get verificationReasonPhotoMismatch =>
      'The submitted photos could not be matched.';

  @override
  String get verificationReasonCodeInvalid =>
      'The handwritten challenge code was missing or incorrect.';

  @override
  String get verificationReasonDocumentUnreadable =>
      'The document was not clear enough to review.';

  @override
  String get verificationReasonDocumentSuspicious =>
      'The document could not be confirmed as genuine.';

  @override
  String get verificationReasonDocumentExpired =>
      'The submitted document has expired.';

  @override
  String get verificationReasonOther =>
      'The submitted evidence could not be verified.';

  @override
  String get verificationReasonFallback =>
      'We could not verify the submitted evidence. Please review your details and try again.';

  @override
  String get verificationOutcomeNextTitle => 'What to do next';

  @override
  String get verificationOutcomeNextBody =>
      'Check your details, take clear new photos, and submit the verification again.';

  @override
  String get homePersonalVerificationLabel => 'Personal account verification';

  @override
  String get homeMyPharmaciesTitle => 'My pharmacies';

  @override
  String get homeMyPharmaciesSubtitle =>
      'Manage each pharmacy and its verification status';

  @override
  String get pharmaciesTitle => 'My pharmacies';

  @override
  String get pharmacyAddAction => 'Add pharmacy';

  @override
  String get pharmacyEditAction => 'Edit pharmacy';

  @override
  String get pharmacyEmptyTitle => 'No pharmacies yet';

  @override
  String get pharmacyEmptyBody =>
      'Add your first pharmacy to manage its details and verification.';

  @override
  String get pharmacyLoadErrorTitle => 'Could not load pharmacies';

  @override
  String get pharmacyLoadErrorBody => 'Try again to load your pharmacies.';

  @override
  String get pharmacyOfflineTitle => 'You are offline';

  @override
  String get pharmacyOfflineBody =>
      'Reconnect to the internet, then try again.';

  @override
  String get pharmacyLimitReached =>
      'You have reached the limit of 10 pharmacies for this account.';

  @override
  String get pharmacyStatusUnverified => 'Not verified';

  @override
  String get pharmacyStatusPending => 'Under review';

  @override
  String get pharmacyStatusVerified => 'Verified';

  @override
  String get pharmacyStatusRejected => 'Not approved';

  @override
  String pharmacyStatusSemantics(String status) {
    return 'Pharmacy verification status: $status';
  }

  @override
  String get pharmacyAddTitle => 'Add pharmacy';

  @override
  String get pharmacyEditTitle => 'Edit pharmacy';

  @override
  String get pharmacyLicenseHolderLabel => 'License holder full name';

  @override
  String get pharmacyManagerLabel => 'Manager full name';

  @override
  String get pharmacyLicenseNumberLabel => 'License number';

  @override
  String get pharmacyGovernorateLabel => 'Governorate';

  @override
  String get pharmacyGovernorateHint => 'Select the governorate';

  @override
  String get pharmacyAddressLabel => 'Detailed address';

  @override
  String get pharmacyAddressHint =>
      'Street, building, district and nearby landmark';

  @override
  String get pharmacySaveAction => 'Save pharmacy';

  @override
  String get pharmacyAddedSuccess => 'Pharmacy added successfully.';

  @override
  String get pharmacyUpdatedSuccess => 'Pharmacy details updated successfully.';

  @override
  String get pharmacyLockedTitle => 'Details are locked';

  @override
  String get pharmacyLockedPendingBody =>
      'Details cannot be edited while verification is under review.';

  @override
  String get pharmacyLockedVerifiedBody =>
      'Verified pharmacy details cannot be edited.';

  @override
  String get pharmacyDetailsTitle => 'Pharmacy details';

  @override
  String get pharmacyInformationTitle => 'Registered information';

  @override
  String get pharmacyVerificationTitle => 'Pharmacy verification';

  @override
  String get pharmacyVerifyAction => 'Verify this pharmacy';

  @override
  String get pharmacyContinueVerificationAction => 'Continue verification';

  @override
  String get pharmacyStartAgainAction => 'Start again';

  @override
  String get pharmacyVerifiedBody => 'This pharmacy\'s identity is confirmed.';

  @override
  String get pharmacyPendingBody =>
      'The documents were submitted and are under review.';

  @override
  String get pharmacyRejectedBody =>
      'The previous verification could not be approved.';

  @override
  String get pharmacyUnverifiedBody =>
      'Verify this pharmacy before using verified-owner features.';

  @override
  String get pharmacyVerificationIntroTitle => 'Verify this pharmacy';

  @override
  String get pharmacyVerificationIntroBody =>
      'We need identity, pharmacy license and facade photos to confirm this establishment.';

  @override
  String get pharmacyVerificationDuration =>
      'Review begins after submission. You can return here to check the status.';

  @override
  String get pharmacyVerificationFourPhotos =>
      'License holders and managers provide four photos.';

  @override
  String get pharmacyVerificationFivePhotos =>
      'Lessees or partners also provide an official authorization document.';

  @override
  String get pharmacyVerificationConsent =>
      'I consent to collecting and reviewing these documents for pharmacy verification.';

  @override
  String get pharmacyVerificationStepIntro => 'Requirements';

  @override
  String get pharmacyVerificationStepDetails => 'Applicant details';

  @override
  String get pharmacyVerificationStepCode => 'Security code';

  @override
  String get pharmacyVerificationStepPhotos => 'Photos and submission';

  @override
  String get pharmacyApplicantRelationLabel => 'Your relation to the pharmacy';

  @override
  String get pharmacyRelationLicenseHolder => 'License holder';

  @override
  String get pharmacyRelationLicenseHolderBody =>
      'The person named as the holder on the pharmacy license.';

  @override
  String get pharmacyRelationManager => 'Manager';

  @override
  String get pharmacyRelationManagerBody =>
      'The registered manager named in the pharmacy records.';

  @override
  String get pharmacyRelationLesseePartner => 'Lessee or partner';

  @override
  String get pharmacyRelationLesseePartnerBody =>
      'Requires a rental, management or official authorization document.';

  @override
  String get pharmacyApplicantIdTypeLabel => 'Identity document';

  @override
  String get pharmacyIdTypeSyndicateCard => 'Syndicate card';

  @override
  String get pharmacyIdTypeNationalId => 'National ID';

  @override
  String get pharmacyApplicantNameLabel => 'Applicant full name';

  @override
  String get pharmacyApplicantNameHint =>
      'Enter the name exactly as shown on the identity document';

  @override
  String get pharmacyApplicantNameHelper =>
      'The suggested name is editable and must match the ID exactly.';

  @override
  String get pharmacyChallengeInstruction =>
      'Write this code by hand on paper and hold it clearly in front of the pharmacy in the facade photo.';

  @override
  String get pharmacyNewCodeAction => 'Get a new code';

  @override
  String get pharmacyRenewTitle => 'Discard old photos?';

  @override
  String get pharmacyRenewBody =>
      'A new code creates a new upload batch. All photos from the old batch will be discarded and must be taken again.';

  @override
  String get pharmacyRenewConfirm => 'Discard and get new code';

  @override
  String get pharmacySlotIdFront => 'ID front';

  @override
  String get pharmacySlotIdFrontBody =>
      'Clear photo of the front of the selected identity document.';

  @override
  String get pharmacySlotIdBack => 'ID back';

  @override
  String get pharmacySlotIdBackBody =>
      'Clear photo of the back of the selected identity document.';

  @override
  String get pharmacySlotLicense => 'Pharmacy license';

  @override
  String get pharmacySlotLicenseBody =>
      'Clear full photo of the current pharmacy license.';

  @override
  String get pharmacySlotFacade => 'Pharmacy facade with code';

  @override
  String get pharmacySlotFacadeBody =>
      'Show the facade and the handwritten security code clearly together.';

  @override
  String get pharmacySlotAuthorization => 'Authorization document';

  @override
  String get pharmacySlotAuthorizationBody =>
      'Rental, management or official authorization document.';

  @override
  String get pharmacySubmitAction => 'Submit pharmacy verification';

  @override
  String get pharmacySubmissionSuccessTitle => 'Verification submitted';

  @override
  String get pharmacySubmissionSuccessBody =>
      'Your documents were received. Return to this pharmacy to check the review status.';

  @override
  String get pharmacySubmissionDoneAction => 'Back to pharmacy';

  @override
  String get pharmacyMissingFilesRenew =>
      'Some uploaded files could not be confirmed. Get a new code and take all photos again.';

  @override
  String get pharmacyTooManyAttempts =>
      'This account has reached five verification-code generations in 24 hours. The limit is shared across all pharmacies and personal verification. Try again after the account window resets.';

  @override
  String get pharmacyReasonApplicantMismatch =>
      'The applicant identity, name or relation did not match the official records.';

  @override
  String get pharmacyReasonLicenseMismatch =>
      'The pharmacy license details did not match the registered information.';

  @override
  String get pharmacyReasonFacadeMismatch =>
      'The pharmacy facade did not match the registered name or address.';

  @override
  String get pharmacyReasonCodeInvalid =>
      'The handwritten security code was missing, incorrect or unreadable.';

  @override
  String get pharmacyReasonDocumentUnreadable =>
      'A submitted document was not clear enough to review.';

  @override
  String get pharmacyReasonDocumentSuspicious =>
      'A submitted document could not be confirmed as genuine.';

  @override
  String get pharmacyReasonAuthorizationMissing =>
      'A valid rental, management or authorization document was not provided.';

  @override
  String get pharmacyReasonOther =>
      'The pharmacy verification could not be completed.';

  @override
  String get pharmacyReasonFallback =>
      'The pharmacy could not be verified. Review the details and try again.';

  @override
  String get pharmacyErrorUnauthorized =>
      'Your session ended. Sign in and try again.';

  @override
  String get pharmacyErrorProfileMissing =>
      'Your account profile is incomplete.';

  @override
  String get pharmacyErrorWrongRole =>
      'This action requires a pharmacy owner role.';

  @override
  String get pharmacyErrorNotFound => 'This pharmacy could not be found.';

  @override
  String get pharmacyErrorLocked =>
      'This pharmacy cannot be edited in its current verification state.';

  @override
  String get pharmacyErrorTooMany =>
      'This account already has the maximum of 10 pharmacies.';

  @override
  String get pharmacyErrorDuplicate =>
      'A pharmacy with this license number already exists in the selected governorate.';

  @override
  String get pharmacyErrorConsent =>
      'Consent is required before verification can start.';

  @override
  String get pharmacyErrorRelation =>
      'Select a valid relation to the pharmacy.';

  @override
  String get pharmacyErrorIdType => 'Select a valid identity document.';

  @override
  String get pharmacyErrorName =>
      'Enter a valid full name with at least three parts.';

  @override
  String get pharmacyErrorLicense =>
      'Use only letters, numbers, / or - in the license number.';

  @override
  String get pharmacyErrorAddress =>
      'Enter a detailed address between 10 and 300 characters.';

  @override
  String get pharmacyErrorReference =>
      'The selected governorate is no longer available.';

  @override
  String get pharmacyErrorPending =>
      'A verification request is already under review.';

  @override
  String get pharmacyErrorVerified => 'This pharmacy is already verified.';

  @override
  String get pharmacyErrorRequestNotFound =>
      'The verification request could not be found.';

  @override
  String get pharmacyErrorInvalidState =>
      'The verification state changed. Refresh and try again.';

  @override
  String get pharmacyErrorExpired =>
      'The security code expired. Get a new code to continue.';

  @override
  String get pharmacyErrorMissingFiles => 'Some required photos are missing.';

  @override
  String get pharmacyErrorOffline =>
      'You are offline. Reconnect and try again.';

  @override
  String get pharmacyErrorUnknown =>
      'The action could not be completed. Try again.';

  @override
  String get pharmacyLocationSectionTitle => 'Location';

  @override
  String get pharmacyLocationSet => 'Location saved';

  @override
  String get pharmacyLocationNotSet => 'No location saved';

  @override
  String get pharmacyLocationLocked => 'Permanent after verification';

  @override
  String get pharmacyLocationSetAction => 'Set pharmacy location';

  @override
  String get pharmacyLocationChangeAction => 'Update pharmacy location';

  @override
  String get pharmacyLocationTitle => 'Pharmacy location';

  @override
  String get pharmacyLocationRationaleTitle => 'Use your current location';

  @override
  String get pharmacyLocationRationaleBody =>
      'We use your location once to calculate approximate distances for job seekers. Your exact coordinates are never shown to them.';

  @override
  String get pharmacyLocationUnverifiedWarning =>
      'You can change this location until the pharmacy is verified.';

  @override
  String get pharmacyLocationVerifiedWarning =>
      'This pharmacy is already verified. Once saved, its location is permanent for the owner and cannot be changed.';

  @override
  String get pharmacyLocationContinueAction => 'Continue';

  @override
  String get pharmacyLocationLocatingTitle => 'Finding your location';

  @override
  String get pharmacyLocationLocatingBody =>
      'Stand at the pharmacy and keep location services on while we get an accurate reading.';

  @override
  String get pharmacyLocationServicesTitle => 'Location services are off';

  @override
  String get pharmacyLocationServicesBody =>
      'Turn on device location services, then return and try again.';

  @override
  String get pharmacyLocationOpenSettingsAction => 'Open location settings';

  @override
  String get pharmacyLocationPermissionTitle => 'Location permission is needed';

  @override
  String get pharmacyLocationPermissionBody =>
      'Allow location access while using the app, then try again.';

  @override
  String get pharmacyLocationPermissionPermanentBody =>
      'Location access is blocked for Medarkan. Open app settings and allow it while using the app.';

  @override
  String get pharmacyLocationOpenAppSettingsAction => 'Open app settings';

  @override
  String get pharmacyLocationLowAccuracyTitle => 'Precise location is needed';

  @override
  String get pharmacyLocationLowAccuracyBody =>
      'Enable Precise location for Medarkan in app settings, stand at the pharmacy, then try again.';

  @override
  String get pharmacyLocationTimeoutTitle => 'Location took too long';

  @override
  String get pharmacyLocationTimeoutBody =>
      'Move to an open area near the pharmacy, check location services, and try again.';

  @override
  String get pharmacyLocationCaptureFailedTitle => 'Location could not be read';

  @override
  String get pharmacyLocationCaptureFailedBody =>
      'Check location services and try again from the pharmacy entrance.';

  @override
  String get pharmacyLocationRetryAction => 'Try again';

  @override
  String get pharmacyLocationConfirmTitle => 'Confirm this location';

  @override
  String get pharmacyLocationAccuracyExcellent => 'Accuracy: very good';

  @override
  String get pharmacyLocationAccuracyGood => 'Accuracy: good';

  @override
  String get pharmacyLocationAccuracyAcceptable => 'Accuracy: acceptable';

  @override
  String get pharmacyLocationStandReminder =>
      'Make sure you are standing at the pharmacy before saving.';

  @override
  String get pharmacyLocationSaveAction => 'Save location';

  @override
  String get pharmacyLocationSuccess => 'Pharmacy location saved.';

  @override
  String get pharmacyLocationLockedTitle => 'Location is locked';

  @override
  String get pharmacyLocationLockedBody =>
      'This verified pharmacy already has a saved location. The owner cannot change it.';

  @override
  String get pharmacyLocationLoadErrorTitle =>
      'Location setup could not be opened';

  @override
  String get pharmacyLocationSaveErrorTitle => 'Location was not saved';

  @override
  String get pharmacyLocationSaveErrorBody =>
      'Capture the location again and retry.';

  @override
  String get pharmacyLocationInvalid =>
      'The location is outside the supported area. Stand at the pharmacy and try again.';

  @override
  String get homeMyJobsTitle => 'My jobs';

  @override
  String get homeMyJobsSubtitle =>
      'Post vacancies and manage their visibility.';

  @override
  String get pharmacyJobsSectionTitle => 'Jobs';

  @override
  String get pharmacyPostJobAction => 'Post a job';

  @override
  String get pharmacyViewJobsAction => 'View jobs';

  @override
  String get jobsTitle => 'My jobs';

  @override
  String get jobsPostAction => 'Post a job';

  @override
  String get jobsAllFilter => 'All';

  @override
  String get jobsOpenFilter => 'Open';

  @override
  String get jobsClosedFilter => 'Closed';

  @override
  String get jobsExpiredFilter => 'Expired';

  @override
  String get jobsAllPharmacies => 'All pharmacies';

  @override
  String get jobsStatusOpen => 'Open';

  @override
  String get jobsStatusClosed => 'Closed';

  @override
  String get jobsStatusExpired => 'Expired';

  @override
  String jobsCreatedLabel(String date) {
    return 'Posted $date';
  }

  @override
  String jobsExpiresLabel(String date) {
    return 'Expires $date';
  }

  @override
  String get jobsEmptyTitle => 'Post your first job';

  @override
  String get jobsEmptyBody =>
      'Complete these steps so nearby job seekers can see your vacancy.';

  @override
  String get jobsEmptyVerifyStep => 'Verify a pharmacy';

  @override
  String get jobsEmptyLocationStep => 'Set its location';

  @override
  String get jobsEmptyPostStep => 'Post the first job';

  @override
  String get jobsLoadMoreAction => 'Load more jobs';

  @override
  String get jobCreateTitle => 'Post a job';

  @override
  String get jobEditTitle => 'Edit job';

  @override
  String get jobPharmacyLabel => 'Pharmacy';

  @override
  String get jobPharmacyHint => 'Choose a pharmacy';

  @override
  String get jobPharmacyNotVerified =>
      'Verification is required before this pharmacy can post jobs.';

  @override
  String get jobPharmacyNoLocation =>
      'Set the pharmacy location before posting a job.';

  @override
  String get jobVerifyPharmacyAction => 'Verify pharmacy';

  @override
  String get jobSetLocationAction => 'Set location';

  @override
  String get jobTitleLabel => 'Job title';

  @override
  String get jobTitleHint => 'Example: Evening-shift pharmacist';

  @override
  String get jobDescriptionLabel => 'Description';

  @override
  String get jobDescriptionHint =>
      'Add details that help applicants understand the role';

  @override
  String get jobDescriptionHelper =>
      'Optional. If provided, write 20 to 2000 characters. Describe duties, experience and hours without contact details. At most 3 consecutive digits are allowed, such as 3 years of experience.';

  @override
  String get jobPublicAreaLabel => 'Public area';

  @override
  String get jobPublicAreaHint => 'Example: Dokki';

  @override
  String get jobPublicAreaHelper =>
      'Optional. Job seekers see this short area name, so adding it is recommended. Never enter the detailed address.';

  @override
  String get jobTargetRoleLabel => 'Who is this for?';

  @override
  String get jobRolePharmacist => 'Pharmacist';

  @override
  String get jobRoleIntern => 'Intern';

  @override
  String get jobRoleBoth => 'Pharmacist or intern';

  @override
  String get jobEmploymentTypeLabel => 'Employment type';

  @override
  String get jobEmploymentFullTime => 'Full time';

  @override
  String get jobEmploymentPartTime => 'Part time';

  @override
  String get jobEmploymentShift => 'Shift';

  @override
  String get jobSalarySectionTitle => 'Salary (optional)';

  @override
  String get jobSalaryMinimumLabel => 'Minimum EGP';

  @override
  String get jobSalaryAmountLabel => 'Salary in EGP';

  @override
  String get jobSalaryAmountHint => 'Example: 8000';

  @override
  String get jobSalaryMaximumLabel => 'Maximum EGP';

  @override
  String get jobSalaryPeriodLabel => 'Salary period';

  @override
  String get jobSalaryPeriodNone => 'Select salary period';

  @override
  String get jobSalaryMonth => 'Per month';

  @override
  String get jobSalaryShift => 'Per shift';

  @override
  String get jobHousingLabel => 'Housing provided';

  @override
  String get jobTransportLabel => 'Transport allowance';

  @override
  String get jobDurationLabel => 'Listing duration';

  @override
  String jobDurationDays(int count) {
    return '$count days';
  }

  @override
  String get jobCreateAction => 'Post job';

  @override
  String get jobSaveAction => 'Save changes';

  @override
  String get jobCreatedSuccess => 'Job posted.';

  @override
  String get jobUpdatedSuccess => 'Job updated.';

  @override
  String get jobDetailsTitle => 'Job details';

  @override
  String get jobEditAction => 'Edit job';

  @override
  String get jobCloseAction => 'Close job';

  @override
  String get jobReopenAction => 'Reopen job';

  @override
  String get jobCloseConfirmTitle => 'Close this job?';

  @override
  String get jobCloseConfirmBody =>
      'Job seekers will no longer see it. You can reopen it later.';

  @override
  String get jobReopenTitle => 'Reopen this job';

  @override
  String get jobReopenBody => 'Choose how long the job should remain visible.';

  @override
  String get jobCancelAction => 'Cancel';

  @override
  String get jobClosedSuccess => 'Job closed.';

  @override
  String get jobReopenedSuccess => 'Job reopened.';

  @override
  String get jobVisibilityVisible => 'Visible to job seekers';

  @override
  String get jobVisibilityExpired =>
      'This job expired and is not visible to job seekers.';

  @override
  String get jobVisibilityClosed =>
      'This job is closed and is not visible to job seekers.';

  @override
  String get jobVisibilityPharmacyUnverified =>
      'This job is hidden because the pharmacy is not verified.';

  @override
  String get jobVisibilityLocationMissing =>
      'This job is hidden because the pharmacy location is missing.';

  @override
  String get jobBenefitsTitle => 'Benefits';

  @override
  String get jobNoBenefits => 'No housing or transport benefit listed.';

  @override
  String get jobErrorUnauthorized =>
      'Your session ended. Sign in and try again.';

  @override
  String get jobErrorProfileMissing => 'Complete your account profile first.';

  @override
  String get jobErrorWrongRole => 'A pharmacy owner role is required.';

  @override
  String get jobErrorPharmacyNotFound => 'This pharmacy could not be found.';

  @override
  String get jobErrorPharmacyNotVerified =>
      'Verify this pharmacy before posting or reopening a job.';

  @override
  String get jobErrorLocationRequired =>
      'Set this pharmacy\'s location before posting or reopening a job.';

  @override
  String get jobErrorTitle => 'Enter a title between 5 and 100 characters.';

  @override
  String get jobErrorDescription =>
      'Enter a description between 20 and 2000 characters.';

  @override
  String get jobErrorArea =>
      'Enter a public area between 2 and 80 characters, or leave it empty.';

  @override
  String get jobErrorContact =>
      'Remove phone numbers, links and social handles from public job text.';

  @override
  String get jobErrorSalary =>
      'Check the salary values and choose a period when salary is entered.';

  @override
  String get jobErrorTargetRole => 'Choose who this job is for.';

  @override
  String get jobErrorEmploymentType => 'Choose an employment type.';

  @override
  String get jobErrorDuration => 'Choose 7, 14 or 30 days.';

  @override
  String get jobErrorReference =>
      'A referenced value is no longer available. Refresh and try again.';

  @override
  String get jobErrorOpenLimit =>
      'This pharmacy has 20 active jobs. Close one before posting or reopening another.';

  @override
  String get jobErrorDailyLimit =>
      'You posted 10 jobs in the last 24 hours. Try again tomorrow.';

  @override
  String get jobErrorNotFound => 'This job could not be found.';

  @override
  String get jobErrorInvalidState =>
      'The job changed on the server. Its latest status has been reloaded.';

  @override
  String get jobErrorInvalidFilter =>
      'The selected filters are no longer valid. Refresh the list.';

  @override
  String get jobErrorOffline => 'You are offline. Reconnect and try again.';

  @override
  String get jobErrorUnknown => 'The action could not be completed. Try again.';

  @override
  String get homeBrowseJobsTitle => 'Browse jobs';

  @override
  String get homeBrowseJobsSubtitle =>
      'Find open pharmacy jobs that match you.';

  @override
  String get seekerSearchAction => 'Browse open pharmacy jobs near you.';

  @override
  String get jobPublishRoleDesc =>
      'Post a new vacancy for verified job seekers.';

  @override
  String get homeLatestJobsTitle => 'Latest pharmacy jobs';

  @override
  String homeAvailableJobsCount(int count) {
    return '$count available jobs';
  }

  @override
  String get homeNearbyJobsAction => 'Nearest to me';

  @override
  String get homeViewAllJobs => 'View all jobs';

  @override
  String get jobsMoreContentHint => 'More content is available below';

  @override
  String get seekerJobsTitle => 'Browse jobs';

  @override
  String get seekerJobsFilterAction => 'Filters';

  @override
  String get seekerJobsFiltersTitle => 'Filter jobs';

  @override
  String get seekerJobsApplyFilters => 'Apply filters';

  @override
  String get seekerJobsClearFilters => 'Clear filters';

  @override
  String get seekerJobsActiveFilters => 'Active filters';

  @override
  String get seekerJobsAllGovernorates => 'All governorates';

  @override
  String get seekerJobsAnyOption => 'Any';

  @override
  String get seekerJobsYesOption => 'Yes';

  @override
  String get seekerJobsNoOption => 'No';

  @override
  String seekerJobsBooleanFilter(String filter, String value) {
    return '$filter: $value';
  }

  @override
  String get seekerJobsDistanceLabel => 'Distance';

  @override
  String seekerJobsWithinDistance(int distance) {
    return 'Within $distance km';
  }

  @override
  String seekerJobsAboutDistance(String distance) {
    return 'About $distance km away';
  }

  @override
  String get seekerJobsDistanceDisclosure =>
      'Distances are approximate and rounded to the nearest 0.5 km.';

  @override
  String get seekerJobsEmptyTitle => 'No matching jobs';

  @override
  String get seekerJobsEmptyBody =>
      'Try clearing one or more filters to see more jobs.';

  @override
  String get seekerJobsLoadErrorTitle => 'Jobs could not be loaded';

  @override
  String get seekerJobsRefreshError =>
      'The jobs could not be refreshed. Your previous results are still shown.';

  @override
  String get seekerJobsLocationRationaleTitle =>
      'Use your location for distance';

  @override
  String get seekerJobsLocationRationaleBody =>
      'Your location is used only to calculate distances and is not saved.';

  @override
  String get seekerJobsLocationContinue => 'Use my location';

  @override
  String get seekerJobsLocationNotNow => 'Not now';

  @override
  String get seekerJobsLocationFindingTitle => 'Finding your location';

  @override
  String get seekerJobsLocationFindingBody =>
      'Keep location services on while we get an accurate reading.';

  @override
  String get seekerJobsLocationServicesBody =>
      'Turn on device location services, then try again. Your other filters will still work.';

  @override
  String get seekerJobsLocationPermissionBody =>
      'Allow location while using the app to filter by distance. Your other filters will still work.';

  @override
  String get seekerJobsLocationPermanentBody =>
      'Open app settings and allow location while using Medarkan, or continue without distance.';

  @override
  String get seekerJobsLocationLowAccuracyBody =>
      'Enable Precise location for Medarkan on Android, then try again, or continue without distance.';

  @override
  String get seekerJobsLocationTimeoutBody =>
      'Location took too long. Try again in an open area, or continue without distance.';

  @override
  String get seekerJobsLocationFailedBody =>
      'Your location could not be read. Try again, or continue without distance.';

  @override
  String get seekerSalaryNotSpecified => 'Salary not specified';

  @override
  String seekerSalaryExact(String amount, String period) {
    return '$amount EGP $period';
  }

  @override
  String seekerSalaryRange(String minimum, String maximum, String period) {
    return '$minimum–$maximum EGP $period';
  }

  @override
  String seekerSalaryFrom(String amount, String period) {
    return 'From $amount EGP $period';
  }

  @override
  String seekerSalaryUpTo(String amount, String period) {
    return 'Up to $amount EGP $period';
  }

  @override
  String get seekerJobsPostedNow => 'Posted just now';

  @override
  String seekerJobsPostedMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes ago',
      one: '1 minute ago',
    );
    return 'Posted $_temp0';
  }

  @override
  String seekerJobsPostedHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: '1 hour ago',
    );
    return 'Posted $_temp0';
  }

  @override
  String seekerJobsPostedDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return 'Posted $_temp0';
  }

  @override
  String seekerJobsPostedWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weeks ago',
      one: '1 week ago',
    );
    return 'Posted $_temp0';
  }

  @override
  String get seekerJobUnavailableTitle => 'This job is no longer available';

  @override
  String get seekerJobUnavailableBody =>
      'It may have been closed, expired, or removed from public results.';

  @override
  String get seekerJobBackToList => 'Back to jobs';

  @override
  String get seekerJobApplySoon => 'Applications will be available soon.';

  @override
  String get seekerJobLocationLabel => 'Location';

  @override
  String get seekerJobPostedLabel => 'Posted';

  @override
  String get seekerJobExpiresLabel => 'Expires';

  @override
  String get seekerJobErrorInvalidLocation =>
      'Your location is outside the supported area. Continue without distance or try again.';

  @override
  String get seekerJobErrorLocationRequired =>
      'Choose and allow a location before using a distance filter.';

  @override
  String get applicationsMyTitle => 'My applications';

  @override
  String get applicationsMySubtitle =>
      'Track your applications and available quota.';

  @override
  String get applicationsOwnerTitle => 'Applicants';

  @override
  String get applicationsApplyAction => 'Apply now';

  @override
  String get applicationsSubmittedAction => 'Application submitted';

  @override
  String get applicationsAppliedAction => 'Applied';

  @override
  String get applicationsApplyTitle => 'Apply for this job';

  @override
  String get applicationsConsent =>
      'I agree to share my profile and contact details with this pharmacy owner.';

  @override
  String get applicationsConsentRequired =>
      'Consent is required before applying.';

  @override
  String get applicationsPhoneLabel => 'Contact phone';

  @override
  String get applicationsCvLabel => 'CV link (optional)';

  @override
  String get applicationsCvDriveHint =>
      'Add a Google Drive file link and allow anyone with the link to view it.';

  @override
  String get applicationsCvInvalid =>
      'Enter a valid and safe Google Drive file link.';

  @override
  String get applicationsCvOpen => 'View CV';

  @override
  String get applicationsCvUnavailable =>
      'The CV could not be opened. Try again.';

  @override
  String get careerTitle => 'Career consultations';

  @override
  String get careerAdminTitle => 'Career consultation requests';

  @override
  String get careerCreate => 'Request a career consultation';

  @override
  String get careerEmpty => 'No consultation requests yet.';

  @override
  String get careerQuotaExhausted =>
      'Your consultation allowance is used up. Choose a plan for more.';

  @override
  String get careerRequestFailed =>
      'The request could not be completed. Try again.';

  @override
  String get careerOwnerRole => 'Pharmacy owner';

  @override
  String get careerPharmacistRole => 'Pharmacist';

  @override
  String get careerSubmitted => 'Request received';

  @override
  String get careerReceived => 'Accepted by the team';

  @override
  String get careerCompleted => 'Completed';

  @override
  String get careerTeamMessage => 'Message from the Med Arkan career team';

  @override
  String get careerByPhone => 'Completed by phone call';

  @override
  String get careerByMessage => 'Completed by in-app message';

  @override
  String get careerManage => 'Manage consultation';

  @override
  String get careerRate => 'Rate consultation';

  @override
  String get careerRatePrompt =>
      'Your career consultation is complete. Rate the service now.';

  @override
  String careerRated(int stars) {
    return 'Rating: $stars of 5';
  }

  @override
  String get careerRequestAs => 'Request as';

  @override
  String get careerSubject => 'Consultation title';

  @override
  String get careerDescription => 'Describe your request';

  @override
  String get careerInvalidText =>
      'Use standard letters, numbers, and punctuation within the length limit.';

  @override
  String get careerSend => 'Send';

  @override
  String get careerCompletionMethod => 'How the consultation was delivered';

  @override
  String get careerMarkReceived => 'Mark received';

  @override
  String get careerMarkCompleted => 'Mark completed';

  @override
  String get careerReviewOptional =>
      'Your feedback (optional, up to 500 characters)';

  @override
  String get careerInvalidReview =>
      'Choose stars and use standard characters for your feedback.';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordHint => 'Enter password';

  @override
  String get passwordCreateHint => 'At least 8 characters';

  @override
  String get passwordConfirmLabel => 'Confirm password';

  @override
  String get passwordConfirmHint => 'Re-enter password';

  @override
  String get passwordShowTooltip => 'Show password';

  @override
  String get passwordHideTooltip => 'Hide password';

  @override
  String get passwordRequired => 'Please enter your password';

  @override
  String get passwordInvalid =>
      'Use 8 to 72 characters without control characters.';

  @override
  String get passwordMismatch => 'Make sure the passwords match.';

  @override
  String get passwordLogin => 'Sign in with password';

  @override
  String get passwordCredentialsInvalid =>
      'The phone, email, or password is incorrect.';

  @override
  String get applicationsPhoneHelper =>
      'Optional if your account already has a phone number.';

  @override
  String get applicationsConfirmAction => 'Submit application';

  @override
  String get applicationsQuotaTitle => 'Application quota';

  @override
  String applicationsQuotaFree(int remaining, int limit) {
    return 'Free: $remaining of $limit remaining';
  }

  @override
  String applicationsQuotaSubscription(int remaining) {
    return 'Subscription: $remaining remaining';
  }

  @override
  String applicationsQuotaTotal(int remaining) {
    return 'Total available: $remaining';
  }

  @override
  String applicationsQuotaUsed(int used, int limit) {
    return 'Used $used of $limit from the free allowance';
  }

  @override
  String get applicationsQuotaUnavailable =>
      'Quota details are unavailable. You can retry from My applications.';

  @override
  String get applicationsCannotApply =>
      'You are not currently eligible to apply.';

  @override
  String get applicationsVerificationRequiredTitle =>
      'Verification required to apply';

  @override
  String get applicationsVerificationRequiredBody =>
      'You have application credits available, but you need to verify your professional details before applying for jobs.';

  @override
  String get applicationsStartVerification => 'Start verification';

  @override
  String get applicationsAllFilter => 'All';

  @override
  String get applicationsStatusFilter => 'Application status';

  @override
  String get applicationsEmptyTitle => 'No applications yet';

  @override
  String get applicationsEmptyBody =>
      'Applications you submit will appear here.';

  @override
  String get applicationsOwnerEmptyTitle => 'No applicants yet';

  @override
  String get applicationsOwnerEmptyBody =>
      'New applications for this job will appear here.';

  @override
  String get applicationsWithdrawAction => 'Withdraw';

  @override
  String get applicationsWithdrawTitle => 'Withdraw application?';

  @override
  String get applicationsWithdrawBody =>
      'This application will be withdrawn and cannot be restored.';

  @override
  String get applicationsWithdrawSuccess => 'Application withdrawn.';

  @override
  String get applicationsStatusChangedSuccess => 'Application status updated.';

  @override
  String get applicationsViewApplicants => 'View applicants';

  @override
  String get applicationsApplicantKind => 'Applicant type';

  @override
  String get applicationsUniversity => 'University';

  @override
  String get applicationsGraduationYear => 'Graduation year';

  @override
  String get applicationsContactPhone => 'Contact phone';

  @override
  String applicationsAppliedOn(String date) {
    return 'Applied on $date';
  }

  @override
  String applicationsStatusUpdatedOn(String date) {
    return 'Last updated $date';
  }

  @override
  String get applicationsProgressTitle => 'Application progress';

  @override
  String get applicationsProgressSubmittedHint =>
      'Your application was sent to the pharmacy for review.';

  @override
  String get applicationsProgressShortlistedHint =>
      'The pharmacy added your application to its shortlist.';

  @override
  String get applicationsProgressHiredHint => 'You were accepted for this job.';

  @override
  String get applicationsProgressRejectedHint =>
      'The pharmacy completed its review and did not select this application.';

  @override
  String get applicationsProgressWithdrawnHint =>
      'You withdrew the application and its review stopped.';

  @override
  String get applicationsProgressReviewStep => 'Pharmacy review';

  @override
  String get applicationsProgressDecisionStep => 'Final decision';

  @override
  String get applicationsJobUnavailable => 'Job unavailable';

  @override
  String get applicationsStatusSubmitted => 'Submitted';

  @override
  String get applicationsStatusShortlisted => 'Shortlisted';

  @override
  String get applicationsStatusRejected => 'Rejected';

  @override
  String get applicationsStatusHired => 'Hired';

  @override
  String get applicationsStatusWithdrawn => 'Withdrawn';

  @override
  String get applicationsSetShortlisted => 'Shortlist';

  @override
  String get applicationsSetRejected => 'Reject';

  @override
  String get applicationsSetHired => 'Mark as hired';

  @override
  String get applicationsStatusConfirmTitle => 'Change application status?';

  @override
  String get applicationsStatusConfirmBody =>
      'The applicant will see the new status immediately.';

  @override
  String get applicationsErrorAlreadyApplied =>
      'You already applied for this job.';

  @override
  String get applicationsErrorNotVerified =>
      'Complete account verification before applying.';

  @override
  String get applicationsErrorCredentialExpired =>
      'Renew your professional verification before applying.';

  @override
  String get applicationsErrorIneligibleRole =>
      'Your verified role is not eligible for this job.';

  @override
  String get applicationsErrorOwnJob =>
      'You cannot apply to a job that you own.';

  @override
  String get applicationsErrorDailyLimit =>
      'You reached today\'s application safety limit. Try again tomorrow.';

  @override
  String get applicationsErrorQuotaExhausted =>
      'Your application quota is exhausted.';

  @override
  String get applicationsErrorConsentRequired =>
      'You must consent to sharing your details.';

  @override
  String get applicationsErrorPhoneRequired =>
      'Enter a contact phone number to continue.';

  @override
  String get applicationsErrorInvalidPhone =>
      'Enter a valid Egyptian contact phone number.';

  @override
  String get applicationsErrorJobUnavailable =>
      'This job is no longer accepting applications.';

  @override
  String get applicationsErrorNotFound =>
      'This application is no longer available.';

  @override
  String get applicationsErrorProfileMissing =>
      'Complete your profile before managing applications.';

  @override
  String get applicationsErrorInvalidState =>
      'This status change is no longer allowed. The list was refreshed.';

  @override
  String get applicationsErrorForbidden =>
      'You do not have permission to manage these applications.';

  @override
  String get applicationsErrorGeneric =>
      'Could not complete the request. Try again.';

  @override
  String get applicationsDetailsTitle => 'Your application';

  @override
  String get applicationsStatusLoadError =>
      'Could not load your application status. Try again.';

  @override
  String get savedJobsTitle => 'Saved jobs';

  @override
  String get homeSectionViewAll => 'View all';

  @override
  String get savedJobsHomeSubtitle => 'View the jobs you saved for later.';

  @override
  String get savedJobsSaveAction => 'Save job';

  @override
  String get savedJobsRemoveAction => 'Remove from saved jobs';

  @override
  String get savedJobsSavedSuccess => 'Job saved.';

  @override
  String get savedJobsRemovedSuccess => 'Job removed from saved jobs.';

  @override
  String get savedJobsEmptyTitle => 'No saved jobs';

  @override
  String get savedJobsEmptyBody => 'Jobs you save will appear here.';

  @override
  String get savedJobsErrorTitle => 'Saved jobs are unavailable';

  @override
  String get savedJobsError => 'Could not update saved jobs. Try again.';

  @override
  String get cancelButton => 'Cancel';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsMarkAllRead => 'Mark all read';

  @override
  String get notificationsEmptyTitle => 'No notifications yet';

  @override
  String get notificationsEmptyBody =>
      'Account and application updates will appear here.';

  @override
  String get notificationsErrorTitle => 'Notifications are unavailable';

  @override
  String get notificationsErrorBody =>
      'Could not load notifications. Try again.';

  @override
  String get notificationsOfflineTitle => 'You are offline';

  @override
  String get notificationsOfflineBody =>
      'Connect to the internet and try again.';

  @override
  String get notificationPreferencesTitle => 'Notification preferences';

  @override
  String get notificationPreferencesDescription =>
      'Choose which push alerts you receive. Your inbox remains available.';

  @override
  String get notificationPushMaster => 'Push notifications';

  @override
  String get notificationPushMasterDescription =>
      'Allow alerts to appear on this device.';

  @override
  String get notificationCategoryNewApplications => 'New applications';

  @override
  String get notificationCategoryApplicationStatus =>
      'Application status updates';

  @override
  String get notificationCategoryVerification => 'Verification updates';

  @override
  String get notificationPermissionDenied =>
      'Notifications are disabled in Android settings.';

  @override
  String get notificationOpenSettings => 'Open settings';

  @override
  String get notificationPermissionDialogTitle => 'Enable notifications?';

  @override
  String get notificationPermissionDialogBody =>
      'Med Arkan can alert you about applications and verification decisions. You can change this later.';

  @override
  String get notificationPermissionContinue => 'Continue';

  @override
  String get notificationNewApplicationTitle => 'New application';

  @override
  String get notificationNewApplicationBody =>
      'You received a new application for one of your jobs.';

  @override
  String get notificationApplicationStatusTitle => 'Application update';

  @override
  String get notificationApplicationStatusBody =>
      'The status of one of your applications changed.';

  @override
  String get notificationPractitionerVerificationTitle =>
      'Account verification update';

  @override
  String get notificationPractitionerVerificationBody =>
      'Your account verification request was updated.';

  @override
  String get notificationPharmacyVerificationTitle =>
      'Pharmacy verification update';

  @override
  String get notificationPharmacyVerificationBody =>
      'Your pharmacy verification request was updated.';

  @override
  String get notificationGenericBody => 'Open the inbox to view this update.';

  @override
  String get notificationJobChannelName => 'Job updates';

  @override
  String get notificationJobChannelDescription =>
      'New applications for your pharmacy jobs.';

  @override
  String get notificationAccountChannelName => 'Account updates';

  @override
  String get notificationAccountChannelDescription =>
      'Application and verification status updates.';

  @override
  String get urgentTitle => 'Urgent coverage requests';

  @override
  String get urgentHeaderSubtitle =>
      'Instant response and direct contact with owner';

  @override
  String get urgentAcceptImmediate => 'Accept request immediately';

  @override
  String get urgentTodayCoverage => 'Immediate shift today';

  @override
  String get urgentFeeForShift => 'Instant fee for shift';

  @override
  String urgentPerShift(String amount) {
    return '$amount EGP / shift';
  }

  @override
  String get urgentInstantPayout => 'Instant payout';

  @override
  String get urgentVerifiedInspection => 'Verified inspection coverage';

  @override
  String get urgentViewDetails => 'Details';

  @override
  String urgentNearYou(int count) {
    return '$count active requests near you';
  }

  @override
  String get urgentSubtitleHint =>
      'Urgent licensed pharmacist needed for inspection coverage';

  @override
  String urgentStartAtTime(String time) {
    return 'Shift time: $time';
  }

  @override
  String get urgentOwnerTitle => 'Create a one-day request';

  @override
  String get urgentOwnerSubtitle =>
      'Request a verified pharmacist to cover a specific day.';

  @override
  String get urgentLiveLabel => 'Live now';

  @override
  String get urgentSeeAll => 'See all';

  @override
  String get urgentAvailableAction => 'I am available';

  @override
  String get urgentResponded => 'Response sent';

  @override
  String urgentFee(String amount) {
    return '$amount EGP for the day';
  }

  @override
  String urgentDuration(int hours) {
    return '$hours hours';
  }

  @override
  String urgentShiftDurationValue(int hours) {
    return 'Shift duration: $hours hours';
  }

  @override
  String urgentDistance(String distance) {
    return 'About $distance km';
  }

  @override
  String get urgentEta => 'Expected arrival';

  @override
  String urgentEtaMinutes(int minutes) {
    return 'Within $minutes minutes';
  }

  @override
  String get urgentConsent =>
      'I agree to share my name, graduation year, and contact phone with the pharmacy.';

  @override
  String get urgentOwnerChooses =>
      'The pharmacy owner reviews the responses and chooses one pharmacist.';

  @override
  String get urgentEmptyTitle => 'No live requests';

  @override
  String get urgentEmptyBody =>
      'New requests in your governorate will appear here.';

  @override
  String get urgentLoadError => 'Could not load urgent requests. Try again.';

  @override
  String get urgentResponseSuccess => 'Your response was sent to the pharmacy.';

  @override
  String get urgentOverviewBroadcast =>
      'Sent instantly to eligible verified pharmacists in the same governorate.';

  @override
  String get urgentOverviewWindow =>
      'The request remains live for up to 24 hours or until its start time.';

  @override
  String get urgentOverviewChoice =>
      'You choose a responder, then contact details are shared directly.';

  @override
  String get urgentOverviewRefund =>
      'If nobody responds, the free credit is restored or the payment becomes refundable.';

  @override
  String urgentEligibleCount(int count) {
    return '$count eligible pharmacists';
  }

  @override
  String urgentPlan(String name) {
    return 'Current plan: $name';
  }

  @override
  String urgentIncludedRemaining(int count) {
    return 'Included requests remaining: $count';
  }

  @override
  String get urgentNoSubscription => 'No subscription needed';

  @override
  String get urgentCreateRequest => 'Create urgent request';

  @override
  String get urgentPharmacy => 'Pharmacy';

  @override
  String get urgentArea => 'Public area';

  @override
  String get urgentAreaHint => 'Example: Dokki';

  @override
  String get urgentStartTime => 'Choose shift start time';

  @override
  String get urgentStartTimeHelper =>
      'Choose a time at least 30 minutes from now and up to two days ahead.';

  @override
  String get urgentChooseTime => 'Tap to select start time';

  @override
  String get urgentStartTimeMinError =>
      'Shift start time must be at least 30 minutes from now.';

  @override
  String get urgentShiftDuration => 'Shift duration and end time';

  @override
  String get urgentPositionType => 'Required coverage';

  @override
  String get urgentPositionPharmacist => 'Pharmacist';

  @override
  String get urgentPositionManager => 'Responsible manager';

  @override
  String get urgentShiftSummary => 'Shift schedule summary';

  @override
  String get urgentShiftFrom => 'Shift start';

  @override
  String get urgentShiftTo => 'Shift end';

  @override
  String urgentDurationEndsAt(String duration, String endTime) {
    return '$duration (until $endTime)';
  }

  @override
  String get urgentDuration2Help =>
      'Short morning or evening shift (e.g. 9 am – 11 am).';

  @override
  String get urgentDuration4Help => 'Half-day shift (e.g. 9 am – 1 pm).';

  @override
  String get urgentDuration8Help =>
      'Full working day (e.g. 9 am – 5 pm). Best for inspection coverage.';

  @override
  String get urgentDuration12Help =>
      'Extended 12-hour shift (e.g. 9 am – 9 pm).';

  @override
  String urgentDurationDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get urgentMultiDayHelp =>
      'Extended coverage over multiple days; the full end time appears before submission.';

  @override
  String get urgentOfferedFee => 'Offered fee in EGP';

  @override
  String get urgentFeeHelper =>
      'Must be between 200 and 2000 EGP (in 50 EGP steps). The pharmacy and pharmacist agree on the fee directly.';

  @override
  String urgentRequestFee(String amount) {
    return 'Fee: EGP $amount';
  }

  @override
  String urgentRequestDurationLabel(Object hours) {
    return 'Duration: $hours';
  }

  @override
  String get urgentReviewSubmit => 'Review and submit';

  @override
  String get urgentPaymentPending => 'Waiting for payment confirmation';

  @override
  String get urgentPaymentReference => 'Payment reference';

  @override
  String get urgentPaymentInstruction =>
      'Your request becomes live after an administrator confirms the payment.';

  @override
  String get urgentCopyReference => 'Copy reference';

  @override
  String get urgentMyRequests => 'My urgent requests';

  @override
  String get urgentOwnerApplicantsTitle => 'Applicants for urgent requests';

  @override
  String get urgentOwnerApplicantsShowMore => 'Show more';

  @override
  String get urgentOwnerApplicantsEmpty =>
      'No pharmacists have applied to this request yet.';

  @override
  String get urgentSuccessfulRequests => 'My successful requests';

  @override
  String urgentExpandCount(int count) {
    return 'Show all ($count)';
  }

  @override
  String get urgentCollapse => 'Collapse history';

  @override
  String get urgentDeleteHistory => 'Delete record';

  @override
  String get urgentDeleteHistoryConfirm =>
      'This record will only be deleted from this device. Continue?';

  @override
  String get urgentAdjustFee => 'Adjust fee';

  @override
  String get urgentContactPhoneHint => 'Example: 01012345678';

  @override
  String get urgentChooseApplicant => 'Choose pharmacist';

  @override
  String get urgentChooseConfirmTitle => 'Confirm pharmacist selection';

  @override
  String urgentChooseConfirmBody(String name) {
    return 'Choose $name? The request will close to other applicants, and this selection cannot be cancelled.';
  }

  @override
  String urgentApplicantDetails(int year, int minutes) {
    return 'Graduation year: $year\nEstimated arrival: $minutes minutes';
  }

  @override
  String get urgentCancelRequest => 'Cancel request';

  @override
  String get urgentCancelConfirm =>
      'Cancel this request? Refund eligibility is determined by whether any pharmacist responded.';

  @override
  String get urgentAdminTitle => 'Urgent payments';

  @override
  String get urgentAwaitingPayments => 'Awaiting payment';

  @override
  String get urgentRefundsDue => 'Refunds due';

  @override
  String get urgentConfirmPayment => 'Confirm payment';

  @override
  String get urgentMarkRefunded => 'Mark refunded';

  @override
  String get urgentAdminEmpty => 'No items in this queue.';

  @override
  String get urgentNotificationCategory => 'Urgent requests';

  @override
  String get urgentGenericError =>
      'The urgent request could not be completed. Try again.';

  @override
  String get urgentNotVerifiedError =>
      'A valid pharmacist credential is required to respond.';

  @override
  String get urgentExpiredError => 'This request is no longer available.';

  @override
  String get urgentConsentError => 'Consent is required before responding.';

  @override
  String get urgentInvalidFormError =>
      'Check the area, start time, duration, and offered fee.';

  @override
  String get urgentActiveExistsError =>
      'This pharmacy already has an active request.';

  @override
  String get urgentTooManyError =>
      'You reached the daily limit. Try again later.';

  @override
  String get urgentMyResponses => 'My urgent responses';

  @override
  String get urgentChosen => 'You were selected';

  @override
  String get urgentWaiting => 'Waiting for the pharmacy';

  @override
  String get urgentNotChosen => 'Another pharmacist was selected';

  @override
  String get urgentContact => 'Contact details';

  @override
  String get urgentCall => 'Call';

  @override
  String get urgentCopyPhone => 'Copy phone';

  @override
  String get urgentContactUnavailable =>
      'Contact details are available only after a match.';

  @override
  String get urgentMarkCompleted => 'Coverage completed';

  @override
  String get urgentMarkNoShow => 'Pharmacist did not attend';

  @override
  String get urgentWithdraw => 'Withdraw response';

  @override
  String get urgentStatusMatched => 'Pharmacist selected';

  @override
  String get urgentStatusExpired => 'Expired';

  @override
  String get urgentStatusCancelled => 'Cancelled';

  @override
  String get urgentStatusCompleted => 'Completed';

  @override
  String get urgentStatusNoShow => 'Pharmacist did not attend';

  @override
  String get urgentStatusWithdrawn => 'Response withdrawn';

  @override
  String urgentLiveCount(int count) {
    return '$count live';
  }

  @override
  String urgentSoonestExpiry(int minutes) {
    return 'Soonest request closes in $minutes min';
  }

  @override
  String get urgentContactPhone => 'Contact phone';

  @override
  String get urgentOptionalContactPhone =>
      'Contact phone if your account has none';

  @override
  String urgentPaymentConfirm(String amount, String reference) {
    return 'Confirm receipt of EGP $amount for reference $reference?';
  }

  @override
  String urgentRefundConfirm(String amount, String reference) {
    return 'Confirm that EGP $amount was refunded for reference $reference?';
  }

  @override
  String get urgentWrongRoleError =>
      'This account cannot use this urgent action.';

  @override
  String get urgentPharmacyMissingError =>
      'The selected pharmacy could not be found.';

  @override
  String get urgentPharmacyUnverifiedError =>
      'Verify the pharmacy before creating an urgent request.';

  @override
  String get urgentPharmacyLocationError =>
      'Set the pharmacy location before creating an urgent request.';

  @override
  String get urgentPharmacySuspendedError =>
      'This pharmacy is currently suspended.';

  @override
  String get urgentContactPhoneError => 'Enter a valid Egyptian contact phone.';

  @override
  String get urgentAlreadyRespondedError =>
      'You already responded to this request.';

  @override
  String get urgentOwnRequestError =>
      'You cannot respond to your own pharmacy request.';

  @override
  String get urgentForbiddenError =>
      'Your secure session does not permit this action. Sign in again and complete verification.';

  @override
  String get fawaterakPayOnline => 'Pay Online Now';

  @override
  String get fawaterakCompletePayment => 'Complete payment';

  @override
  String get fawaterakSecureCheckout => 'Secure Online Payment';

  @override
  String get fawaterakConnecting => 'Connecting to secure payment gateway...';

  @override
  String get fawaterakVerifyingPayment => 'Verifying payment status...';

  @override
  String get fawaterakConfirmationDelayedTitle =>
      'Payment confirmation pending';

  @override
  String get fawaterakConfirmationDelayedBody =>
      'We received the payment result, but confirmation from the payment gateway is taking longer than usual. No new attempt will be charged; you can check again or return to your requests.';

  @override
  String get fawaterakCheckAgain => 'Check again';

  @override
  String get fawaterakReturnToRequests => 'Return to my requests';

  @override
  String get fawaterakPaymentPendingConfirmation =>
      'Payment confirmation is pending. You can follow its status from your requests.';

  @override
  String get fawaterakPaymentSuccess =>
      'Payment confirmed successfully. Your request is now live.';

  @override
  String get fawaterakPaymentFailed =>
      'Online payment failed. You can try again.';

  @override
  String get fawaterakPaymentCancelled => 'Payment was cancelled.';

  @override
  String get fawaterakCancelDialogTitle => 'Cancel Payment?';

  @override
  String get fawaterakCancelDialogBody =>
      'Are you sure you want to cancel payment and return to the request screen?';

  @override
  String get fawaterakContinuePayment => 'Continue Payment';

  @override
  String get fawaterakConfirmCancel => 'Yes, Cancel';

  @override
  String get fawaterakRefreshTooltip => 'Refresh and check payment';

  @override
  String get fawaterakInvoicePreparing => 'Preparing online payment invoice...';

  @override
  String get roleLegalConsultantTitle => 'Professional consultant';

  @override
  String get roleLegalConsultantSubtitle => 'Licensed professional consultant';

  @override
  String get roleLegalConsultantDesc =>
      'Provide professional consultations to verified pharmacy owners.';

  @override
  String get roleLegalConsultantTagVerified => 'Bar verification';

  @override
  String get roleLegalConsultantTagSpecialties => 'Professional specialties';

  @override
  String get legalRegistrationTitle => 'Professional consultant registration';

  @override
  String get legalFullNameLabel => 'Full name on professional credential';

  @override
  String get legalFullNameHint => 'Enter the four-part name exactly as printed';

  @override
  String get legalBarNumberLabel => 'Bar registration number';

  @override
  String get legalBarBranchLabel => 'Bar branch';

  @override
  String get legalBarGradeLabel => 'Registration grade';

  @override
  String get legalFirstRegistrationYearLabel => 'First registration year';

  @override
  String get legalSpecialtiesLabel => 'Specialties (1–5)';

  @override
  String get legalSpecialtiesHint => 'Choose 1 to 5 specialties';

  @override
  String get legalBioLabel => 'Short bio';

  @override
  String get legalBioHint =>
      'I provide professional consultations with a focus on clear, practical advice and attentive case follow-up. I take time to understand each client\'s needs and help them find the right path forward.';

  @override
  String get legalHourlyRateLabel => 'Hourly rate (EGP)';

  @override
  String get legalHourlyRateHint => 'From 100 to 10,000 EGP';

  @override
  String get legalConsentPlaceholder =>
      'I agree to the professional consultant terms (placeholder pending professional review).';

  @override
  String get legalGradeUnderTraining => 'Under training';

  @override
  String get legalGradePrimary => 'Primary courts';

  @override
  String get legalGradeAppeal => 'Appeal courts';

  @override
  String get legalGradeCassation => 'Cassation courts';

  @override
  String get legalErrorUnauthorized => 'Please sign in and try again.';

  @override
  String get legalErrorProfileMissing => 'Your profile could not be found.';

  @override
  String get legalErrorInvalidName =>
      'Enter the four-part name shown on the professional credential.';

  @override
  String get legalErrorInvalidBarNumber =>
      'Enter a valid professional registration number.';

  @override
  String get legalErrorUnknownReference =>
      'One of the selected options is no longer available.';

  @override
  String get legalErrorInvalidGrade => 'Choose a valid registration grade.';

  @override
  String get legalErrorInvalidSpecialties =>
      'Choose between 1 and 5 specialties.';

  @override
  String get legalErrorInvalidBio => 'The bio must be 300 characters or fewer.';

  @override
  String get legalErrorContactInfo =>
      'Do not include contact information in this text.';

  @override
  String get legalErrorInvalidRate =>
      'Enter an hourly rate from 100 to 10,000 EGP.';

  @override
  String get legalErrorConsentRequired => 'Consent is required to continue.';

  @override
  String get legalErrorWrongRole =>
      'This action is not available for this account role.';

  @override
  String get consultantProofYearLabel => 'Membership proof year';

  @override
  String get consultantProofYearHint =>
      'Choose the year printed on the proof document.';

  @override
  String get consultantBarDocument => 'Bar card and membership proof';

  @override
  String get consultantSlotBarFront => 'Bar card front';

  @override
  String get consultantSlotBarFrontDesc =>
      'Photograph the front of the professional credential clearly.';

  @override
  String get consultantSlotBarBack => 'Bar card back';

  @override
  String get consultantSlotBarBackDesc =>
      'Photograph the back of the professional credential clearly.';

  @override
  String get consultantSlotProof => 'Membership proof';

  @override
  String get consultantSlotProofDesc =>
      'Place the handwritten code beside the current proof and photograph both.';

  @override
  String get consultantReasonProofNotCurrent =>
      'The membership proof is not for an accepted year.';

  @override
  String get consultantVerificationHomeSubtitle =>
      'Verification is required before your profile can be listed.';

  @override
  String get consultantVerificationStart => 'Verify your professional identity';

  @override
  String get consultantVerificationPending => 'Verification under review';

  @override
  String get consultantVerificationRetry => 'Update verification evidence';

  @override
  String get consultantVerificationVerified => 'Bar identity verified';

  @override
  String get adminQueueConsultantsTab => 'Professional consultants';

  @override
  String get adminKindLegalConsultant => 'Professional consultant';

  @override
  String get adminConsultantGrade => 'Bar grade';

  @override
  String get adminConsultantFirstYear => 'First registration year';

  @override
  String get adminReasonProofNotCurrent => 'Membership proof is not current';

  @override
  String get adminConsultantCheckName =>
      'Name matches the professional credential';

  @override
  String get adminConsultantCheckNumber => 'Bar registration number matches';

  @override
  String get adminConsultantCheckPhotos =>
      'Card and selfie photos are consistent';

  @override
  String get adminConsultantCheckCode =>
      'Code is correct and handwritten on both the selfie and proof';

  @override
  String get adminConsultantCheckProof =>
      'Membership proof is current and genuine';

  @override
  String get consultantRenewalTitle =>
      'Renew your professional credential verification';

  @override
  String get consultantRenewalSubtitle =>
      'Your credential is expired or expires within 30 days.';

  @override
  String get legalEntitlementsTitle => 'Proposal allowance';

  @override
  String legalTotalRemaining(int count) {
    return 'Total proposals available: $count';
  }

  @override
  String legalFreeQuota(int remaining, int total) {
    return 'Free proposals left: $remaining of $total';
  }

  @override
  String legalFreeRemaining(int count) {
    return 'Free proposals left: $count';
  }

  @override
  String legalFreeReset(String date) {
    return 'Free allowance resets $date';
  }

  @override
  String get legalResetNotApplicable => 'No free proposal has been used yet';

  @override
  String legalSubscriptionRemaining(int count) {
    return 'Subscription proposals left: $count';
  }

  @override
  String legalRequestsCount(int count) {
    return 'New requests: $count';
  }

  @override
  String get legalConsultantRequestsTab => 'Consultations';

  @override
  String get legalConsultantMyProposalsTab => 'My proposals';

  @override
  String get legalLatestUrgentTitle => 'Urgent consultation';

  @override
  String get legalLatestRequestsTitle => 'Latest consultations';

  @override
  String get legalConsultationPharmacyFallback => 'Pharmacy';

  @override
  String get legalSearchRequests => 'Search by title, pharmacy, or description';

  @override
  String get legalRequestsSearchEmpty => 'No consultations match your search';

  @override
  String get legalClearFilters => 'Clear filters';

  @override
  String get legalStatusShortlisted => 'Shortlisted';

  @override
  String get legalProposalFilterAll => 'All responses';

  @override
  String get legalProposalFilterSubmitted => 'Under review';

  @override
  String get legalProposalFilterShortlisted => 'Shortlisted';

  @override
  String get legalProposalFilterChosen => 'Selected';

  @override
  String get legalProposalFilterRejected => 'Not selected';

  @override
  String legalProposalCharacterCount(int count) {
    return '$count/1000';
  }

  @override
  String legalDirectCount(int count) {
    return 'Direct inquiries: $count';
  }

  @override
  String get legalRequestsTitle => 'Professional requests';

  @override
  String get legalDirectInquiriesTitle => 'Direct inquiries';

  @override
  String get legalMyProposalsTitle => 'My proposals';

  @override
  String get legalMyProfileTitle => 'My professional profile';

  @override
  String get legalRequestsEmpty => 'No requests found';

  @override
  String get legalRequestsEmptyBody =>
      'New matching requests will appear here.';

  @override
  String get legalAllCategories => 'All specialties';

  @override
  String get legalAllGovernorates => 'All governorates';

  @override
  String get legalCategoryFilter => 'Specialty';

  @override
  String get legalUrgentOnly => 'Urgent only';

  @override
  String get legalUrgent => 'Urgent';

  @override
  String get legalNormal => 'Normal';

  @override
  String get legalVerifyToView => 'Verify your identity to submit a proposal';

  @override
  String get legalVerifyDetailsBody =>
      'You can view the consultation description; professional credential verification is required to submit a proposal.';

  @override
  String get legalDirectNoQuota =>
      'Direct inquiries do not use your proposal allowance.';

  @override
  String get legalRequestDetailsTitle => 'Request details';

  @override
  String get legalProposalTitle => 'Send a proposal';

  @override
  String get legalProposalMessage => 'Proposal message';

  @override
  String get legalProposalConsent =>
      'I agree to share my name, experience, rating and phone with the pharmacy owner.';

  @override
  String get legalQuotaUsesFree => 'This will use one free proposal.';

  @override
  String get legalQuotaUsesSubscription =>
      'This will use one subscription proposal.';

  @override
  String get legalSendProposal => 'Send proposal';

  @override
  String get legalAccept => 'Accept and propose';

  @override
  String get legalDecline => 'Decline';

  @override
  String get legalProposalSent => 'Proposal sent';

  @override
  String get legalDeclinedSuccess => 'Inquiry declined';

  @override
  String get legalViewPlans => 'View plans';

  @override
  String get legalProposalsEmpty => 'No proposals yet';

  @override
  String get legalProposalsEmptyBody =>
      'Your submitted proposals will appear here.';

  @override
  String get legalStatusSubmitted => 'Submitted';

  @override
  String get legalStatusChosen => 'Chosen';

  @override
  String get legalStatusRejected => 'Not chosen';

  @override
  String get legalStatusWithdrawn => 'Withdrawn';

  @override
  String get legalStatusDeclined => 'Declined';

  @override
  String get legalWithdraw => 'Withdraw proposal';

  @override
  String get legalMatchTitle => 'Professional consultation match';

  @override
  String get legalOwnerPhone => 'Owner phone';

  @override
  String get legalCallPhone => 'Call';

  @override
  String get legalCopyPhone => 'Copy';

  @override
  String get legalPhoneCopied => 'Phone copied';

  @override
  String legalPharmacyLabel(String name) {
    return 'Pharmacy: $name';
  }

  @override
  String get legalAttachmentsTitle => 'Case attachments';

  @override
  String legalAttachmentPage(int page) {
    return 'Page $page';
  }

  @override
  String get legalNoAttachments => 'No attachments';

  @override
  String get legalAttachmentsBackendUnavailable =>
      'Attachments cannot be loaded by this app contract yet.';

  @override
  String get legalPublicPreview => 'Public profile preview';

  @override
  String get legalLockedBarFields =>
      'Verified professional credential details (changes require a new verification request)';

  @override
  String legalRateValue(int rate) {
    return '$rate EGP/hour';
  }

  @override
  String get legalReceivedReviews => 'Received reviews';

  @override
  String get legalNoReviewComment => 'No written comment';

  @override
  String get legalPlansTitle => 'Consultant plans';

  @override
  String get legalPlansManual =>
      'These plans are placeholders. Activation is currently handled manually.';

  @override
  String legalPlanDetails(int proposals, int days) {
    return '$proposals proposals for $days days';
  }

  @override
  String get legalLoadMore => 'Load more';

  @override
  String get legalSave => 'Save changes';

  @override
  String get legalServiceForbidden =>
      'You cannot access this professional request.';

  @override
  String get legalServiceNotVerified => 'Verify your identity first.';

  @override
  String get legalServiceCredentialExpired =>
      'Renew your professional credential verification to propose.';

  @override
  String get legalServiceSuspended => 'Your consultant profile is suspended.';

  @override
  String get legalServiceRequestNotFound => 'This request could not be found.';

  @override
  String get legalServiceRequestNotOpen => 'This request is no longer open.';

  @override
  String get legalServiceRequestExpired => 'This request has expired.';

  @override
  String get legalServiceInvalidState =>
      'This action is not available in the current state.';

  @override
  String get legalServiceInvalidProposal =>
      'Enter a clear proposal of up to 1,000 characters using supported text and punctuation.';

  @override
  String get legalServiceAlreadyProposed =>
      'You already proposed for this request.';

  @override
  String get legalServiceCannotProposeOwn =>
      'You cannot propose for your own request.';

  @override
  String get legalServiceProposalLimit =>
      'This request has reached its proposal limit.';

  @override
  String get legalServiceQuotaExhausted =>
      'Your proposal allowance is exhausted. Review the available plans.';

  @override
  String get legalServiceProposalNotFound =>
      'This proposal could not be found.';

  @override
  String get notificationCategoryLegalRequests => 'New professional requests';

  @override
  String get notificationCategoryLegalUpdates =>
      'Professional consultation updates';

  @override
  String get notificationLegalRequestTitle => 'New professional request';

  @override
  String get notificationLegalProposalTitle => 'Professional proposal update';

  @override
  String get notificationLegalReviewTitle => 'New professional review';

  @override
  String get notificationConsultantVerificationTitle =>
      'Professional consultant verification';

  @override
  String get notificationLegalGenericBody =>
      'Open MedArkan to view the update.';

  @override
  String get legalOwnerHomeTitle => 'Professional consultation';

  @override
  String get legalOwnerHomeSubtitle =>
      'Request professional help or browse available consultants.';

  @override
  String get legalOwnerSelectPharmacy =>
      'Choose the pharmacy associated with this consultation.';

  @override
  String get legalOwnerVerifyPharmacy => 'Verify a pharmacy first';

  @override
  String get legalOwnerVerifyPharmacyBody =>
      'A verified pharmacy is required to create a professional consultation.';

  @override
  String legalOwnerLimits(int daily, int open) {
    return 'Requests today: $daily; open requests available: $open';
  }

  @override
  String get legalOwnerNewRequest => 'New consultation';

  @override
  String get legalOwnerCategoryHelper =>
      'Choose the professional specialty closest to your consultation topic.';

  @override
  String get legalSpecialtyPharmacyLicensing =>
      'Pharmacy licensing and regulation';

  @override
  String get legalSpecialtyInspections =>
      'Inspections and administrative reports';

  @override
  String get legalSpecialtyLeaseProperty => 'Lease and property';

  @override
  String get legalSpecialtyEmploymentLabor => 'Employment and labor';

  @override
  String get legalSpecialtyCompanies => 'Companies and partnerships';

  @override
  String get legalSpecialtyTaxInsurance => 'Tax and insurance';

  @override
  String get legalSpecialtyCommercialDisputes =>
      'Commercial disputes and compensation';

  @override
  String get legalSpecialtyDrugLaw =>
      'Medicine regulation and criminal matters';

  @override
  String get legalSpecialtyGeneralCivil => 'General civil matters';

  @override
  String get legalSpecialtyCvWriting => 'CV writing';

  @override
  String get legalSpecialtyCareerAdvice => 'Career advice';

  @override
  String get legalSpecialtyOther => 'Other';

  @override
  String get legalOwnerMyRequests => 'My consultations';

  @override
  String get legalDirectoryTitle => 'Consultant directory';

  @override
  String get legalDirectoryEmpty => 'No consultants found';

  @override
  String get legalOwnerUrgentExplanation =>
      'Urgent is for matters such as an unannounced inspection or an urgent administrative report.';

  @override
  String get legalOwnerTitle => 'Title';

  @override
  String get legalOwnerTitleHint =>
      'Example: Review a pharmacy lease agreement';

  @override
  String get legalOwnerTitleLengthError =>
      'Enter a clear title of at least 5 characters.';

  @override
  String get legalOwnerDescription => 'Description';

  @override
  String get legalOwnerDescriptionHint =>
      'Explain the issue and your desired outcome without adding personal data.';

  @override
  String get legalOwnerDescriptionLengthError =>
      'Enter enough detail using at least 20 characters.';

  @override
  String get legalOwnerPrivacyWarning =>
      'Do not include national IDs, phone numbers, or unnecessary personal data.';

  @override
  String get legalOwnerContactPhoneOptional => 'Contact phone (optional)';

  @override
  String get legalOwnerContactPhoneHint => 'Example: 01012345678';

  @override
  String get legalOwnerPublishDisabledHint =>
      'Complete the consultation details and choose a verified pharmacy to submit.';

  @override
  String get legalOwnerAttachments => 'Attachments (optional, up to 8 images)';

  @override
  String get legalOwnerAttachmentPickerHint =>
      'Take a photo or choose images from your gallery (optional).';

  @override
  String get legalOwnerAttachmentCamera => 'Take a photo with camera';

  @override
  String get legalOwnerAttachmentCameraBody =>
      'Capture one document now and make sure its text is clear.';

  @override
  String get legalOwnerAttachmentGallery => 'Choose images from gallery';

  @override
  String get legalOwnerAttachmentGalleryBody =>
      'Choose one or more images saved on your phone.';

  @override
  String get legalOwnerAttachmentSourceTitle => 'Add attachments';

  @override
  String get legalOwnerAttachmentSourceBody =>
      'Choose an image source. You can review and remove images before publishing.';

  @override
  String get legalOwnerPreparingAttachments => 'Uploading images…';

  @override
  String get legalOwnerNoAttachmentsSelected => 'No images were selected.';

  @override
  String legalOwnerAttachmentsReady(int count) {
    return '$count image(s) added. Review them before publishing.';
  }

  @override
  String get legalOwnerAttachmentPickError =>
      'Could not open the camera or gallery. Check permissions and try again.';

  @override
  String get legalOwnerAttachmentCompressionError =>
      'One or more images could not be prepared. Choose another image and try again.';

  @override
  String get legalOwnerImagePickerDependency =>
      'Gallery support requires the proposed image_picker dependency.';

  @override
  String get legalOwnerPublish => 'Publish request';

  @override
  String get legalOwnerPublishSuccess =>
      'Consultation request submitted successfully.';

  @override
  String get legalOwnerRequestsFilterAll => 'All consultations';

  @override
  String get legalOwnerRequestsFilterOpen => 'Open';

  @override
  String get legalOwnerRequestsFilterCancelled => 'Cancelled';

  @override
  String get legalOwnerRequestsFilterExpired => 'Expired';

  @override
  String get legalOwnerRequestsFilterEmptyTitle =>
      'No consultations in this status';

  @override
  String get legalOwnerRequestsFilterEmptyBody =>
      'Try choosing another status.';

  @override
  String get legalOwnerStatusOpen => 'Open';

  @override
  String get legalOwnerStatusMatched => 'Matched';

  @override
  String get legalOwnerStatusCompleted => 'Completed';

  @override
  String get legalOwnerStatusCancelled => 'Cancelled';

  @override
  String get legalOwnerStatusExpired => 'Expired';

  @override
  String get legalOwnerOpenStep => 'Receiving proposals';

  @override
  String get legalOwnerMatchedStep => 'Contacts exchanged';

  @override
  String get legalOwnerCompletedStep => 'Ready for review';

  @override
  String get legalOwnerProposals => 'Consultation applicants';

  @override
  String get legalOwnerTrackingTitle => 'Request progress';

  @override
  String get legalOwnerProposalsHelper =>
      'Review applicants and choose the best consultant for your request.';

  @override
  String get legalOwnerProposalsEmpty =>
      'No proposals yet. New proposals will appear here.';

  @override
  String legalOwnerAttachmentCount(int count) {
    return '$count attachment(s)';
  }

  @override
  String get legalOwnerYears => 'years';

  @override
  String get legalNoRatings => 'No ratings yet';

  @override
  String get legalNewConsultant => 'New';

  @override
  String get legalOwnerChoose => 'Choose consultant';

  @override
  String get legalOwnerShortlist => 'Add to shortlist';

  @override
  String get legalOwnerShortlistSuccess => 'Proposal added to the shortlist';

  @override
  String get legalOwnerChooseWarning =>
      'Choosing closes this request and exchanges contact information with the consultant.';

  @override
  String get legalOwnerCancel => 'Cancel request';

  @override
  String get legalOwnerCancelWarning =>
      'Cancellation closes the request and rejects its pending proposals.';

  @override
  String get legalOwnerRefresh => 'Refresh';

  @override
  String get legalOwnerMarkDone => 'Consultation done';

  @override
  String get legalOwnerReviewTitle => 'Review the consultation';

  @override
  String get legalOwnerReviewComment => 'Comment';

  @override
  String get legalOwnerSubmitReview => 'Submit review';

  @override
  String get legalOwnerSendInquiry => 'Send an inquiry';

  @override
  String get navHome => 'Home';

  @override
  String get navJobs => 'Jobs';

  @override
  String get navUrgent => 'Urgent';

  @override
  String get navProfile => 'Profile';

  @override
  String get deleteAccountTitle => 'Delete Account';

  @override
  String get deleteAccountConfirmTitle => 'Confirm Account Deletion';

  @override
  String get deleteAccountConfirmMessage =>
      'Are you sure you want to permanently delete your account? All your personal data, records, and verification files will be deleted and this action cannot be undone.';

  @override
  String get deleteAccountButton => 'Delete Account Permanently';

  @override
  String get deleteAccountSuccess => 'Account deleted successfully';

  @override
  String get deleteAccountError =>
      'Failed to delete account, please try again later';

  @override
  String get profileTitle => 'My Account';

  @override
  String get profilePersonalDetails => 'Personal Details';

  @override
  String get supportTitle => 'Help & support';

  @override
  String get supportSubtitle =>
      'Choose the easiest way to contact the MedArkan support team.';

  @override
  String get supportWhatsApp => 'WhatsApp';

  @override
  String get supportEmail => 'Email';

  @override
  String get supportWhatsAppUnavailable => 'WhatsApp could not be opened.';

  @override
  String get supportEmailUnavailable => 'No email application is available.';

  @override
  String get profileRoles => 'Registered Roles';

  @override
  String get profilePreferences => 'App preferences';

  @override
  String get profileLanguage => 'App language';

  @override
  String get profileLanguageArabic => 'العربية';

  @override
  String get profileLanguageEnglish => 'English';

  @override
  String get profileTheme => 'App appearance';

  @override
  String get profileThemeSystem => 'Use device setting';

  @override
  String get profileThemeLight => 'Light';

  @override
  String get profileThemeDark => 'Dark';

  @override
  String get urgentFilterAll => 'All';

  @override
  String get urgentFilterChosen => 'Selected';

  @override
  String get urgentFilterPending => 'Pending';

  @override
  String get urgentChosenBadge => 'You were selected for this coverage';

  @override
  String get urgentAvailableRequestsTab => 'Available Requests';

  @override
  String get urgentMyResponsesTab => 'My Responses';

  @override
  String get urgentResponsesEmptyTitle => 'No responses yet';

  @override
  String get urgentResponsesEmptyBody =>
      'Your responses to urgent coverage requests will appear here.';

  @override
  String get urgentResponsesFilteredEmptyTitle => 'No matching responses';

  @override
  String get urgentResponsesFilteredEmptyBody =>
      'Try choosing another filter to see your responses.';

  @override
  String get urgentWithdrawConfirmTitle => 'Withdraw response?';

  @override
  String get urgentWithdrawConfirmBody =>
      'Are you sure you want to withdraw your response? The pharmacy will be notified.';

  @override
  String get urgentMyResponsesSectionTitle => 'My Urgent Responses';

  @override
  String get urgentBrowseAction => 'Browse urgent requests';

  @override
  String get urgentViewAllResponses => 'View all responses';

  @override
  String get urgentResponseProgressTitle => 'Response progress';

  @override
  String get urgentResponseSentStep => 'Response sent';

  @override
  String get urgentResponseReviewStep => 'Pharmacy review';

  @override
  String get urgentResponseResultStep => 'Result';

  @override
  String get urgentResponseSentHint =>
      'The request owner received your response and is reviewing it.';

  @override
  String get urgentResponseChosenHint =>
      'The request owner selected you for this urgent coverage.';

  @override
  String get urgentResponseRejectedHint =>
      'The request owner selected another pharmacist for this coverage.';

  @override
  String get urgentResponseWithdrawnHint =>
      'Your response was withdrawn from this request.';

  @override
  String get plansTitle => 'My plans';

  @override
  String get plansSubtitle =>
      'Track your plans and choose what fits your usage.';

  @override
  String get plansCurrentTitle => 'Active plans';

  @override
  String get plansAvailableTitle => 'Plans available to you';

  @override
  String get plansNoActive =>
      'You have no active paid plan. Your role\'s base free allowance is still available.';

  @override
  String get plansNoAvailable =>
      'No additional plans are available for this account yet.';

  @override
  String get plansViewAll => 'View plans and upgrade';

  @override
  String get plansUpgrade => 'Upgrade plan';

  @override
  String get plansSubscribe => 'Choose plan';

  @override
  String plansActiveCount(int count) {
    return 'You have $count active plans';
  }

  @override
  String get planUsageTitle => 'My plan usage';

  @override
  String planUsageTotal(int used, int total) {
    return 'Total usage: $used of $total';
  }

  @override
  String planApplicationsUsage(int used, int total) {
    return 'Job applications: $used of $total used';
  }

  @override
  String planUrgentUsage(int used, int total) {
    return 'Urgent requests: $used of $total used';
  }

  @override
  String planProposalsUsage(int used, int total) {
    return 'Consultation proposals: $used of $total used';
  }

  @override
  String planEndsOn(String date) {
    return 'Ends on $date';
  }

  @override
  String planDurationDays(int count) {
    return 'Valid for $count days';
  }

  @override
  String planPrice(String price) {
    return 'EGP $price';
  }

  @override
  String planApplicationsFeature(int count) {
    return '$count job applications';
  }

  @override
  String planUrgentFeature(int count) {
    return '$count urgent coverage requests';
  }

  @override
  String planProposalsFeature(int count) {
    return '$count consultation proposals';
  }

  @override
  String planConsultationsFeature(int count) {
    return '$count professional consultations';
  }

  @override
  String planConsultationsUsage(int used, int limit) {
    return 'Professional consultations: $used of $limit';
  }

  @override
  String planRemainingApplications(int remaining, int total) {
    return '$remaining of $total applications left';
  }

  @override
  String planRemainingUrgent(int remaining, int total) {
    return '$remaining of $total urgent requests left';
  }

  @override
  String planRemainingProposals(int remaining, int total) {
    return '$remaining of $total proposals left';
  }

  @override
  String get planPaymentSuccess =>
      'Payment confirmed and your plan is now active.';

  @override
  String get planPaymentPending =>
      'Payment is pending confirmation. Your plan will appear once confirmed.';

  @override
  String get planPaymentFailed =>
      'Plan payment could not be completed. Please try again.';

  @override
  String get plansLoadError =>
      'Plans could not be loaded. Check your connection and try again.';

  @override
  String get applicationsQuotaAction => 'Manage my plan';

  @override
  String get jobLocationSectionTitle => 'Job location';

  @override
  String get jobGovernorateFromPharmacy =>
      'The governorate is taken from the selected pharmacy\'s verified details.';

  @override
  String get jobCenterLabel => 'City or district';

  @override
  String get jobAreaLabel => 'Area';

  @override
  String get locationOtherCenterOption => 'Another center or city...';

  @override
  String get locationOtherAreaOption => 'Another area...';

  @override
  String get locationCustomCenterLabel => 'Center or city name';

  @override
  String get locationCustomCenterHint => 'Enter the missing center or city';

  @override
  String get locationCustomAreaLabel => 'Area name';

  @override
  String get locationCustomAreaHint => 'Enter the missing area';

  @override
  String get jobStreetNeighborhoodLabel => 'Street or neighborhood';

  @override
  String get jobStreetNeighborhoodHint =>
      'Example: El Tayaran Street or the seventh district';

  @override
  String get jobErrorLocationDetails =>
      'Select the city and area, then enter the street or neighborhood.';

  @override
  String get jobQuestionsSectionTitle => 'Application questions';

  @override
  String get jobQuestionsHelper =>
      'Optional. Applicants must answer every question you add.';

  @override
  String get jobQuestionScheduledMaterials =>
      'Do you agree to work in a pharmacy that handles scheduled medicines?';

  @override
  String get jobQuestionWorkUnderPressure => 'Can you work under pressure?';

  @override
  String get jobQuestionStartAvailability => 'When can you start work?';

  @override
  String get jobQuestionAddAction => 'Add a question';

  @override
  String get jobQuestionAddTitle => 'New application question';

  @override
  String get jobQuestionLabel => 'Question';

  @override
  String get jobQuestionRemoveAction => 'Remove question';

  @override
  String get applicationsQuestionsRequired =>
      'Answer the employer\'s questions';

  @override
  String get applicationsAnswersRequired =>
      'Answer every question before submitting.';

  @override
  String get applicationsAnswersTitle => 'Applicant answers';

  @override
  String get applicationsLatestTitle => 'Latest applications';

  @override
  String get applicationsLatestHelper =>
      'The latest applicants to your published jobs.';

  @override
  String get applicationsSortNewest => 'Newest';

  @override
  String get applicationsSortOldest => 'Oldest';

  @override
  String get privacyPolicyTitle => 'Privacy Policy';

  @override
  String get privacyPolicySubtitle =>
      'Learn how your data is protected inside the app';

  @override
  String get legalErrorAlreadyReviewed =>
      'You have already reviewed this consultation.';

  @override
  String get legalErrorReviewNotAllowed =>
      'Reviews are only allowed after the consultation is completed.';

  @override
  String get adminLegalTitle => 'Legal consultations';

  @override
  String get adminLegalRequesterTitle => 'Requester details';

  @override
  String get adminLegalAcceptAction => 'Accept consultation';

  @override
  String get adminLegalCompleteAction => 'Complete consultation';

  @override
  String get adminLegalCompleteConfirm =>
      'Did you contact the requester and finish the consultation? A rating notification will be sent to them.';

  @override
  String get adminLegalAcceptedSuccess => 'Consultation accepted.';

  @override
  String get adminLegalCompletedSuccess =>
      'Consultation completed and rating prompt sent.';

  @override
  String get adminLegalEmptyTitle => 'No consultations';

  @override
  String get adminLegalEmptyBody =>
      'Published consultation requests will appear here.';

  @override
  String get adminLegalStatusAccepted => 'Accepted';

  @override
  String get adminLegalRatingTitle => 'Requester rating';

  @override
  String get legalOwnerFilterAll => 'All';

  @override
  String get legalOwnerReviewSubmitted => 'Your review has been submitted.';
}
