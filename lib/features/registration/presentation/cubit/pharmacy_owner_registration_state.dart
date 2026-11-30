import 'package:equatable/equatable.dart';
import 'package:medarkan/features/lookups/domain/entities/governorate.dart';
import 'package:medarkan/features/registration/presentation/cubit/pharmacist_registration_state.dart';

class PharmacyOwnerRegistrationState extends Equatable {
  const PharmacyOwnerRegistrationState({
    this.status = RegistrationFormStatus.initial,
    this.governorates = const [],
    this.selectedGovernorate,
    this.pharmacyNameError,
    this.licenseHolderNameError,
    this.managerNameError,
    this.licenseNumberError,
    this.governorateError,
    this.addressError,
    this.phoneError,
    this.errorMessage,
  });

  final RegistrationFormStatus status;
  final List<Governorate> governorates;
  final Governorate? selectedGovernorate;

  final String? pharmacyNameError;
  final String? licenseHolderNameError;
  final String? managerNameError;
  final String? licenseNumberError;
  final String? governorateError;
  final String? addressError;
  final String? phoneError;
  final String? errorMessage;

  bool get isLoading =>
      status == RegistrationFormStatus.loadingLookups ||
      status == RegistrationFormStatus.submitting;

  PharmacyOwnerRegistrationState copyWith({
    RegistrationFormStatus? status,
    List<Governorate>? governorates,
    Governorate? Function()? selectedGovernorate,
    String? Function()? pharmacyNameError,
    String? Function()? licenseHolderNameError,
    String? Function()? managerNameError,
    String? Function()? licenseNumberError,
    String? Function()? governorateError,
    String? Function()? addressError,
    String? Function()? phoneError,
    String? Function()? errorMessage,
  }) {
    return PharmacyOwnerRegistrationState(
      status: status ?? this.status,
      governorates: governorates ?? this.governorates,
      selectedGovernorate: selectedGovernorate != null
          ? selectedGovernorate()
          : this.selectedGovernorate,
      pharmacyNameError: pharmacyNameError != null
          ? pharmacyNameError()
          : this.pharmacyNameError,
      licenseHolderNameError: licenseHolderNameError != null
          ? licenseHolderNameError()
          : this.licenseHolderNameError,
      managerNameError: managerNameError != null
          ? managerNameError()
          : this.managerNameError,
      licenseNumberError: licenseNumberError != null
          ? licenseNumberError()
          : this.licenseNumberError,
      governorateError: governorateError != null
          ? governorateError()
          : this.governorateError,
      addressError: addressError != null ? addressError() : this.addressError,
      phoneError: phoneError != null ? phoneError() : this.phoneError,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    governorates,
    selectedGovernorate,
    pharmacyNameError,
    licenseHolderNameError,
    managerNameError,
    licenseNumberError,
    governorateError,
    addressError,
    phoneError,
    errorMessage,
  ];
}
