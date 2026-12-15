import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/utils/phone_normalizer.dart';
import 'package:medarkan/features/lookups/domain/entities/governorate.dart';
import 'package:medarkan/features/lookups/domain/entities/university.dart';
import 'package:medarkan/features/lookups/domain/usecases/get_governorates_use_case.dart';
import 'package:medarkan/features/lookups/domain/usecases/get_universities_use_case.dart';
import 'package:medarkan/features/onboarding/domain/entities/user_role.dart';
import 'package:medarkan/features/registration/domain/entities/registration_draft.dart';
import 'package:medarkan/features/registration/domain/usecases/clear_registration_draft_use_case.dart';
import 'package:medarkan/features/registration/domain/usecases/prepare_registration_use_case.dart';
import 'package:medarkan/features/registration/presentation/cubit/pharmacist_registration_state.dart';
import 'package:medarkan/features/registration/domain/entities/registration_otp_method.dart';

class PharmacistRegistrationCubit extends Cubit<PharmacistRegistrationState> {
  PharmacistRegistrationCubit({
    required GetGovernoratesUseCase getGovernoratesUseCase,
    required GetUniversitiesUseCase getUniversitiesUseCase,
    required PrepareRegistrationUseCase prepareRegistrationUseCase,
    required ClearRegistrationDraftUseCase clearRegistrationDraftUseCase,
  }) : _getGovernoratesUseCase = getGovernoratesUseCase,
       _getUniversitiesUseCase = getUniversitiesUseCase,
       _prepareRegistrationUseCase = prepareRegistrationUseCase,
       _clearRegistrationDraftUseCase = clearRegistrationDraftUseCase,
       super(const PharmacistRegistrationState()) {
    loadLookups();
  }

  final GetGovernoratesUseCase _getGovernoratesUseCase;
  final GetUniversitiesUseCase _getUniversitiesUseCase;
  final PrepareRegistrationUseCase _prepareRegistrationUseCase;
  final ClearRegistrationDraftUseCase _clearRegistrationDraftUseCase;

  Future<void> loadLookups() async {
    emit(state.copyWith(status: RegistrationFormStatus.loadingLookups));

    final govResult = await _getGovernoratesUseCase();
    final uniResult = await _getUniversitiesUseCase();
    if (isClosed) return;

    if (govResult.isSuccess && uniResult.isSuccess) {
      emit(
        state.copyWith(
          status: RegistrationFormStatus.ready,
          governorates: govResult.dataOrNull ?? const [],
          universities: uniResult.dataOrNull ?? const [],
        ),
      );
    } else {
      emit(
        state.copyWith(
          status: RegistrationFormStatus.failure,
          errorMessage: () =>
              govResult.failureOrNull?.message ??
              uniResult.failureOrNull?.message ??
              'Failed to load data',
        ),
      );
    }
  }

  void selectGovernorate(Governorate? gov) {
    emit(
      state.copyWith(
        selectedGovernorate: () => gov,
        governorateError: () => null,
      ),
    );
  }

  void selectUniversity(University? uni) {
    emit(
      state.copyWith(
        selectedUniversity: () => uni,
        universityError: () => null,
      ),
    );
  }

  void selectGraduationYear(int? year) {
    emit(
      state.copyWith(selectedGraduationYear: () => year, yearError: () => null),
    );
  }

  void clearDraft() {
    _clearRegistrationDraftUseCase();
  }

  /// Clears the error for [field] if the new [value] passes its own validation.
  /// Call this from onChanged to give live positive feedback only.
  void clearFieldErrorIfValid(String field, String value) {
    switch (field) {
      case 'name':
        final trimmed = value.trim();
        final parts = trimmed.split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
        if (parts.length >= 3 && trimmed.length >= 6) {
          emit(state.copyWith(nameError: () => null));
        }
      case 'phone':
        if (PhoneNormalizer.normalize(value) != null) {
          emit(state.copyWith(phoneError: () => null));
        }
    }
  }

