import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/core/location/egypt_admin_location.dart';
import 'package:medarkan/core/location/egypt_location_repository.dart';
import 'package:medarkan/core/utils/app_logger.dart';
import 'package:medarkan/features/pharmacies/domain/entities/pharmacy.dart';
import 'package:medarkan/features/pharmacies/domain/usecases/list_my_pharmacies_use_case.dart';
import 'package:medarkan/features/urgent/domain/entities/urgent_entities.dart';
import 'package:medarkan/features/urgent/data/urgent_history_local_data_source.dart';
import 'package:medarkan/features/urgent/domain/usecases/urgent_service_use_case.dart';

enum UrgentOwnerStatus { initial, loading, ready, submitting, error }

final class UrgentOwnerState extends Equatable {
  const UrgentOwnerState({
    this.status = UrgentOwnerStatus.initial,
    this.pharmacies = const [],
    this.centers = const [],
    this.selectedPharmacyId,
    this.entitlements,
    this.overview,
    this.requests = const [],
    this.creation,
    this.responses = const [],
    this.responsesRequestId,
    this.choosingResponseId,
    this.errorCode,
    this.debugErrorMessage,
  });
  final UrgentOwnerStatus status;
  final List<Pharmacy> pharmacies;
  final List<EgyptCenter> centers;
  final String? selectedPharmacyId;
  final UrgentEntitlements? entitlements;
  final UrgentOverview? overview;
  final List<UrgentRequest> requests;
  final UrgentCreation? creation;
  final List<UrgentOwnerResponse> responses;
  final String? responsesRequestId;
  final String? choosingResponseId;
  final String? errorCode;
  final String? debugErrorMessage;

  List<UrgentRequest> get urgentRequests =>
      requests.where((request) => !request.isSuccessful).toList();

  List<UrgentRequest> get successfulRequests =>
      requests.where((request) => request.isSuccessful).toList();

  UrgentOwnerState copyWith({
    UrgentOwnerStatus? status,
    List<Pharmacy>? pharmacies,
    List<EgyptCenter>? centers,
    String? Function()? selectedPharmacyId,
    UrgentEntitlements? entitlements,
    UrgentOverview? overview,
    List<UrgentRequest>? requests,
    UrgentCreation? Function()? creation,
    List<UrgentOwnerResponse>? responses,
    String? Function()? responsesRequestId,
    String? Function()? choosingResponseId,
    String? Function()? errorCode,
    String? Function()? debugErrorMessage,
  }) => UrgentOwnerState(
    status: status ?? this.status,
    pharmacies: pharmacies ?? this.pharmacies,
    centers: centers ?? this.centers,
    selectedPharmacyId: selectedPharmacyId == null
        ? this.selectedPharmacyId
        : selectedPharmacyId(),
    entitlements: entitlements ?? this.entitlements,
    overview: overview ?? this.overview,
    requests: requests ?? this.requests,
    creation: creation == null ? this.creation : creation(),
    responses: responses ?? this.responses,
    responsesRequestId: responsesRequestId == null
        ? this.responsesRequestId
        : responsesRequestId(),
    choosingResponseId: choosingResponseId == null
        ? this.choosingResponseId
        : choosingResponseId(),
    errorCode: errorCode == null ? this.errorCode : errorCode(),
    debugErrorMessage: debugErrorMessage == null
        ? this.debugErrorMessage
        : debugErrorMessage(),
  );
  @override
  List<Object?> get props => [
    status,
    pharmacies,
    centers,
    selectedPharmacyId,
    entitlements,
    overview,
    requests,
    creation,
    responses,
    responsesRequestId,
    choosingResponseId,
    errorCode,
    debugErrorMessage,
  ];
}

class UrgentOwnerCubit extends Cubit<UrgentOwnerState> {
  UrgentOwnerCubit({
    required UrgentServiceUseCase service,
    required ListMyPharmaciesUseCase pharmacies,
    required EgyptLocationRepository locations,
    UrgentHistoryLocalDataSource? history,
  }) : _service = service,
       _pharmacies = pharmacies,
       _locations = locations,
       _history = history,
       super(const UrgentOwnerState());
  final UrgentServiceUseCase _service;
  final ListMyPharmaciesUseCase _pharmacies;
  final EgyptLocationRepository _locations;
  final UrgentHistoryLocalDataSource? _history;

