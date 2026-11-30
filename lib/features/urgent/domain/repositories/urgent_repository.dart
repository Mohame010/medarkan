import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/urgent/domain/entities/urgent_entities.dart';

abstract class UrgentRepository {
  Future<ApiResult<int>> countLive();
  Future<ApiResult<UrgentPage>> listLive({UrgentCursor? after});
  Future<ApiResult<UrgentPage>> listMine({UrgentCursor? after});
  Future<ApiResult<UrgentEntitlements>> entitlements(String pharmacyId);
  Future<ApiResult<UrgentOverview>> overview(String pharmacyId);
  Future<ApiResult<UrgentCreation>> create({
    required String pharmacyId,
    required String area,
    String centerCode = '',
    String areaCode = '',
    required DateTime startsAt,
    required int durationHours,
    required int feePiasters,
    required String positionType,
    String? contactPhone,
  });
  Future<ApiResult<String>> respond({
    required String requestId,
    required int etaMinutes,
    required bool consent,
    String? contactPhone,
  });
  Future<ApiResult<void>> withdraw(String responseId);
  Future<ApiResult<void>> cancel(String requestId);
  Future<ApiResult<List<UrgentOwnerResponse>>> listResponses(String requestId);
  Future<ApiResult<void>> choose(String responseId);
  Future<ApiResult<List<UrgentPaymentItem>>> listPayments(String status);
  Future<ApiResult<void>> confirmPayment(String requestId);
  Future<ApiResult<void>> markRefunded(String requestId);
  Future<ApiResult<List<UrgentMyResponse>>> listMyResponses();
  Future<ApiResult<String>> ownerResponseContact(String responseId);
  Future<ApiResult<String>> myMatchContact(String requestId);
  Future<ApiResult<void>> markOutcome(String requestId, String outcome);
  Future<ApiResult<FawaterakInvoice>> createOnlineInvoice(String requestId);
  Future<ApiResult<UrgentPaymentStatus>> checkPaymentStatus(String requestId);
}
