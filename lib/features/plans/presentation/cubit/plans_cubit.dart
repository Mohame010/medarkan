import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/features/plans/domain/entities/plan_entities.dart';
import 'package:medarkan/features/plans/domain/usecases/plans_use_case.dart';

enum PlansStatus { initial, loading, ready, failure }

final class PlansState extends Equatable {
  const PlansState({
    this.status = PlansStatus.initial,
    this.overview,
    this.purchasingPlanCode,
    this.errorCode,
  });

  final PlansStatus status;
  final PlanOverview? overview;
  final String? purchasingPlanCode;
  final String? errorCode;

  PlansState copyWith({
    PlansStatus? status,
    PlanOverview? overview,
    String? Function()? purchasingPlanCode,
    String? Function()? errorCode,
  }) => PlansState(
    status: status ?? this.status,
    overview: overview ?? this.overview,
    purchasingPlanCode: purchasingPlanCode == null
        ? this.purchasingPlanCode
        : purchasingPlanCode(),
    errorCode: errorCode == null ? this.errorCode : errorCode(),
  );

  @override
  List<Object?> get props => [status, overview, purchasingPlanCode, errorCode];
}

class PlansCubit extends Cubit<PlansState> {
  PlansCubit(this._plans) : super(const PlansState());

  final PlansUseCase _plans;

  Future<void> load() async {
    emit(state.copyWith(status: PlansStatus.loading, errorCode: () => null));
    final result = await _plans.overview();
    if (isClosed) return;
    if (result.isFailure) {
      emit(
        state.copyWith(
          status: PlansStatus.failure,
          errorCode: () => result.failureOrNull?.code ?? 'unknown',
        ),
      );
      return;
    }
    emit(
      state.copyWith(
        status: PlansStatus.ready,
        overview: result.dataOrNull,
        errorCode: () => null,
      ),
    );
  }

  Future<PlanPaymentInvoice?> startPayment(String planCode) async {
    if (state.purchasingPlanCode != null) return null;
    emit(
      state.copyWith(purchasingPlanCode: () => planCode, errorCode: () => null),
    );
    final result = await _plans.createPayment(planCode);
    if (isClosed) return null;
    emit(
      state.copyWith(
        purchasingPlanCode: () => null,
        errorCode: result.isFailure
            ? () => result.failureOrNull?.code ?? 'unknown'
            : () => null,
      ),
    );
    return result.dataOrNull;
  }

  Future<bool> isPaymentConfirmed(String orderId) async {
    final result = await _plans.isPaymentConfirmed(orderId);
    return result.dataOrNull ?? false;
  }
}