  /// Validates all fields and emits errors. Returns true if valid.
  bool validateFields({required String fullName, required String rawPhone}) {
    final trimmedName = fullName.trim();
    final normalizedPhone = PhoneNormalizer.normalize(rawPhone);

    String? nameErr;
    String? phoneErr;
    String? govErr;
    String? uniErr;
    String? yearErr;

    final parts = trimmedName.split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    if (parts.length < 3 || trimmedName.length < 6) {
      nameErr = 'validationNameMinWords';
    }

    if (normalizedPhone == null) {
      phoneErr = 'validationPhoneInvalid';
    }

    if (state.selectedGovernorate == null) {
      govErr = 'validationRequiredField';
    }

    if (state.selectedUniversity == null) {
      uniErr = 'validationRequiredField';
    }

    final currentYear = DateTime.now().year;
    if (state.selectedGraduationYear == null ||
        state.selectedGraduationYear! < 1960 ||
        state.selectedGraduationYear! > currentYear) {
      yearErr = 'validationYearInvalid';
    }

    final hasErrors =
        nameErr != null ||
        phoneErr != null ||
        govErr != null ||
        uniErr != null ||
        yearErr != null;

    emit(
      state.copyWith(
        nameError: () => nameErr,
        phoneError: () => phoneErr,
        governorateError: () => govErr,
        universityError: () => uniErr,
        yearError: () => yearErr,
      ),
    );

    return !hasErrors;
  }

  Future<bool> submit({
    required String fullName,
    required String rawPhone,
    String? email,
    RegistrationOtpMethod otpMethod = RegistrationOtpMethod.phone,
    String? password,
  }) async {
    final trimmedName = fullName.trim();
    final normalizedPhone = PhoneNormalizer.normalize(rawPhone);

    String? nameErr;
    String? phoneErr;
    String? govErr;
    String? uniErr;
    String? yearErr;

    final parts = trimmedName.split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    if (parts.length < 3 || trimmedName.length < 6) {
      nameErr = 'validationNameMinWords';
    }

    if (normalizedPhone == null) {
      phoneErr = 'validationPhoneInvalid';
    }

    if (state.selectedGovernorate == null) {
      govErr = 'validationRequiredField';
    }

    if (state.selectedUniversity == null) {
      uniErr = 'validationRequiredField';
    }

    final currentYear = DateTime.now().year;
    if (state.selectedGraduationYear == null ||
        state.selectedGraduationYear! < 1960 ||
        state.selectedGraduationYear! > currentYear) {
      yearErr = 'validationYearInvalid';
    }

    if (nameErr != null ||
        phoneErr != null ||
        govErr != null ||
        uniErr != null ||
        yearErr != null) {
      emit(
        state.copyWith(
          nameError: () => nameErr,
          phoneError: () => phoneErr,
          governorateError: () => govErr,
          universityError: () => uniErr,
          yearError: () => yearErr,
        ),
      );
      return false;
    }

    emit(
      state.copyWith(
        status: RegistrationFormStatus.submitting,
        nameError: () => null,
        phoneError: () => null,
        governorateError: () => null,
        universityError: () => null,
        yearError: () => null,
        errorMessage: () => null,
      ),
    );

    final draft = PractitionerDraft(
      phone: normalizedPhone!,
      role: UserRole.pharmacist,
      fullName: trimmedName,
      governorateId: state.selectedGovernorate!.id,
      universityId: state.selectedUniversity!.id,
      graduationYear: state.selectedGraduationYear!,
      email: email?.trim().toLowerCase(),
      otpMethod: otpMethod,
      password: password,
    );

    final result = await _prepareRegistrationUseCase(draft);
    if (isClosed) return false;

    if (result.isSuccess) {
      emit(state.copyWith(status: RegistrationFormStatus.success));
      return true;
    } else {
      final failure = result.failureOrNull;
      emit(
        state.copyWith(
          status: RegistrationFormStatus.failure,
          phoneError: () => failure?.code == 'already_registered'
              ? 'already_registered'
              : null,
          errorMessage: () =>
              failure?.code == 'already_registered' ? null : failure?.message,
        ),
      );
      return false;
    }
  }
}
