import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/career_consultations/domain/entities/career_consultation.dart';
import 'package:medarkan/features/career_consultations/domain/usecases/career_consultations_use_case.dart';

class CareerConsultationsState extends Equatable {
  const CareerConsultationsState({
    this.loading = false,
    this.acting = false,
    this.items = const [],
    this.roles = const [],
    this.errorCode,
  });
  final bool loading;
  final bool acting;
  final List<CareerConsultation> items;
  final List<String> roles;
  final String? errorCode;

  @override
  List<Object?> get props => [loading, acting, items, roles, errorCode];
}

class CareerConsultationsCubit extends Cubit<CareerConsultationsState> {
  CareerConsultationsCubit(this._useCase, {required this.admin})
    : super(const CareerConsultationsState());
  final CareerConsultationsUseCase _useCase;
  final bool admin;

  Future<void> load() async {
    emit(
      CareerConsultationsState(
        loading: true,
        items: state.items,
        roles: state.roles,
      ),
    );
    final result = admin ? await _useCase.admin() : await _useCase.mine();
    final roles = admin ? null : await _useCase.roles();
    if (isClosed) return;
    emit(
      CareerConsultationsState(
        items: result.dataOrNull ?? state.items,
        roles: roles?.dataOrNull ?? state.roles,
        errorCode: result.failureOrNull?.code ?? roles?.failureOrNull?.code,
      ),
    );
  }

  Future<bool> create(String role, String title, String description) =>
      _act(() => _useCase.create(role, title, description));

  Future<bool> update(
    String id,
    String status,
    String? message,
    String? completionMethod,
  ) => _act(() => _useCase.update(id, status, message, completionMethod));

  Future<bool> rate(String id, int stars, String? review) =>
      _act(() => _useCase.rate(id, stars, review));

  Future<bool> _act<T>(Future<ApiResult<T>> Function() request) async {
    if (state.acting) return false;
    emit(
      CareerConsultationsState(
        acting: true,
        items: state.items,
        roles: state.roles,
      ),
    );
    final result = await request();
    if (isClosed) return false;
    if (result.isFailure) {
      emit(
        CareerConsultationsState(
          items: state.items,
          roles: state.roles,
          errorCode: result.failureOrNull?.code,
        ),
      );
      return false;
    }
    await load();
    return true;
  }
}
