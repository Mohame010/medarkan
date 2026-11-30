import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/features/lookups/domain/usecases/get_governorates_use_case.dart';
import 'package:medarkan/features/pharmacies/domain/entities/pharmacy_input.dart';
import 'package:medarkan/features/pharmacies/domain/entities/pharmacy_validation.dart';
import 'package:medarkan/features/pharmacies/domain/usecases/add_pharmacy_use_case.dart';
import 'package:medarkan/features/pharmacies/domain/usecases/get_pharmacy_request_use_case.dart';
import 'package:medarkan/features/pharmacies/domain/usecases/get_pharmacy_use_case.dart';
import 'package:medarkan/features/pharmacies/domain/usecases/update_pharmacy_use_case.dart';
import 'package:medarkan/features/pharmacies/presentation/cubit/pharmacy_form_state.dart';

class PharmacyFormCubit extends Cubit<PharmacyFormState> {
  PharmacyFormCubit({
    required this.pharmacyId,
    required GetPharmacyUseCase getPharmacy,
    required GetPharmacyRequestUseCase getRequest,
    required GetGovernoratesUseCase getGovernorates,
    required AddPharmacyUseCase add,
    required UpdatePharmacyUseCase update,
  }) : _getPharmacy = getPharmacy,
       _getRequest = getRequest,
       _getGovernorates = getGovernorates,
       _add = add,
       _update = update,
       super(const PharmacyFormState());

  final String? pharmacyId;
  final GetPharmacyUseCase _getPharmacy;
  final GetPharmacyRequestUseCase _getRequest;
  final GetGovernoratesUseCase _getGovernorates;
  final AddPharmacyUseCase _add;
  final UpdatePharmacyUseCase _update;

  bool get isEdit => pharmacyId != null;

  Future<void> load() async {
    emit(state.copyWith(status: PharmacyFormStatus.loading));
    final lookup = await _getGovernorates();
    if (isClosed) return;
    if (lookup.isFailure) return _failure(lookup.failureOrNull?.code);
    if (!isEdit) {
      emit(
        state.copyWith(
          status: PharmacyFormStatus.ready,
          governorates: lookup.dataOrNull ?? const [],
        ),
      );
      return;
    }
    final pharmacyResult = await _getPharmacy(pharmacyId!);
    final requestResult = await _getRequest(pharmacyId!);
    if (isClosed) return;
    if (pharmacyResult.isFailure || requestResult.isFailure) {
      return _failure(
        pharmacyResult.failureOrNull?.code ?? requestResult.failureOrNull?.code,
      );
    }
    final pharmacy = pharmacyResult.dataOrNull;
    final request = requestResult.dataOrNull;
    if (pharmacy == null) return _failure('pharmacy_not_found');
    final pending = request?.status == 'pending';
    if (!pharmacy.canEdit || pending) {
      emit(
        state.copyWith(
          status: PharmacyFormStatus.locked,
          pharmacy: () => pharmacy,
          governorates: lookup.dataOrNull ?? const [],
          errorCode: () => 'pharmacy_locked',
        ),
      );
      return;
    }
    emit(
      state.copyWith(
        status: PharmacyFormStatus.ready,
        pharmacy: () => pharmacy,
        governorates: lookup.dataOrNull ?? const [],
        selectedGovernorateId: () => pharmacy.governorateId,
      ),
    );
  }

  void selectGovernorate(int? id) => emit(
    state.copyWith(
      selectedGovernorateId: () => id,
      fieldErrors: {...state.fieldErrors}..remove('governorate'),
    ),
  );

  void validateField(String field, String value) {
    final code = switch (field) {
      'name' => PharmacyValidation.pharmacyName(value),
      'licenseHolderName' => PharmacyValidation.personalName(value),
      'managerName' => value.trim().isEmpty
          ? null
          : PharmacyValidation.personalName(value),
      'licenseNumber' => PharmacyValidation.license(value),
      'address' => PharmacyValidation.address(value),
      _ => null,
    };
    final errors = {...state.fieldErrors};
    code == null ? errors.remove(field) : errors[field] = code;
    emit(state.copyWith(fieldErrors: errors));
  }

  Future<void> submit({
    required String name,
    required String licenseHolderName,
    required String managerName,
    required String licenseNumber,
    required String address,
  }) async {
    final errors = <String, String>{};
    void check(String field, String? code) {
      if (code != null) errors[field] = code;
    }

    check('name', PharmacyValidation.pharmacyName(name));
    check(
      'licenseHolderName',
      PharmacyValidation.personalName(licenseHolderName),
    );
    if (managerName.trim().isNotEmpty) {
      check('managerName', PharmacyValidation.personalName(managerName));
    }
    check('licenseNumber', PharmacyValidation.license(licenseNumber));
    check('address', PharmacyValidation.address(address));
    if (state.selectedGovernorateId == null) {
      errors['governorate'] = 'unknown_reference';
    }
    if (errors.isNotEmpty) {
      emit(state.copyWith(fieldErrors: errors));
      return;
    }
    emit(
      state.copyWith(
        status: PharmacyFormStatus.submitting,
        fieldErrors: const {},
        errorCode: () => null,
      ),
    );
    final input = PharmacyInput(
      name: name.trim(),
      licenseHolderName: licenseHolderName.trim(),
      managerName: managerName.trim(),
      licenseNumber: PharmacyValidation.normalizeLicense(licenseNumber),
      governorateId: state.selectedGovernorateId!,
      address: address.trim(),
    );
    final result = isEdit
        ? await _update(pharmacyId!, input)
        : await _add(input);
    if (isClosed) return;
    if (result.isFailure) {
      final code = result.failureOrNull?.code ?? 'unknown';
      if (code == 'pharmacy_locked') {
        emit(
          state.copyWith(
            status: PharmacyFormStatus.locked,
            errorCode: () => code,
          ),
        );
      } else {
        _failure(code);
      }
      return;
    }
    emit(
      state.copyWith(
        status: PharmacyFormStatus.success,
        savedPharmacyId: () =>
            isEdit ? pharmacyId : result.dataOrNull as String?,
      ),
    );
  }

  void _failure(String? code) => emit(
    state.copyWith(
      status: code == 'offline'
          ? PharmacyFormStatus.offline
          : PharmacyFormStatus.failure,
      errorCode: () => code ?? 'unknown',
    ),
  );
}
