import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/plans/domain/entities/plan_entities.dart';
import 'package:medarkan/features/plans/domain/repositories/plan_repository.dart';

class PlansUseCase {
  const PlansUseCase(this._repository);

  final PlanRepository _repository;

  Future<ApiResult<PlanOverview>> overview() => _repository.getOverview();

  Future<ApiResult<PlanPaymentInvoice>> createPayment(String planCode) =>
      _repository.createPayment(planCode);

  Future<ApiResult<bool>> isPaymentConfirmed(String orderId) =>
      _repository.isPaymentConfirmed(orderId);
}
