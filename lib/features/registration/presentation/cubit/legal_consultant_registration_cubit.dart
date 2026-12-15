import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/utils/phone_normalizer.dart';
import 'package:medarkan/features/jobs/domain/entities/job_validation.dart';
import 'package:medarkan/features/lookups/domain/entities/bar_branch.dart';
import 'package:medarkan/features/lookups/domain/entities/governorate.dart';
import 'package:medarkan/features/lookups/domain/entities/legal_specialty.dart';
import 'package:medarkan/features/lookups/domain/usecases/get_bar_branches_use_case.dart';
import 'package:medarkan/features/lookups/domain/usecases/get_governorates_use_case.dart';
import 'package:medarkan/features/lookups/domain/usecases/get_legal_specialties_use_case.dart';
import 'package:medarkan/features/registration/domain/entities/registration_draft.dart';
import 'package:medarkan/features/registration/domain/usecases/clear_registration_draft_use_case.dart';
import 'package:medarkan/features/registration/domain/usecases/prepare_registration_use_case.dart';
import 'package:medarkan/features/registration/presentation/cubit/legal_consultant_registration_state.dart';
import 'package:medarkan/features/registration/presentation/cubit/pharmacist_registration_state.dart';
import 'package:medarkan/features/registration/domain/entities/registration_otp_method.dart';

