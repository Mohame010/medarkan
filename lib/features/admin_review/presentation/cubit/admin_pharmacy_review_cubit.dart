import 'package:medarkan/features/admin_review/domain/entities/admin_evidence_slot.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_pharmacy_claim.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_review_kind_descriptor.dart';
import 'package:medarkan/features/admin_review/domain/usecases/claim_admin_pharmacy_verification_use_case.dart';
import 'package:medarkan/features/admin_review/domain/usecases/decide_admin_pharmacy_verification_use_case.dart';
import 'package:medarkan/features/admin_review/domain/usecases/download_admin_pharmacy_evidence_use_case.dart';
import 'package:medarkan/features/admin_review/domain/usecases/release_admin_pharmacy_verification_use_case.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_pharmacy_review_state.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_review_flow_cubit.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_review_state.dart';
import 'package:medarkan/features/admin_review/presentation/utils/admin_evidence_holder.dart';
import 'package:medarkan/features/admin_review/presentation/utils/admin_review_session.dart';
import 'package:medarkan/features/lookups/domain/entities/governorate.dart';
import 'package:medarkan/features/lookups/domain/usecases/get_governorates_use_case.dart';

class AdminPharmacyReviewCubit
    extends AdminReviewFlowCubit<AdminPharmacyReviewState, AdminPharmacyClaim> {
  // The request ID also constructs the composed session before super returns.
  // ignore: use_super_parameters
  AdminPharmacyReviewCubit({
    required String requestId,
    required ClaimAdminPharmacyVerificationUseCase claim,
    required ReleaseAdminPharmacyVerificationUseCase release,
    required DecideAdminPharmacyVerificationUseCase decide,
    required DownloadAdminPharmacyEvidenceUseCase download,
    required GetGovernoratesUseCase getGovernorates,
    required AdminEvidenceHolder evidenceHolder,
    DateTime Function()? now,
  }) : _getGovernorates = getGovernorates,
       super(
         requestId: requestId,
         session: AdminReviewSession<AdminPharmacyClaim>(
           requestId: requestId,
           descriptor: AdminReviewKindDescriptor.pharmacy,
           claim: claim.call,
           release: release.call,
           decide: (id, decision, reason) =>
               decide(requestId: id, decision: decision, reason: reason),
           download: (claimData, slot) =>
               download(claim: claimData, slot: slot),
           evidenceHolder: evidenceHolder,
           now: now,
         ),
         initialState: const AdminPharmacyReviewState(),
       );

  final GetGovernoratesUseCase _getGovernorates;

  @override
  String variantFor(AdminPharmacyClaim claim) => claim.applicantRelation;

  @override
  Future<Object?> loadContext(AdminPharmacyClaim claim) async {
    final result = await _getGovernorates();
    return result.dataOrNull
        ?.where((item) => item.id == claim.governorateId)
        .firstOrNull;
  }

  @override
  AdminPharmacyReviewState blankState({
    AdminReviewPhase phase = AdminReviewPhase.loading,
    String? errorCode,
  }) => AdminPharmacyReviewState(phase: phase, errorCode: errorCode);

  @override
  AdminPharmacyReviewState readyState({
    required AdminPharmacyClaim claim,
    required Object? contextData,
    required Map<AdminEvidenceSlot, AdminEvidenceStatus> evidenceStatus,
  }) => AdminPharmacyReviewState(
    phase: AdminReviewPhase.ready,
    claim: claim,
    governorate: contextData as Governorate?,
    evidenceStatus: evidenceStatus,
    remaining: AdminReviewKindDescriptor.effectiveLease,
  );
}
