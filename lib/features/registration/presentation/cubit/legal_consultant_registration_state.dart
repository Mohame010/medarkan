import 'package:equatable/equatable.dart';
import 'package:medarkan/features/lookups/domain/entities/bar_branch.dart';
import 'package:medarkan/features/lookups/domain/entities/governorate.dart';
import 'package:medarkan/features/lookups/domain/entities/legal_specialty.dart';
import 'package:medarkan/features/registration/presentation/cubit/pharmacist_registration_state.dart';

class LegalConsultantRegistrationState extends Equatable {
  const LegalConsultantRegistrationState({
    this.status = RegistrationFormStatus.initial,
    this.governorates = const [],
    this.barBranches = const [],
    this.specialties = const [],
    this.selectedGovernorate,
    this.selectedBarBranch,
    this.selectedGrade,
    this.selectedYear,
    this.selectedSpecialtyCodes = const {},
    this.consent = false,
    this.fieldErrors = const {},
    this.errorCode,
  });

  final RegistrationFormStatus status;
  final List<Governorate> governorates;
  final List<BarBranch> barBranches;
  final List<LegalSpecialty> specialties;
  final Governorate? selectedGovernorate;
  final BarBranch? selectedBarBranch;
  final String? selectedGrade;
  final int? selectedYear;
  final Set<String> selectedSpecialtyCodes;
  final bool consent;
  final Map<String, String> fieldErrors;
  final String? errorCode;

  bool get isLoading =>
      status == RegistrationFormStatus.loadingLookups ||
      status == RegistrationFormStatus.submitting;

  LegalConsultantRegistrationState copyWith({
    RegistrationFormStatus? status,
    List<Governorate>? governorates,
    List<BarBranch>? barBranches,
    List<LegalSpecialty>? specialties,
    Governorate? Function()? selectedGovernorate,
    BarBranch? Function()? selectedBarBranch,
    String? Function()? selectedGrade,
    int? Function()? selectedYear,
    Set<String>? selectedSpecialtyCodes,
    bool? consent,
    Map<String, String>? fieldErrors,
    String? Function()? errorCode,
  }) => LegalConsultantRegistrationState(
    status: status ?? this.status,
    governorates: governorates ?? this.governorates,
    barBranches: barBranches ?? this.barBranches,
    specialties: specialties ?? this.specialties,
    selectedGovernorate: selectedGovernorate == null
        ? this.selectedGovernorate
        : selectedGovernorate(),
    selectedBarBranch: selectedBarBranch == null
        ? this.selectedBarBranch
        : selectedBarBranch(),
    selectedGrade: selectedGrade == null ? this.selectedGrade : selectedGrade(),
    selectedYear: selectedYear == null ? this.selectedYear : selectedYear(),
    selectedSpecialtyCodes:
        selectedSpecialtyCodes ?? this.selectedSpecialtyCodes,
    consent: consent ?? this.consent,
    fieldErrors: fieldErrors ?? this.fieldErrors,
    errorCode: errorCode == null ? this.errorCode : errorCode(),
  );

  @override
  List<Object?> get props => [
    status,
    governorates,
    barBranches,
    specialties,
    selectedGovernorate,
    selectedBarBranch,
    selectedGrade,
    selectedYear,
    selectedSpecialtyCodes,
    consent,
    fieldErrors,
    errorCode,
  ];
}
