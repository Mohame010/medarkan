import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/urgent/domain/entities/urgent_entities.dart';
import 'package:medarkan/features/urgent/domain/usecases/urgent_service_use_case.dart';

final class UrgentResponsesState extends Equatable {
  const UrgentResponsesState({
    this.loading = false,
    this.items = const [],
    this.errorCode,
  });
  final bool loading;
  final List<UrgentMyResponse> items;
  final String? errorCode;
  @override
  List<Object?> get props => [loading, items, errorCode];
}

class UrgentResponsesCubit extends Cubit<UrgentResponsesState> {
  UrgentResponsesCubit(this._service) : super(const UrgentResponsesState());
  final UrgentServiceUseCase _service;

  Future<void> load() async {
    emit(const UrgentResponsesState(loading: true));
    final result = await _service.myResponses();
    if (isClosed) return;
    result.when(
      success: (items) => emit(UrgentResponsesState(items: items)),
      failure: (failure) =>
          emit(UrgentResponsesState(errorCode: failure.code ?? 'unknown')),
    );
  }

  Future<void> withdraw(String responseId) async {
    final result = await _service.withdraw(responseId);
    if (isClosed) return;
    if (result.isFailure) {
      emit(
        UrgentResponsesState(
          items: state.items,
          errorCode: result.failureOrNull?.code ?? 'unknown',
        ),
      );
    } else {
      await load();
    }
  }

  Future<ApiResult<String>> matchContact(String requestId) =>
      _service.myMatchContact(requestId);
}
