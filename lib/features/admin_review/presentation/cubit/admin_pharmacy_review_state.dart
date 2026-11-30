import 'package:medarkan/features/admin_review/domain/entities/admin_evidence_slot.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_pharmacy_claim.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_review_state.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_review_flow_state.dart';
import 'package:medarkan/features/lookups/domain/entities/governorate.dart';

class AdminPharmacyReviewState
    extends AdminReviewFlowState<AdminPharmacyClaim> {
  const AdminPharmacyReviewState({
    super.phase = AdminReviewPhase.loading,
    super.claim,
    this.governorate,
    super.evidenceStatus = const {},
    super.evidenceVersion = 0,
    super.checks = const [false, false, false, false, false],
    super.remaining = Duration.zero,
    super.isSubmitting = false,
    super.errorCode,
  });

  final Governorate? governorate;

  AdminPharmacyReviewState copyWith({
    AdminReviewPhase? phase,
    AdminPharmacyClaim? Function()? claim,
    Governorate? Function()? governorate,
    Map<AdminEvidenceSlot, AdminEvidenceStatus>? evidenceStatus,
    int? evidenceVersion,
    List<bool>? checks,
    Duration? remaining,
    bool? isSubmitting,
    String? Function()? errorCode,
  }) => AdminPharmacyReviewState(
    phase: phase ?? this.phase,
    claim: claim != null ? claim() : this.claim,
    governorate: governorate != null ? governorate() : this.governorate,
    evidenceStatus: evidenceStatus ?? this.evidenceStatus,
    evidenceVersion: evidenceVersion ?? this.evidenceVersion,
    checks: checks ?? this.checks,
    remaining: remaining ?? this.remaining,
    isSubmitting: isSubmitting ?? this.isSubmitting,
    errorCode: errorCode != null ? errorCode() : this.errorCode,
  );

  @override
  AdminPharmacyReviewState copyFlowWith({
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
  List<Object?> get props => [...flowProps, governorate];
}
