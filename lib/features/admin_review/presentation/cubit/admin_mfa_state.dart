import 'package:equatable/equatable.dart';

enum AdminMfaPhase {
  loading,
  enrollment,
  challenge,
  submitting,
  success,
  failure,
}

class AdminMfaState extends Equatable {
  const AdminMfaState({
    required this.phase,
    this.factorId,
    this.secret,
    this.errorCode,
  });

  const AdminMfaState.loading() : this(phase: AdminMfaPhase.loading);

  final AdminMfaPhase phase;
  final String? factorId;
  final String? secret;
  final String? errorCode;

  bool get canSubmit =>
      phase == AdminMfaPhase.enrollment || phase == AdminMfaPhase.challenge;

  @override
  List<Object?> get props => [phase, factorId, errorCode];
}
