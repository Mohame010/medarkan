import 'package:equatable/equatable.dart';
import 'package:medarkan/features/lookups/domain/entities/governorate.dart';
import 'package:medarkan/features/pharmacies/domain/entities/pharmacy.dart';

enum PharmacyFormStatus {
  initial,
  loading,
  ready,
  submitting,
  locked,
  success,
  offline,
  failure,
}

class PharmacyFormState extends Equatable {
  const PharmacyFormState({
    this.status = PharmacyFormStatus.initial,
    this.pharmacy,
    this.governorates = const [],
    this.selectedGovernorateId,
    this.fieldErrors = const {},
    this.errorCode,
    this.savedPharmacyId,
  });

  final PharmacyFormStatus status;
  final Pharmacy? pharmacy;
  final List<Governorate> governorates;
  final int? selectedGovernorateId;
  final Map<String, String> fieldErrors;
  final String? errorCode;
  final String? savedPharmacyId;

  PharmacyFormState copyWith({
    PharmacyFormStatus? status,
    Pharmacy? Function()? pharmacy,
    List<Governorate>? governorates,
    int? Function()? selectedGovernorateId,
    Map<String, String>? fieldErrors,
    String? Function()? errorCode,
    String? Function()? savedPharmacyId,
  }) => PharmacyFormState(
    status: status ?? this.status,
    pharmacy: pharmacy == null ? this.pharmacy : pharmacy(),
    governorates: governorates ?? this.governorates,
    selectedGovernorateId: selectedGovernorateId == null
        ? this.selectedGovernorateId
        : selectedGovernorateId(),
    fieldErrors: fieldErrors ?? this.fieldErrors,
    errorCode: errorCode == null ? this.errorCode : errorCode(),
    savedPharmacyId: savedPharmacyId == null
        ? this.savedPharmacyId
        : savedPharmacyId(),
  );

  @override
  List<Object?> get props => [
    status,
    pharmacy,
    governorates,
    selectedGovernorateId,
    fieldErrors,
    errorCode,
    savedPharmacyId,
  ];
}
