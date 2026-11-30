import 'package:medarkan/features/admin_review/domain/entities/admin_claim.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_evidence_slot.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_review_kind_descriptor.dart';
import 'package:medarkan/features/admin_review/domain/usecases/claim_admin_verification_use_case.dart';
import 'package:medarkan/features/admin_review/domain/usecases/decide_admin_verification_use_case.dart';
import 'package:medarkan/features/admin_review/domain/usecases/download_admin_evidence_use_case.dart';
import 'package:medarkan/features/admin_review/domain/usecases/release_admin_verification_use_case.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_review_flow_cubit.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_review_state.dart';
import 'package:medarkan/features/admin_review/presentation/utils/admin_evidence_holder.dart';
import 'package:medarkan/features/admin_review/presentation/utils/admin_review_session.dart';
import 'package:medarkan/features/lookups/domain/usecases/get_syndicate_branches_use_case.dart';
import 'package:medarkan/features/lookups/domain/usecases/get_bar_branches_use_case.dart';

class AdminReviewCubit
    extends AdminReviewFlowCubit<AdminReviewState, AdminClaim> {
  // The request ID also constructs the composed session before super returns.
  // ignore: use_super_parameters
  AdminReviewCubit({
    required String requestId,
    required ClaimAdminVerificationUseCase claim,
    required ReleaseAdminVerificationUseCase release,
    required DecideAdminVerificationUseCase decide,
    required DownloadAdminEvidenceUseCase download,
    required GetSyndicateBranchesUseCase getBranches,
    required AdminEvidenceHolder evidenceHolder,
    GetBarBranchesUseCase? getBarBranches,
    this.kind = AdminReviewKind.practitioner,
    DateTime Function()? now,
  }) : _getBranches = getBranches,
       _getBarBranches = getBarBranches,
       super(
         requestId: requestId,
         session: AdminReviewSession<AdminClaim>(
           requestId: requestId,
           descriptor: kind == AdminReviewKind.consultant
               ? AdminReviewKindDescriptor.consultant
               : AdminReviewKindDescriptor.practitioner,
           claim: (id) => claim(id, kind: kind),
           release: (id) => release(id, kind: kind),
           decide: (id, decision, reason) =>
               decide(
                 requestId: id,
                 decision: decision,
                 reason: reason,
                 kind: kind,
               ),
           download: (claimData, slot) =>
               download(claim: claimData, slot: slot),
           evidenceHolder: evidenceHolder,
           now: now,
         ),
         initialState: const AdminReviewState(),
       );

  final GetSyndicateBranchesUseCase _getBranches;
  final GetBarBranchesUseCase? _getBarBranches;
  final AdminReviewKind kind;

  @override
  String variantFor(AdminClaim claim) => claim.documentType;

  @override
  Future<Object?> loadContext(AdminClaim claim) async {
    final result = kind == AdminReviewKind.consultant
        ? await _getBarBranches!()
        : await _getBranches();
    return result.dataOrNull
        ?.where((dynamic item) => item.id == claim.branchId)
        .firstOrNull;
  }

  @override
  AdminReviewState blankState({
    AdminReviewPhase phase = AdminReviewPhase.loading,
    String? errorCode,
  }) => AdminReviewState(phase: phase, errorCode: errorCode);

  @override
  AdminReviewState readyState({
    required AdminClaim claim,
    required Object? contextData,
    required Map<AdminEvidenceSlot, AdminEvidenceStatus> evidenceStatus,
  }) => AdminReviewState(
    phase: AdminReviewPhase.ready,
    claim: claim,
    branch: contextData,
    evidenceStatus: evidenceStatus,
    remaining: AdminReviewKindDescriptor.effectiveLease,
  );
}
