import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/features/career_consultations/domain/entities/career_consultation.dart';
import 'package:medarkan/features/career_consultations/domain/entities/career_text.dart';
import 'package:medarkan/features/career_consultations/domain/repositories/career_consultation_repository.dart';

class CareerConsultationsUseCase {
  const CareerConsultationsUseCase(this._repository);
  final CareerConsultationRepository _repository;

  Future<ApiResult<List<CareerConsultation>>> mine() => _repository.listMine();
  Future<ApiResult<List<CareerConsultation>>> admin() =>
      _repository.listAdmin();
  Future<ApiResult<List<String>>> roles() => _repository.myRoles();

  Future<ApiResult<String>> create(
    String role,
    String title,
    String description,
  ) {
    if (!CareerText.valid(title, min: 3, max: 100) ||
        !CareerText.valid(description, min: 10, max: 2000)) {
      return Future.value(
        const ApiResult.failure(
          ValidationFailure(
            message: 'Invalid consultation text',
            code: 'invalid_text',
          ),
        ),
      );
    }
    return _repository.create(role, title.trim(), description.trim());
  }

  Future<ApiResult<void>> update(
    String id,
    String status,
    String? message,
    String? completionMethod,
  ) {
    if (message != null && !CareerText.valid(message, min: 1, max: 2000)) {
      return Future.value(
        const ApiResult.failure(
          ValidationFailure(
            message: 'Invalid consultation text',
            code: 'invalid_text',
          ),
        ),
      );
    }
    return _repository.update(id, status, message?.trim(), completionMethod);
  }

  Future<ApiResult<void>> rate(String id, int stars, String? review) {
    if (stars < 1 ||
        stars > 5 ||
        (review != null &&
            review.trim().isNotEmpty &&
            !CareerText.valid(review, min: 1, max: 500))) {
      return Future.value(
        const ApiResult.failure(
          ValidationFailure(message: 'Invalid review', code: 'invalid_review'),
        ),
      );
    }
    return _repository.rate(
      id,
      stars,
      review?.trim().isEmpty == true ? null : review?.trim(),
    );
  }
}