  Future<void> load() async {
    emit(
      state.copyWith(
        status: UrgentOwnerStatus.loading,
        errorCode: () => null,
        debugErrorMessage: () => null,
      ),
    );
    final cachedHistory = await _history?.read() ?? const <UrgentRequest>[];
    if (!isClosed && cachedHistory.isNotEmpty) {
      emit(state.copyWith(requests: cachedHistory));
    }
    final pharmacyResult = await _pharmacies();
    final requestResult = await _service.listMine();
    if (isClosed) return;
    final pharmacies = pharmacyResult.dataOrNull ?? const <Pharmacy>[];
    final locationsResult = pharmacyResult.isSuccess
        ? await _locations.getCentersForGovernorates(
            pharmacies.map((item) => item.governorateId),
          )
        : null;
    if (isClosed) return;
    final eligible = pharmacies
        .where((p) => p.status == 'verified' && p.locationSet)
        .toList();
    if (pharmacyResult.isFailure ||
        requestResult.isFailure ||
        (locationsResult?.isFailure ?? false)) {
      final failure =
          pharmacyResult.failureOrNull ??
          requestResult.failureOrNull ??
          locationsResult?.failureOrNull;
      emit(
        state.copyWith(
          status: UrgentOwnerStatus.error,
          pharmacies: pharmacies,
          errorCode: () => failure?.code ?? 'unknown',
          debugErrorMessage: () => _debugFailure(failure),
        ),
      );
      return;
    }
    final selected =
        state.selectedPharmacyId ??
        (eligible.isEmpty ? null : eligible.first.id);
    final remoteRequests = requestResult.dataOrNull!.items;
    final activeRequests = remoteRequests.where(
      (request) => !request.isHistoryRecord,
    );
    final remoteHistory = remoteRequests.where(
      (request) => request.isHistoryRecord,
    );
    final historyById = <String, UrgentRequest>{
      for (final request in cachedHistory) request.id: request,
      for (final request in remoteHistory) request.id: request,
    };
    final requests = [...activeRequests, ...historyById.values];
    await _history?.write(historyById.values.toList());
    final creation = state.creation;
    final creationIsNoLongerAwaitingPayment =
        creation != null &&
        requests.any(
          (request) =>
              request.id == creation.requestId &&
              !request.requiresOnlinePayment,
        );
    emit(
      state.copyWith(
        status: UrgentOwnerStatus.ready,
        pharmacies: pharmacies,
        centers: locationsResult?.dataOrNull ?? const [],
        requests: requests,
        selectedPharmacyId: () => selected,
        creation: creationIsNoLongerAwaitingPayment ? () => null : null,
      ),
    );
    if (selected != null) await selectPharmacy(selected);
  }

  Future<void> deleteHistoryRecord(String requestId) async {
    await _history?.delete(requestId);
    if (isClosed) return;
    emit(
      state.copyWith(
        requests: state.requests
            .where((request) => request.id != requestId)
            .toList(growable: false),
      ),
    );
  }

  Future<void> selectPharmacy(String id) async {
    emit(
      state.copyWith(
        selectedPharmacyId: () => id,
        errorCode: () => null,
        debugErrorMessage: () => null,
      ),
    );
    final results = await Future.wait([
      _service.entitlements(id),
      _service.overview(id),
    ]);
    if (isClosed) return;
    final entitlements = results[0].dataOrNull as UrgentEntitlements?;
    final overview = results[1].dataOrNull as UrgentOverview?;
    if (entitlements == null || overview == null) {
      final failure = results[0].failureOrNull ?? results[1].failureOrNull;
      emit(
        state.copyWith(
          errorCode: () => failure?.code ?? 'unknown',
          debugErrorMessage: () => _debugFailure(failure),
        ),
      );
      return;
    }
    emit(state.copyWith(entitlements: entitlements, overview: overview));
  }

