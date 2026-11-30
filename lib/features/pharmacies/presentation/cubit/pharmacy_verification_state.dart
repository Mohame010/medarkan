import 'package:equatable/equatable.dart';
import 'package:medarkan/features/pharmacies/domain/entities/pharmacy.dart';
import 'package:medarkan/features/pharmacies/domain/entities/pharmacy_verification.dart';
import 'package:medarkan/features/verification/domain/entities/verification_slot_file.dart';

enum PharmacyVerificationStatus {
  initial,
  loading,
  ready,
  starting,
  codeReady,
  renewing,
  submitting,
  submitted,
  offline,
  failure,
}

enum EvidenceUploadStatus { captured, uploading, uploaded, failed }

class PharmacyVerificationState extends Equatable {
  const PharmacyVerificationState({
    this.status = PharmacyVerificationStatus.initial,
    this.pharmacy,
    this.request,
    this.session,
    this.profileName = '',
    this.relation = PharmacyApplicantRelation.licenseHolder,
    this.idType = PharmacyApplicantIdType.syndicateCard,
    this.applicantName = '',
    this.consent = false,
    this.files = const {},
    this.uploads = const {},
    this.errorCode,
    this.nameError,
    this.renewRequired = false,
  });

  final PharmacyVerificationStatus status;
  final Pharmacy? pharmacy;
  final PharmacyVerificationRequest? request;
  final PharmacyVerificationSession? session;
  final String profileName;
  final PharmacyApplicantRelation relation;
  final PharmacyApplicantIdType idType;
  final String applicantName;
  final bool consent;
  final Map<PharmacyEvidenceSlot, VerificationSlotFile> files;
  final Map<PharmacyEvidenceSlot, EvidenceUploadStatus> uploads;
  final String? errorCode;
  final String? nameError;
  final bool renewRequired;

  List<PharmacyEvidenceSlot> get slots =>
      PharmacyEvidenceSlot.forRelation(relation);
  bool get allUploaded =>
      slots.every((slot) => uploads[slot] == EvidenceUploadStatus.uploaded);

  PharmacyVerificationState copyWith({
    PharmacyVerificationStatus? status,
    Pharmacy? Function()? pharmacy,
    PharmacyVerificationRequest? Function()? request,
    PharmacyVerificationSession? Function()? session,
    String? profileName,
    PharmacyApplicantRelation? relation,
    PharmacyApplicantIdType? idType,
    String? applicantName,
    bool? consent,
    Map<PharmacyEvidenceSlot, VerificationSlotFile>? files,
    Map<PharmacyEvidenceSlot, EvidenceUploadStatus>? uploads,
    String? Function()? errorCode,
    String? Function()? nameError,
    bool? renewRequired,
  }) => PharmacyVerificationState(
    status: status ?? this.status,
    pharmacy: pharmacy == null ? this.pharmacy : pharmacy(),
    request: request == null ? this.request : request(),
    session: session == null ? this.session : session(),
    profileName: profileName ?? this.profileName,
    relation: relation ?? this.relation,
    idType: idType ?? this.idType,
    applicantName: applicantName ?? this.applicantName,
    consent: consent ?? this.consent,
    files: files ?? this.files,
    uploads: uploads ?? this.uploads,
    errorCode: errorCode == null ? this.errorCode : errorCode(),
    nameError: nameError == null ? this.nameError : nameError(),
    renewRequired: renewRequired ?? this.renewRequired,
  );

  @override
  List<Object?> get props => [
    status,
    pharmacy,
    request,
    session,
    profileName,
    relation,
    idType,
    applicantName,
    consent,
    files,
    uploads,
    errorCode,
    nameError,
    renewRequired,
  ];
}
