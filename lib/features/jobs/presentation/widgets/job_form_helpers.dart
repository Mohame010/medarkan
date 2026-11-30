import 'package:medarkan/core/location/egypt_location_fields.dart';
import 'package:medarkan/core/location/egypt_location_matcher.dart';
import 'package:medarkan/features/jobs/domain/entities/job_validation.dart';
import 'package:medarkan/features/jobs/presentation/cubit/job_form_state.dart';

abstract final class JobFormHelpers {
  static (String?, String?, String) resolvePharmacyLocation({
    required JobFormState state,
    required String? pharmacyId,
    required String languageCode,
  }) {
    final pharmacy = state.pharmacies
        .where((item) => item.id == pharmacyId)
        .firstOrNull;
    if (pharmacy == null) return (null, null, '');
    final centers = state.centers
        .where((item) => item.governorateId == pharmacy.governorateId)
        .toList(growable: false);
    final center = EgyptLocationMatcher.center(
      centers,
      pharmacy.centerCode,
      pharmacy.address,
    );
    final area = EgyptLocationMatcher.area(
      center?.areas ?? const [],
      pharmacy.areaCode,
      pharmacy.address,
    );
    return (center?.code, area?.code, area?.localizedName(languageCode) ?? '');
  }

  static String? validateField({
    required String field,
    required String value,
    required String salaryMinText,
    required String salaryMaxText,
    required String? salaryPeriod,
  }) {
    if (field == 'title') {
      return _code(JobValidation.validateTitle(value), 'invalid_title');
    }
    if (field == 'description') {
      return _code(
        JobValidation.validateDescription(value),
        'invalid_description',
      );
    }
    if (field == 'area') {
      return _code(JobValidation.validateArea(value), 'invalid_area');
    }
    if (field == 'street') {
      final length = value.trim().length;
      return length >= 2 && length <= 120 ? null : 'invalid_location_details';
    }
    final min = JobValidation.egpToPiasters(salaryMinText);
    final max = JobValidation.egpToPiasters(salaryMaxText);
    final hasInvalidNumber =
        (salaryMinText.trim().isNotEmpty && min == null) ||
        (salaryMaxText.trim().isNotEmpty && max == null);
    return !hasInvalidNumber &&
            JobValidation.validateSalary(
                  minimumPiasters: min,
                  maximumPiasters: max,
                  period: salaryPeriod,
                ) ==
                null
        ? null
        : 'invalid_salary';
  }

  static String? _code(JobFieldError? error, String fallback) => error == null
      ? null
      : error == JobFieldError.contactInfo
      ? 'contact_info_not_allowed'
      : fallback;

  static String locationDisplayName({
    required JobFormState state,
    required String? centerCode,
    required String? areaCode,
    required String customCenter,
    required String customArea,
    required String language,
  }) {
    final center = state.centers
        .where((item) => item.code == centerCode)
        .firstOrNull;
    final area = center?.areas
        .where((item) => item.code == areaCode)
        .firstOrNull;
    final centerName = centerCode == EgyptLocationFields.customCenterCode
        ? customCenter.trim()
        : center?.localizedName(language) ?? '';
    final areaName = areaCode == EgyptLocationFields.customAreaCode
        ? customArea.trim()
        : area?.localizedName(language) ?? '';
    return [centerName, areaName].where((v) => v.isNotEmpty).join(' - ');
  }
}
