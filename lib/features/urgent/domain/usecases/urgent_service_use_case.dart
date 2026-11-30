import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/urgent/domain/entities/urgent_entities.dart';
import 'package:medarkan/features/urgent/domain/repositories/urgent_repository.dart';

class UrgentServiceUseCase {
  const UrgentServiceUseCase(this._repository);
  final UrgentRepository _repository;

  Future<ApiResult<int>> countLive() => _repository.countLive();
  Future<ApiResult<UrgentPage>> listLive({UrgentCursor? after}) =>
      _repository.listLive(after: after);
  Future<ApiResult<UrgentPage>> listMine({UrgentCursor? after}) =>
      _repository.listMine(after: after);
  Future<ApiResult<UrgentEntitlements>> entitlements(String pharmacyId) =>
      _repository.entitlements(pharmacyId);
  Future<ApiResult<UrgentOverview>> overview(String pharmacyId) =>
      _repository.overview(pharmacyId);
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
  }) => _repository.create(
    pharmacyId: pharmacyId,
    area: area,
    centerCode: centerCode,
    areaCode: areaCode,
    startsAt: startsAt,
    durationHours: durationHours,
    feePiasters: feePiasters,
    positionType: positionType,
    contactPhone: contactPhone,
  );
  Future<ApiResult<String>> respond({
    required String requestId,
    required int etaMinutes,
    required bool consent,
    String? contactPhone,
  }) => _repository.respond(
    requestId: requestId,
    etaMinutes: etaMinutes,
    consent: consent,
    contactPhone: contactPhone,
  );
  Future<ApiResult<void>> withdraw(String id) => _repository.withdraw(id);
  Future<ApiResult<void>> cancel(String id) => _repository.cancel(id);
  Future<ApiResult<List<UrgentOwnerResponse>>> responses(String id) =>
      _repository.listResponses(id);
  Future<ApiResult<void>> choose(String id) => _repository.choose(id);
  Future<ApiResult<List<UrgentPaymentItem>>> payments(String status) =>
      _repository.listPayments(status);
  Future<ApiResult<void>> confirmPayment(String id) =>
      _repository.confirmPayment(id);
  Future<ApiResult<void>> markRefunded(String id) =>
      _repository.markRefunded(id);
  Future<ApiResult<List<UrgentMyResponse>>> myResponses() =>
      _repository.listMyResponses();
  Future<ApiResult<String>> ownerResponseContact(String id) =>
      _repository.ownerResponseContact(id);
  Future<ApiResult<String>> myMatchContact(String id) =>
      _repository.myMatchContact(id);
  Future<ApiResult<void>> markOutcome(String id, String outcome) =>
      _repository.markOutcome(id, outcome);
  Future<ApiResult<FawaterakInvoice>> createOnlineInvoice(String requestId) =>
      _repository.createOnlineInvoice(requestId);
  Future<ApiResult<UrgentPaymentStatus>> checkPaymentStatus(String requestId) =>
      _repository.checkPaymentStatus(requestId);
}
