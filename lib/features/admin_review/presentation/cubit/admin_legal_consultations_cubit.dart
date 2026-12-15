import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/features/admin_review/domain/usecases/admin_legal_consultations_use_case.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_legal_consultations_state.dart';

class AdminLegalConsultationsCubit extends Cubit<AdminLegalConsultationsState> {
  AdminLegalConsultationsCubit(this._useCase)
    : super(const AdminLegalConsultationsState());

  final AdminLegalConsultationsUseCase _useCase;
  static const _pageSize = 20;
  int _generation = 0;

  Future<void> load({String? status}) async {
    final nextFilter = status;
    final gen = ++_generation;
    emit(
      state.copyWith(
        status: AdminLegalLoad.loading,
        filterStatus: () => nextFilter,
        errorCode: () => null,
        action: () => null,
      ),
    );
    final result = await _useCase.listRequests(
      status: nextFilter,
      limit: _pageSize,
    );
    if (isClosed || gen != _generation) return;
    if (result.isFailure) {
      emit(
        state.copyWith(
          status: AdminLegalLoad.failure,
          errorCode: () => result.failureOrNull?.code ?? 'unknown',
        ),
      );
      return;
    }
    final items = result.dataOrNull!;
    emit(
      state.copyWith(
        status: AdminLegalLoad.loaded,
        items: items,
        hasMore: items.length == _pageSize,
        errorCode: () => null,
      ),
    );
  }

  Future<void> loadMore() async {
    if (!state.hasMore || state.loadingMore || state.items.isEmpty) return;
    final gen = _generation;
    final last = state.items.last;
    emit(state.copyWith(loadingMore: true, errorCode: () => null));
    final result = await _useCase.listRequests(
      status: state.filterStatus,
      limit: _pageSize,
      afterCreatedAt: last.createdAtRaw,
      afterId: last.id,
    );
    if (isClosed || gen != _generation) return;
    if (result.isFailure) {
      emit(
        state.copyWith(
          loadingMore: false,
          errorCode: () => result.failureOrNull?.code ?? 'unknown',
        ),
      );
      return;
    }
    final next = result.dataOrNull!;
    final seen = state.items.map((e) => e.id).toSet();
    emit(
      state.copyWith(
        items: [...state.items, ...next.where((e) => seen.add(e.id))],
        hasMore: next.length == _pageSize,
        loadingMore: false,
      ),
    );
  }

  Future<void> loadProposals(String requestId) async {
    if (state.loadingProposalsIds.contains(requestId) ||
        state.proposalsByRequestId.containsKey(requestId)) {
      return;
    }
    emit(
      state.copyWith(
        loadingProposalsIds: {...state.loadingProposalsIds, requestId},
      ),
    );
    final result = await _useCase.listProposals(requestId);
    if (isClosed) return;
    final nextLoading = Set<String>.from(state.loadingProposalsIds)
      ..remove(requestId);
    if (result.isFailure) {
      emit(
        state.copyWith(
          loadingProposalsIds: nextLoading,
          errorCode: () => result.failureOrNull?.code ?? 'unknown',
        ),
      );
      return;
    }
    emit(
      state.copyWith(
        loadingProposalsIds: nextLoading,
        proposalsByRequestId: {
          ...state.proposalsByRequestId,
          requestId: result.dataOrNull!,
        },
      ),
    );
  }

  Future<void> accept(String requestId) async {
    if (state.actingId != null) return;
    emit(
      state.copyWith(
        actingId: () => requestId,
        action: () => null,
        errorCode: () => null,
      ),
    );
    final result = await _useCase.acceptRequest(requestId);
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
    emit(state.copyWith(actingId: () => null, action: () => 'accepted'));
    await load(status: state.filterStatus);
  }

  Future<void> complete(String requestId) async {
    if (state.actingId != null) return;
    emit(
      state.copyWith(
        actingId: () => requestId,
        action: () => null,
        errorCode: () => null,
      ),
    );
    final result = await _useCase.completeRequest(requestId);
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
    emit(state.copyWith(actingId: () => null, action: () => 'completed'));
    await load(status: state.filterStatus);
  }
}