  Future<void> submit({
    required String area,
    String centerCode = '',
    String areaCode = '',
    required DateTime startsAt,
    required int durationHours,
    required int feePiasters,
    required String positionType,
    String? contactPhone,
  }) async {
    final pharmacyId = state.selectedPharmacyId;
    if (pharmacyId == null || state.status == UrgentOwnerStatus.submitting) {
      AppLogger.warning(
        'Urgent submit skipped: pharmacyId=$pharmacyId status=${state.status}',
        tag: 'UrgentOwnerCubit',
      );
      return;
    }
    emit(
      state.copyWith(
        status: UrgentOwnerStatus.submitting,
        errorCode: () => null,
        debugErrorMessage: () => null,
      ),
    );
    final result = await _service.create(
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
    if (isClosed) return;
    if (result.isFailure) {
      final failure = result.failureOrNull;
      AppLogger.error(
        'Urgent submit failed: code=${failure?.code} '
        'type=${failure.runtimeType} message=${failure?.message}',
        tag: 'UrgentOwnerCubit',
      );
      emit(
        state.copyWith(
          status: UrgentOwnerStatus.ready,
          errorCode: () => failure?.code ?? 'unknown',
          debugErrorMessage: () => _debugFailure(failure),
        ),
      );
      return;
    }
    emit(
      state.copyWith(
        status: UrgentOwnerStatus.ready,
        creation: () => result.dataOrNull,
      ),
    );
    await load();
  }

  Future<FawaterakInvoice?> initiateOnlinePayment(String requestId) async {
    emit(
      state.copyWith(
        status: UrgentOwnerStatus.submitting,
        errorCode: () => null,
      ),
    );
    final result = await _service.createOnlineInvoice(requestId);
    if (isClosed) return null;
    if (result.isFailure) {
      emit(
        state.copyWith(
          status: UrgentOwnerStatus.ready,
          errorCode: () => result.failureOrNull?.code ?? 'unknown',
        ),
      );
      return null;
    }
    emit(state.copyWith(status: UrgentOwnerStatus.ready));
    return result.dataOrNull;
  }

  void paymentCompleted(String requestId) {
    if (state.creation?.requestId != requestId) return;
    emit(state.copyWith(creation: () => null, errorCode: () => null));
  }

  Future<bool> isPaymentConfirmed(String requestId) async {
    final result = await _service.checkPaymentStatus(requestId);
    return result.dataOrNull?.isPaid ?? false;
  }

  Future<void> cancel(String id) async {
    final result = await _service.cancel(id);
    if (isClosed) return;
    if (result.isFailure) {
      emit(
        state.copyWith(
          errorCode: () => result.failureOrNull?.code ?? 'unknown',
        ),
      );
    } else {
      await load();
    }
  }

  Future<void> loadResponses(String requestId) async {
    final result = await _service.responses(requestId);
    if (isClosed) return;
    if (result.isFailure) {
      emit(
        state.copyWith(
          errorCode: () => result.failureOrNull?.code ?? 'unknown',
        ),
      );
    } else {
      emit(
        state.copyWith(
          responses: result.dataOrNull,
          responsesRequestId: () => requestId,
        ),
      );
    }
  }

  Future<String?> chooseAndGetContact(String responseId) async {
    if (state.choosingResponseId != null) return null;
    final requestId = state.responsesRequestId;
    emit(
      state.copyWith(
        choosingResponseId: () => responseId,
        errorCode: () => null,
      ),
    );
    final result = await _service.choose(responseId);
    if (isClosed) return null;
    if (result.isFailure) {
      emit(
        state.copyWith(
          choosingResponseId: () => null,
          errorCode: () => result.failureOrNull?.code ?? 'unknown',
        ),
      );
      return null;
    }

    await load();
    if (isClosed) return null;
    if (requestId != null) await loadResponses(requestId);
    if (isClosed) return null;

    final contact = await _service.ownerResponseContact(responseId);
    if (isClosed) return null;
    emit(
      state.copyWith(
        choosingResponseId: () => null,
        errorCode: contact.isFailure
            ? () => contact.failureOrNull?.code ?? 'unknown'
            : () => null,
      ),
    );
    return contact.dataOrNull;
  }

  Future<ApiResult<String>> responseContact(String responseId) =>
      _service.ownerResponseContact(responseId);

  Future<void> markOutcome(String requestId, String outcome) async {
    final result = await _service.markOutcome(requestId, outcome);
    if (isClosed) return;
    if (result.isFailure) {
      emit(
        state.copyWith(
          errorCode: () => result.failureOrNull?.code ?? 'unknown',
          debugErrorMessage: () => _debugFailure(result.failureOrNull),
        ),
      );
    } else {
      await load();
    }
  }

  String? _debugFailure(Failure? failure) {
    if (!kDebugMode || failure == null) return null;
    return '${failure.runtimeType}(code: ${failure.code}): ${failure.message}';
  }
}
