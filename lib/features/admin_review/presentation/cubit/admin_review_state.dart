import 'package:medarkan/features/admin_review/domain/entities/admin_claim.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_evidence_slot.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_review_flow_state.dart';

export 'package:medarkan/features/admin_review/presentation/cubit/admin_review_flow_state.dart';

class AdminReviewState extends AdminReviewFlowState<AdminClaim> {
  const AdminReviewState({
    super.phase = AdminReviewPhase.loading,
    super.claim,
    this.branch,
    super.evidenceStatus = const {},
    super.evidenceVersion = 0,
    super.checks = const [false, false, false, false, false],
    super.remaining = Duration.zero,
    super.isSubmitting = false,
    super.errorCode,
  });

  final Object? branch;

  AdminReviewState copyWith({
    AdminReviewPhase? phase,
    AdminClaim? Function()? claim,
    Object? Function()? branch,
    Map<AdminEvidenceSlot, AdminEvidenceStatus>? evidenceStatus,
    int? evidenceVersion,
    List<bool>? checks,
    Duration? remaining,
    bool? isSubmitting,
    String? Function()? errorCode,
  }) => AdminReviewState(
    phase: phase ?? this.phase,
    claim: claim != null ? claim() : this.claim,
    branch: branch != null ? branch() : this.branch,
    evidenceStatus: evidenceStatus ?? this.evidenceStatus,
    evidenceVersion: evidenceVersion ?? this.evidenceVersion,
    checks: checks ?? this.checks,
    remaining: remaining ?? this.remaining,
    isSubmitting: isSubmitting ?? this.isSubmitting,
    errorCode: errorCode != null ? errorCode() : this.errorCode,
  );

  @override
  AdminReviewState copyFlowWith({
    AdminReviewPhase? phase,
    Map<AdminEvidenceSlot, AdminEvidenceStatus>? evidenceStatus,
    int? evidenceVersion,
    List<bool>? checks,
    Duration? remaining,
    bool? isSubmitting,
    String? Function()? errorCode,
  }) => copyWith(
    phase: phase,
    evidenceStatus: evidenceStatus,
    evidenceVersion: evidenceVersion,
    checks: checks,
    remaining: remaining,
    isSubmitting: isSubmitting,
    errorCode: errorCode,
  );

  @override
  List<Object?> get props => [...flowProps, branch];
}
