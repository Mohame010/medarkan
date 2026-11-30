import 'package:equatable/equatable.dart';
import 'package:medarkan/features/lookups/domain/entities/governorate.dart';
import 'package:medarkan/features/lookups/domain/entities/university.dart';

enum RegistrationFormStatus {
  initial,
  loadingLookups,
  ready,
  submitting,
  success,
  failure,
}

class PharmacistRegistrationState extends Equatable {
  const PharmacistRegistrationState({
    this.status = RegistrationFormStatus.initial,
    this.governorates = const [],
    this.universities = const [],
    this.selectedGovernorate,
    this.selectedUniversity,
    this.selectedGraduationYear,
    this.nameError,
    this.phoneError,
    this.governorateError,
    this.universityError,
    this.yearError,
    this.errorMessage,
  });

  final RegistrationFormStatus status;
  final List<Governorate> governorates;
  final List<University> universities;
  final Governorate? selectedGovernorate;
  final University? selectedUniversity;
  final int? selectedGraduationYear;

  final String? nameError;
  final String? phoneError;
  final String? governorateError;
  final String? universityError;
  final String? yearError;
  final String? errorMessage;

  bool get isLoading =>
      status == RegistrationFormStatus.loadingLookups ||
      status == RegistrationFormStatus.submitting;

  PharmacistRegistrationState copyWith({
    RegistrationFormStatus? status,
    List<Governorate>? governorates,
    List<University>? universities,
    Governorate? Function()? selectedGovernorate,
    University? Function()? selectedUniversity,
    int? Function()? selectedGraduationYear,
    String? Function()? nameError,
    String? Function()? phoneError,
    String? Function()? governorateError,
    String? Function()? universityError,
    String? Function()? yearError,
    String? Function()? errorMessage,
  }) {
    return PharmacistRegistrationState(
      status: status ?? this.status,
      governorates: governorates ?? this.governorates,
      universities: universities ?? this.universities,
      selectedGovernorate: selectedGovernorate != null
          ? selectedGovernorate()
          : this.selectedGovernorate,
      selectedUniversity: selectedUniversity != null
          ? selectedUniversity()
          : this.selectedUniversity,
      selectedGraduationYear: selectedGraduationYear != null
          ? selectedGraduationYear()
          : this.selectedGraduationYear,
      nameError: nameError != null ? nameError() : this.nameError,
      phoneError: phoneError != null ? phoneError() : this.phoneError,
      governorateError: governorateError != null
          ? governorateError()
          : this.governorateError,
      universityError: universityError != null
          ? universityError()
          : this.universityError,
      yearError: yearError != null ? yearError() : this.yearError,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    governorates,
    universities,
    selectedGovernorate,
    selectedUniversity,
    selectedGraduationYear,
    nameError,
    phoneError,
    governorateError,
    universityError,
    yearError,
    errorMessage,
  ];
}
