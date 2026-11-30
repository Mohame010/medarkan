import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/features/urgent/domain/entities/urgent_entities.dart';
import 'package:medarkan/features/urgent/domain/usecases/urgent_service_use_case.dart';

enum UrgentLoadStatus { initial, loading, loaded, loadingMore, offline, error }

final class UrgentListState extends Equatable {
  const UrgentListState({
    this.status = UrgentLoadStatus.initial,
    this.items = const [],
    this.nextCursor,
    this.errorCode,
    this.actingId,
    this.actionSucceeded = false,
    this.liveCount = 0,
  });
  final UrgentLoadStatus status;
  final List<UrgentRequest> items;
  final UrgentCursor? nextCursor;
  final String? errorCode;
  final String? actingId;
  final bool actionSucceeded;
  final int liveCount;
  UrgentListState copyWith({
    UrgentLoadStatus? status,
    List<UrgentRequest>? items,
    UrgentCursor? Function()? nextCursor,
    String? Function()? errorCode,
    String? Function()? actingId,
    bool? actionSucceeded,
    int? liveCount,
  }) => UrgentListState(
    status: status ?? this.status,
    items: items ?? this.items,
    nextCursor: nextCursor == null ? this.nextCursor : nextCursor(),
    errorCode: errorCode == null ? this.errorCode : errorCode(),
    actingId: actingId == null ? this.actingId : actingId(),
    actionSucceeded: actionSucceeded ?? this.actionSucceeded,
    liveCount: liveCount ?? this.liveCount,
  );
  @override
  List<Object?> get props => [
    status,
    items,
    nextCursor,
    errorCode,
    actingId,
    actionSucceeded,
    liveCount,
  ];
}

class UrgentListCubit extends Cubit<UrgentListState> {
  UrgentListCubit({required UrgentServiceUseCase service})
    : _service = service,
      super(const UrgentListState());
  final UrgentServiceUseCase _service;

  Future<void> load() async {
    emit(
      state.copyWith(status: UrgentLoadStatus.loading, errorCode: () => null),
    );
    final result = await _service.listLive();
    if (isClosed) return;
    final page = result.dataOrNull;
    if (page == null) {
      _fail(result.failureOrNull!);
      return;
    }
    var count = page.items.length;
    final countResult = await _service.countLive();
    count = countResult.dataOrNull ?? count;
    if (isClosed) return;
    emit(
      state.copyWith(
        status: UrgentLoadStatus.loaded,
        items: page.items,
        nextCursor: () => page.nextCursor,
        liveCount: count,
      ),
    );
  }

  Future<void> loadMore() async {
    final cursor = state.nextCursor;
    if (cursor == null || state.status == UrgentLoadStatus.loadingMore) return;
    emit(state.copyWith(status: UrgentLoadStatus.loadingMore));
    final result = await _service.listLive(after: cursor);
    if (isClosed) return;
    result.when(
      success: (page) => emit(
        state.copyWith(
          status: UrgentLoadStatus.loaded,
          items: [...state.items, ...page.items],
          nextCursor: () => page.nextCursor,
        ),
      ),
      failure: _fail,
    );
  }

  Future<void> respond(
    String requestId,
    int etaMinutes,
    bool consent, {
    String? contactPhone,
  }) async {
    if (state.actingId != null) return;
    emit(
      state.copyWith(
        actingId: () => requestId,
        errorCode: () => null,
        actionSucceeded: false,
      ),
    );
    final result = await _service.respond(
      requestId: requestId,
      etaMinutes: etaMinutes,
      consent: consent,
      contactPhone: contactPhone,
    );
    if (isClosed) return;
    if (result.isFailure) {
      emit(
        state.copyWith(
          actingId: () => null,
          errorCode: () => result.failureOrNull?.code ?? 'unknown',
        ),
      );
      return;
    }
    emit(
      state.copyWith(
        items: [
          for (final item in state.items)
            item.id == requestId
                ? UrgentRequest(
                    id: item.id,
                    pharmacyName: item.pharmacyName,
                    area: item.area,
                    startsAt: item.startsAt,
                    durationHours: item.durationHours,
                    feePiasters: item.feePiasters,
                    status: item.status,
                    paymentStatus: item.paymentStatus,
                    createdAtRaw: item.createdAtRaw,
                    expiresAt: item.expiresAt,
                    responseCount: item.responseCount + 1,
                    responded: true,
                    distanceKm: item.distanceKm,
                  )
                : item,
        ],
        actingId: () => null,
        actionSucceeded: true,
      ),
    );
  }

  void _fail(Failure failure) => emit(
    state.copyWith(
      status: failure is NetworkFailure
          ? UrgentLoadStatus.offline
          : UrgentLoadStatus.error,
      errorCode: () => failure.code ?? 'unknown',
      actingId: () => null,
    ),
  );
}
