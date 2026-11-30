import 'package:equatable/equatable.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_evidence_slot.dart';

enum AdminReviewPhase { loading, ready, expired, conflict, completed, error }

enum AdminEvidenceStatus { loading, ready, failed }

abstract class AdminReviewFlowState<TClaim> extends Equatable {
  const AdminReviewFlowState({
    required this.phase,
    required this.claim,
    required this.evidenceStatus,
    required this.evidenceVersion,
    required this.checks,
    required this.remaining,
    required this.isSubmitting,
    required this.errorCode,
  });

  final AdminReviewPhase phase;
  final TClaim? claim;
  final Map<AdminEvidenceSlot, AdminEvidenceStatus> evidenceStatus;
  final int evidenceVersion;
  final List<bool> checks;
  final Duration remaining;
  final bool isSubmitting;
  final String? errorCode;

  bool get allChecked => checks.length == 5 && checks.every((value) => value);

  AdminReviewFlowState<TClaim> copyFlowWith({
    AdminReviewPhase? phase,
    Map<AdminEvidenceSlot, AdminEvidenceStatus>? evidenceStatus,
    int? evidenceVersion,
    List<bool>? checks,
    Duration? remaining,
    bool? isSubmitting,
    String? Function()? errorCode,
  });

  List<Object?> get flowProps => [
    phase,
    claim,
    evidenceStatus,
    evidenceVersion,
    checks,
    remaining,
    isSubmitting,
    errorCode,
  ];
}