class LegalConsultantRegistrationCubit
    extends Cubit<LegalConsultantRegistrationState> {
  LegalConsultantRegistrationCubit({
    required GetGovernoratesUseCase getGovernorates,
    required GetBarBranchesUseCase getBarBranches,
    required GetLegalSpecialtiesUseCase getLegalSpecialties,
    required PrepareRegistrationUseCase prepareRegistration,
    required ClearRegistrationDraftUseCase clearDraft,
  }) : _getGovernorates = getGovernorates,
       _getBarBranches = getBarBranches,
       _getLegalSpecialties = getLegalSpecialties,
       _prepareRegistration = prepareRegistration,
       _clearDraft = clearDraft,
       super(const LegalConsultantRegistrationState()) {
    loadLookups();
  }

  static const grades = <String>[
    'under_training',
    'primary_courts',
    'appeal_courts',
    'cassation_courts',
  ];

  final GetGovernoratesUseCase _getGovernorates;
  final GetBarBranchesUseCase _getBarBranches;
  final GetLegalSpecialtiesUseCase _getLegalSpecialties;
  final PrepareRegistrationUseCase _prepareRegistration;
  final ClearRegistrationDraftUseCase _clearDraft;

  Future<void> loadLookups() async {
    emit(state.copyWith(status: RegistrationFormStatus.loadingLookups));
    final results = await Future.wait([
      _getGovernorates(),
      _getBarBranches(),
      _getLegalSpecialties(),
    ]);
    if (isClosed) return;
    if (results.every((result) => result.isSuccess)) {
      emit(
        state.copyWith(
          status: RegistrationFormStatus.ready,
          governorates: results[0].dataOrNull! as List<Governorate>,
          barBranches: results[1].dataOrNull! as List<BarBranch>,
          specialties: results[2].dataOrNull! as List<LegalSpecialty>,
        ),
      );
    } else {
      emit(
        state.copyWith(
          status: RegistrationFormStatus.failure,
          errorCode: () => 'unknown_reference',
        ),
      );
    }
  }

  void selectGovernorate(Governorate? value) => emit(
    state.copyWith(
      selectedGovernorate: () => value,
      fieldErrors: {...state.fieldErrors}..remove('governorate'),
    ),
  );
  void selectBarBranch(BarBranch? value) => emit(
    state.copyWith(
      selectedBarBranch: () => value,
      fieldErrors: {...state.fieldErrors}..remove('branch'),
    ),
  );
  void selectGrade(String value) => emit(
    state.copyWith(
      selectedGrade: () => value,
      fieldErrors: {...state.fieldErrors}..remove('grade'),
    ),
  );
  void selectYear(int? value) => emit(
    state.copyWith(
      selectedYear: () => value,
      fieldErrors: {...state.fieldErrors}..remove('year'),
    ),
  );
  void setConsent(bool value) => emit(
    state.copyWith(
      consent: value,
      fieldErrors: {...state.fieldErrors}..remove('consent'),
    ),
  );
  void toggleSpecialty(String code) {
    final next = {...state.selectedSpecialtyCodes};
    if (!next.remove(code) && next.length < 5) next.add(code);
    emit(
      state.copyWith(
        selectedSpecialtyCodes: next,
        fieldErrors: {...state.fieldErrors}..remove('specialties'),
      ),
    );
  }

  void clearDraft() => _clearDraft();

  Future<bool> submit({
    required String fullName,
    required String rawPhone,
    required String barNumber,
    required String bio,
    required String hourlyRateEgp,
    String? email,
    RegistrationOtpMethod otpMethod = RegistrationOtpMethod.phone,
    String? password,
  }) async {
    final errors = <String, String>{};
    final name = fullName.trim();
    final phone = PhoneNormalizer.normalize(rawPhone);
    final normalizedBarNumber = _normalizeDigits(barNumber).trim();
    final rate = int.tryParse(_normalizeDigits(hourlyRateEgp).trim());
    if (name.split(RegExp(r'\s+')).where((part) => part.isNotEmpty).length <
        4) {
      errors['name'] = 'invalid_name';
    }
    if (phone == null) {
      errors['phone'] = 'invalid_phone';
    }
    if (normalizedBarNumber.isEmpty) {
      errors['barNumber'] = 'invalid_bar_number';
    }
    if (state.selectedGovernorate == null) {
      errors['governorate'] = 'unknown_reference';
    }
    if (state.selectedBarBranch == null) {
      errors['branch'] = 'unknown_reference';
    }
    if (!grades.contains(state.selectedGrade)) {
      errors['grade'] = 'invalid_bar_grade';
    }
    final year = state.selectedYear;
    if (year == null || year < 1960 || year > DateTime.now().year) {
      errors['year'] = 'invalid_year';
    }
    if (state.selectedSpecialtyCodes.isEmpty ||
        state.selectedSpecialtyCodes.length > 5) {
      errors['specialties'] = 'invalid_specialties';
    }
    final cleanBio = bio.trim();
    if (cleanBio.length > 300) {
      errors['bio'] = 'invalid_bio';
    }
    if (JobValidation.containsContactInfo(cleanBio)) {
      errors['bio'] = 'contact_info_not_allowed';
    }
    if (rate == null || rate < 100 || rate > 10000) {
      errors['rate'] = 'invalid_rate';
    }
    if (!state.consent) {
      errors['consent'] = 'consent_required';
    }
    if (errors.isNotEmpty) {
      emit(state.copyWith(fieldErrors: errors));
      return false;
    }

    emit(
      state.copyWith(
        status: RegistrationFormStatus.submitting,
        fieldErrors: const {},
        errorCode: () => null,
      ),
    );
    final result = await _prepareRegistration(
      LegalConsultantDraft(
        phone: phone!,
        fullName: name,
        governorateId: state.selectedGovernorate!.id,
        barRegistrationNumber: normalizedBarNumber,
        barBranchId: state.selectedBarBranch!.id,
        barGrade: state.selectedGrade!,
        barFirstRegistrationYear: year!,
        specialties: state.selectedSpecialtyCodes.toList(growable: false),
        bio: cleanBio,
        hourlyRatePiasters: rate! * 100,
        consent: true,
        email: email?.trim().toLowerCase(),
        otpMethod: otpMethod,
        password: password,
      ),
    );
    if (isClosed) return false;
    emit(
      state.copyWith(
        status: result.isSuccess
            ? RegistrationFormStatus.success
            : RegistrationFormStatus.failure,
        errorCode: () => result.failureOrNull?.code,
      ),
    );
    return result.isSuccess;
  }

  static String _normalizeDigits(String value) {
    const arabic = '٠١٢٣٤٥٦٧٨٩';
    const eastern = '۰۱۲۳۴۵۶۷۸۹';
    return value.split('').map((character) {
      final a = arabic.indexOf(character);
      final e = eastern.indexOf(character);
      return a >= 0
          ? '$a'
          : e >= 0
          ? '$e'
          : character;
    }).join();
  }
}
