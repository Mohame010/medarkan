import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/features/urgent/domain/entities/urgent_entities.dart';
import 'package:medarkan/features/urgent/domain/usecases/urgent_service_use_case.dart';

final class UrgentAdminState extends Equatable {
  const UrgentAdminState({
    this.loading = false,
    this.awaiting = const [],
    this.refunds = const [],
    this.actingId,
    this.errorCode,
  });
  final bool loading;
  final List<UrgentPaymentItem> awaiting;
  final List<UrgentPaymentItem> refunds;
  final String? actingId;
  final String? errorCode;
  UrgentAdminState copyWith({
    bool? loading,
    List<UrgentPaymentItem>? awaiting,
    List<UrgentPaymentItem>? refunds,
    String? Function()? actingId,
    String? Function()? errorCode,
  }) => UrgentAdminState(
    loading: loading ?? this.loading,
    awaiting: awaiting ?? this.awaiting,
    refunds: refunds ?? this.refunds,
    actingId: actingId == null ? this.actingId : actingId(),
    errorCode: errorCode == null ? this.errorCode : errorCode(),
  );
  @override
  List<Object?> get props => [loading, awaiting, refunds, actingId, errorCode];
}

class UrgentAdminCubit extends Cubit<UrgentAdminState> {
  UrgentAdminCubit(this._service) : super(const UrgentAdminState());
  final UrgentServiceUseCase _service;
  Future<void> load() async {
    emit(state.copyWith(loading: true, errorCode: () => null));
    final results = await Future.wait([
      _service.payments('awaiting'),
      _service.payments('refund_due'),
    ]);
    if (isClosed) return;
    if (results.any((r) => r.isFailure)) {
      emit(
        state.copyWith(
          loading: false,
          errorCode: () =>
              results.firstWhere((r) => r.isFailure).failureOrNull?.code ??
              'unknown',
        ),
      );
      return;
    }
    emit(
      state.copyWith(
        loading: false,
        awaiting: results[0].dataOrNull,
        refunds: results[1].dataOrNull,
      ),
    );
  }

  Future<void> confirm(String id) =>
      _act(id, () => _service.confirmPayment(id));
  Future<void> refund(String id) => _act(id, () => _service.markRefunded(id));
  Future<void> _act(String id, Future<dynamic> Function() action) async {
    if (state.actingId != null) return;
    emit(state.copyWith(actingId: () => id, errorCode: () => null));
    final result = await action();
    if (isClosed) return;
    if (result.isFailure) {
      emit(
        state.copyWith(
          actingId: () => null,
          errorCode: () => result.failureOrNull?.code ?? 'unknown',
        ),
      );
    } else {
      emit(state.copyWith(actingId: () => null));
      await load();
    }
  }
}
