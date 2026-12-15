import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/utils/phone_normalizer.dart';
import 'package:medarkan/features/lookups/domain/entities/governorate.dart';
import 'package:medarkan/features/lookups/domain/usecases/get_governorates_use_case.dart';
import 'package:medarkan/features/registration/domain/entities/registration_draft.dart';
import 'package:medarkan/features/registration/domain/usecases/clear_registration_draft_use_case.dart';
import 'package:medarkan/features/registration/domain/usecases/prepare_registration_use_case.dart';
import 'package:medarkan/features/registration/presentation/cubit/pharmacist_registration_state.dart';
import 'package:medarkan/features/registration/presentation/cubit/pharmacy_owner_registration_state.dart';
import 'package:medarkan/features/registration/domain/entities/registration_otp_method.dart';

class PharmacyOwnerRegistrationCubit
    extends Cubit<PharmacyOwnerRegistrationState> {
  PharmacyOwnerRegistrationCubit({
    required GetGovernoratesUseCase getGovernoratesUseCase,
    required PrepareRegistrationUseCase prepareRegistrationUseCase,
    required ClearRegistrationDraftUseCase clearRegistrationDraftUseCase,
  }) : _getGovernoratesUseCase = getGovernoratesUseCase,
       _prepareRegistrationUseCase = prepareRegistrationUseCase,
       _clearRegistrationDraftUseCase = clearRegistrationDraftUseCase,
       super(const PharmacyOwnerRegistrationState()) {
    loadLookups();
  }

  final GetGovernoratesUseCase _getGovernoratesUseCase;
  final PrepareRegistrationUseCase _prepareRegistrationUseCase;
  final ClearRegistrationDraftUseCase _clearRegistrationDraftUseCase;

  Future<void> loadLookups() async {
    emit(state.copyWith(status: RegistrationFormStatus.loadingLookups));

    final govResult = await _getGovernoratesUseCase();
    if (isClosed) return;

    if (govResult.isSuccess) {
      emit(
        state.copyWith(
          status: RegistrationFormStatus.ready,
          governorates: govResult.dataOrNull ?? const [],
        ),
      );
    } else {
      emit(
        state.copyWith(
          status: RegistrationFormStatus.failure,
          errorMessage: () =>
              govResult.failureOrNull?.message ?? 'Failed to load governorates',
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

  void clearDraft() {
    _clearRegistrationDraftUseCase();
  }

  /// Clears the error for [field] if the new [value] passes its own validation.
  /// Call this from onChanged to give live positive feedback only (never penalise mid-typing).
  void clearFieldErrorIfValid(String field, String value) {
    switch (field) {
      case 'pharmacyName':
        final trimmed = value.trim();
        if (trimmed.length >= 3 && trimmed.length <= 100) {
          emit(state.copyWith(pharmacyNameError: () => null));
        }
      case 'licenseHolderName':
        final trimmed = value.trim();
        final parts = trimmed.split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
        if (parts.length >= 3 && trimmed.length >= 6) {
          emit(state.copyWith(licenseHolderNameError: () => null));
        }
      case 'managerName':
        final trimmed = value.trim();
        if (trimmed.isEmpty) {
          emit(state.copyWith(managerNameError: () => null));
          break;
        }
        final parts = trimmed.split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
        if (parts.length >= 3 && trimmed.length >= 6) {
          emit(state.copyWith(managerNameError: () => null));
        }
      case 'licenseNumber':
        final trimmed = value.trim();
        if (trimmed.length >= 2 && trimmed.length <= 50) {
          emit(state.copyWith(licenseNumberError: () => null));
        }
      case 'address':
        final trimmed = value.trim();
        if (trimmed.length >= 10 && trimmed.length <= 300) {
          emit(state.copyWith(addressError: () => null));
        }
      case 'phone':
        if (PhoneNormalizer.normalize(value) != null) {
          emit(state.copyWith(phoneError: () => null));
        }
    }
  }

  /// Validates all fields and emits errors. Returns true if valid.
  bool validateFields({
    required String pharmacyName,
    required String licenseHolderName,
    required String managerName,
    required String licenseNumber,
    required String address,
    required String rawPhone,
  }) {
    final trimmedPharmacyName = pharmacyName.trim();
    final trimmedHolderName = licenseHolderName.trim();
    final trimmedManagerName = managerName.trim();
    final trimmedLicenseNum = licenseNumber.trim();
    final trimmedAddress = address.trim();
    final normalizedPhone = PhoneNormalizer.normalize(rawPhone);

    String? pharmacyNameErr;
    String? holderNameErr;
    String? managerNameErr;
    String? licenseErr;
    String? govErr;
    String? addressErr;
    String? phoneErr;

    if (trimmedPharmacyName.length < 3 || trimmedPharmacyName.length > 100) {
      pharmacyNameErr = 'validationRequiredField';
    }

    final holderParts = trimmedHolderName
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty);
    if (holderParts.length < 3 || trimmedHolderName.length < 6) {
      holderNameErr = 'validationNameMinWords';
    }

    if (trimmedManagerName.isNotEmpty) {
      final managerParts = trimmedManagerName
          .split(RegExp(r'\s+'))
          .where((p) => p.isNotEmpty);
      if (managerParts.length < 3 || trimmedManagerName.length < 6) {
        managerNameErr = 'validationNameMinWords';
      }
    }

    if (trimmedLicenseNum.length < 2 || trimmedLicenseNum.length > 50) {
      licenseErr = 'validationLicenseInvalid';
    }

    if (state.selectedGovernorate == null) {
      govErr = 'validationRequiredField';
    }

    if (trimmedAddress.length < 10 || trimmedAddress.length > 300) {
      addressErr = 'validationAddressMinLength';
    }

    if (normalizedPhone == null) {
      phoneErr = 'validationPhoneInvalid';
    }

    final hasErrors =
        pharmacyNameErr != null ||
        holderNameErr != null ||
        managerNameErr != null ||
        licenseErr != null ||
        govErr != null ||
        addressErr != null ||
        phoneErr != null;

    emit(
      state.copyWith(
        pharmacyNameError: () => pharmacyNameErr,
        licenseHolderNameError: () => holderNameErr,
        managerNameError: () => managerNameErr,
        licenseNumberError: () => licenseErr,
        governorateError: () => govErr,
        addressError: () => addressErr,
        phoneError: () => phoneErr,
      ),
    );

    return !hasErrors;
  }

  Future<bool> submit({
    required String pharmacyName,
    required String licenseHolderName,
    required String managerName,
    required String licenseNumber,
    required String address,
    required String rawPhone,
    String? email,
    RegistrationOtpMethod otpMethod = RegistrationOtpMethod.phone,
    String? password,
  }) async {
    final trimmedPharmacyName = pharmacyName.trim();
    final trimmedHolderName = licenseHolderName.trim();
    final trimmedManagerName = managerName.trim();
    final trimmedLicenseNum = licenseNumber.trim();
    final trimmedAddress = address.trim();
    final normalizedPhone = PhoneNormalizer.normalize(rawPhone);

    if (!validateFields(
      pharmacyName: pharmacyName,
      licenseHolderName: licenseHolderName,
      managerName: managerName,
      licenseNumber: licenseNumber,
      address: address,
      rawPhone: rawPhone,
    )) {
      return false;
    }

    emit(
      state.copyWith(
        status: RegistrationFormStatus.submitting,
        pharmacyNameError: () => null,
        licenseHolderNameError: () => null,
        managerNameError: () => null,
        licenseNumberError: () => null,
        governorateError: () => null,
        addressError: () => null,
        phoneError: () => null,
        errorMessage: () => null,
      ),
    );

    final draft = PharmacyOwnerDraft(
      phone: normalizedPhone!,
      pharmacyName: trimmedPharmacyName,
      licenseHolderName: trimmedHolderName,
      managerName: trimmedManagerName,
      licenseNumber: trimmedLicenseNum,
      governorateId: state.selectedGovernorate!.id,
      address: trimmedAddress,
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
