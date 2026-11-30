import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/features/admin_review/domain/usecases/cleanup_admin_mfa_use_case.dart';
import 'package:medarkan/features/admin_review/domain/usecases/get_admin_status_use_case.dart';
import 'package:medarkan/features/admin_review/domain/usecases/prepare_admin_mfa_use_case.dart';
import 'package:medarkan/features/admin_review/domain/usecases/refresh_admin_session_use_case.dart';
import 'package:medarkan/features/admin_review/domain/usecases/verify_admin_mfa_use_case.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_mfa_state.dart';

class AdminMfaCubit extends Cubit<AdminMfaState> {
  AdminMfaCubit({
    required PrepareAdminMfaUseCase prepare,
    required VerifyAdminMfaUseCase verify,
    required CleanupAdminMfaUseCase cleanup,
    required RefreshAdminSessionUseCase refresh,
    required GetAdminStatusUseCase getStatus,
  }) : _prepare = prepare,
       _verify = verify,
       _cleanup = cleanup,
       _refresh = refresh,
       _getStatus = getStatus,
       super(const AdminMfaState.loading());

  final PrepareAdminMfaUseCase _prepare;
  final VerifyAdminMfaUseCase _verify;
  final CleanupAdminMfaUseCase _cleanup;
  final RefreshAdminSessionUseCase _refresh;
  final GetAdminStatusUseCase _getStatus;
  String? _unverifiedFactorId;

  Future<void> load() async {
    emit(const AdminMfaState.loading());
    final result = await _prepare();
    if (isClosed) return;
    final preparation = result.dataOrNull;
    if (preparation == null) {
      emit(
        AdminMfaState(
          phase: AdminMfaPhase.failure,
          errorCode: result.failureOrNull?.code ?? 'unknown',
        ),
      );
      return;
    }
    _unverifiedFactorId = preparation.isEnrollment
        ? preparation.factorId
        : null;
    emit(
      AdminMfaState(
        phase: preparation.isEnrollment
            ? AdminMfaPhase.enrollment
            : AdminMfaPhase.challenge,
        factorId: preparation.factorId,
        secret: preparation.secret,
      ),
    );
  }

  Future<void> submit(String code) async {
    if (!state.canSubmit || code.length != 6) return;
    final factorId = state.factorId;
    if (factorId == null) return;
    final secret = state.secret;
    emit(
      AdminMfaState(
        phase: AdminMfaPhase.submitting,
        factorId: factorId,
        secret: secret,
      ),
    );
    final verified = await _verify(factorId: factorId, code: code);
    if (isClosed) return;
    if (verified.isFailure) {
      emit(
        AdminMfaState(
          phase: _unverifiedFactorId == null
              ? AdminMfaPhase.challenge
              : AdminMfaPhase.enrollment,
          factorId: factorId,
          secret: secret,
          errorCode: verified.failureOrNull?.code ?? 'unknown',
        ),
      );
      return;
    }
    _unverifiedFactorId = null;
    final refreshed = await _refresh();
    if (isClosed) return;
    if (refreshed.isFailure) {
      emit(
        AdminMfaState(
          phase: AdminMfaPhase.failure,
          errorCode: refreshed.failureOrNull?.code ?? 'unknown',
        ),
      );
      return;
    }
    final status = await _getStatus();
    if (isClosed) return;
    final value = status.dataOrNull;
    emit(
      value?.isAdmin == true && value?.isAal2 == true
          ? const AdminMfaState(phase: AdminMfaPhase.success)
          : AdminMfaState(
              phase: AdminMfaPhase.failure,
              errorCode: status.failureOrNull?.code ?? 'mfa_failed',
            ),
    );
  }

  @override
  Future<void> close() async {
    final factorId = _unverifiedFactorId;
    _unverifiedFactorId = null;
    if (factorId != null) await _cleanup(factorId);
    return super.close();
  }
}
