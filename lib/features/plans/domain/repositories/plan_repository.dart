import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/plans/domain/entities/plan_entities.dart';

abstract class PlanRepository {
  Future<ApiResult<PlanOverview>> getOverview();

  Future<ApiResult<PlanPaymentInvoice>> createPayment(String planCode);

  Future<ApiResult<bool>> isPaymentConfirmed(String orderId);
}
