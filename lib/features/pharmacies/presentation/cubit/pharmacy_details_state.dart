import 'package:equatable/equatable.dart';
import 'package:medarkan/features/lookups/domain/entities/governorate.dart';
import 'package:medarkan/features/pharmacies/domain/entities/pharmacy.dart';
import 'package:medarkan/features/pharmacies/domain/entities/pharmacy_verification.dart';

enum PharmacyDetailsStatus {
  initial,
  loading,
  loaded,
  refreshing,
  offline,
  failure,
}

enum PharmacyPrimaryAction { verify, resume, restart, none }

class PharmacyDetailsState extends Equatable {
  const PharmacyDetailsState({
    this.status = PharmacyDetailsStatus.initial,
    this.pharmacy,
    this.request,
    this.governorate,
    this.errorCode,
  });

  final PharmacyDetailsStatus status;
  final Pharmacy? pharmacy;
  final PharmacyVerificationRequest? request;
  final Governorate? governorate;
  final String? errorCode;

  bool get canEdit => pharmacy?.canEdit == true && request?.status != 'pending';
  bool get showReason =>
      request?.status == 'rejected' || request?.status == 'needs_resubmission';
  PharmacyPrimaryAction get primaryAction {
    if (pharmacy?.status == 'pending' || pharmacy?.status == 'verified') {
      return PharmacyPrimaryAction.none;
    }
    return switch (request?.status) {
      'draft' => PharmacyPrimaryAction.resume,
      'rejected' || 'needs_resubmission' => PharmacyPrimaryAction.restart,
      _ => PharmacyPrimaryAction.verify,
    };
  }

  PharmacyDetailsState copyWith({
    PharmacyDetailsStatus? status,
    Pharmacy? Function()? pharmacy,
    PharmacyVerificationRequest? Function()? request,
    Governorate? Function()? governorate,
    String? Function()? errorCode,
  }) => PharmacyDetailsState(
    status: status ?? this.status,
    pharmacy: pharmacy == null ? this.pharmacy : pharmacy(),
    request: request == null ? this.request : request(),
    governorate: governorate == null ? this.governorate : governorate(),
    errorCode: errorCode == null ? this.errorCode : errorCode(),
  );

  @override
  List<Object?> get props => [
    status,
    pharmacy,
    request,
    governorate,
    errorCode,
  ];
}
