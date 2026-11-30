import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/utils/app_logger.dart';
import 'package:medarkan/features/verification/domain/entities/verification_request.dart';
import 'package:medarkan/features/verification/domain/entities/verification_document_type.dart';
import 'package:medarkan/features/verification/domain/usecases/get_my_verification_request_use_case.dart';

sealed class VerificationStatusState {}

final class VerificationStatusLoading extends VerificationStatusState {}

final class VerificationStatusLoaded extends VerificationStatusState {
  VerificationStatusLoaded(this.request, {this.credentialExpiresOn});
  final VerificationRequest? request;
  final DateTime? credentialExpiresOn;

  bool get renewalAvailable {
    final expiry = credentialExpiresOn;
    if (expiry == null) return false;
    final today = DateTime.now();
    final date = DateTime(today.year, today.month, today.day);
    return !date.isBefore(expiry.subtract(const Duration(days: 30)));
  }
}

final class VerificationStatusFailure extends VerificationStatusState {
  VerificationStatusFailure(this.code);
  final String code;
}

class VerificationStatusCubit extends Cubit<VerificationStatusState> {
  VerificationStatusCubit({
    required GetMyVerificationRequestUseCase getRequest,
    this.kind = VerificationKind.practitioner,
  })
    : _getRequest = getRequest,
      super(VerificationStatusLoading());
  final GetMyVerificationRequestUseCase _getRequest;
  final VerificationKind kind;
  Future<void> load() async {
    emit(VerificationStatusLoading());
    try {
      final r = await _getRequest(kind: kind);
      if (isClosed) return;
      if (r.isFailure) {
        emit(VerificationStatusFailure(r.failureOrNull?.code ?? 'unknown'));
        return;
      }
      DateTime? expiry;
      if (kind == VerificationKind.consultant) {
        final credential = await _getRequest.consultantCredentialExpiry();
        if (isClosed) return;
        if (credential.isFailure) {
          emit(
            VerificationStatusFailure(
              credential.failureOrNull?.code ?? 'unknown',
            ),
          );
          return;
        }
        expiry = credential.dataOrNull;
      }
      emit(
        VerificationStatusLoaded(r.dataOrNull, credentialExpiresOn: expiry),
      );
    } catch (error, stackTrace) {
      AppLogger.error(
        'Verification status load failed',
        error: error,
        stackTrace: stackTrace,
      );
      if (!isClosed) emit(VerificationStatusFailure('unknown'));
    }
  }
}
