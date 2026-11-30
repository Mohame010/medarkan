import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_decision.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_evidence_slot.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_review_kind_descriptor.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_review_reason.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_review_flow_state.dart';
import 'package:medarkan/features/admin_review/presentation/utils/admin_evidence_holder.dart';
import 'package:medarkan/features/admin_review/presentation/utils/admin_review_session.dart';

abstract class AdminReviewFlowCubit<
  S extends AdminReviewFlowState<TClaim>,
  TClaim
>
    extends Cubit<S> {
  AdminReviewFlowCubit({
    required this.requestId,
    required AdminReviewSession<TClaim> session,
    required S initialState,
  }) : _session = session,
       super(initialState);

  final String requestId;
  final AdminReviewSession<TClaim> _session;
  AdminEvidenceHolder get evidence => _session.evidence;

  String variantFor(TClaim claim);
  Future<Object?> loadContext(TClaim claim);
  S blankState({
    AdminReviewPhase phase = AdminReviewPhase.loading,
    String? errorCode,
  });
  S readyState({
    required TClaim claim,
    required Object? contextData,
    required Map<AdminEvidenceSlot, AdminEvidenceStatus> evidenceStatus,
  });

  Future<void> load() => _claimAndLoad();
  Future<void> continueAfterExpiry() => _claimAndLoad();

  Future<void> _claimAndLoad() async {
    emit(blankState());
    final result = await _session.claim();
    if (isClosed) return;
    final claim = result.dataOrNull;
    if (claim == null) {
      final code = result.failureOrNull?.code ?? 'unknown';
      emit(
        blankState(
          phase: code == 'already_claimed' || code == 'cannot_review_own'
              ? AdminReviewPhase.conflict
              : AdminReviewPhase.error,
          errorCode: code,
        ),
      );
      return;
    }
    final contextData = await loadContext(claim);
    if (isClosed) return;
    final slots = _session.descriptor.slotsFor(variantFor(claim));
    emit(
      readyState(
        claim: claim,
        contextData: contextData,
        evidenceStatus: {
          for (final slot in slots) slot: AdminEvidenceStatus.loading,
        },
      ),
    );
    _session.lease.start(
      duration: AdminReviewKindDescriptor.effectiveLease,
      onTick: (remaining) {
        if (!isClosed && state.phase == AdminReviewPhase.ready) {
          _emitCopy(remaining: remaining);
        }
      },
      onExpired: _expire,
    );
    await Future.wait(slots.map(loadEvidence));
  }

  Future<void> loadEvidence(AdminEvidenceSlot slot) async {
    final claim = state.claim;
    if (claim == null || state.phase != AdminReviewPhase.ready) return;
    final statuses = Map<AdminEvidenceSlot, AdminEvidenceStatus>.from(
      state.evidenceStatus,
    )..[slot] = AdminEvidenceStatus.loading;
    _emitCopy(evidenceStatus: statuses, errorCode: () => null);
    final result = await _session.download(claim, slot);
    if (isClosed || state.phase != AdminReviewPhase.ready) return;
    final bytes = result.dataOrNull;
    if (bytes != null) evidence.put(slot, bytes);
    final updated =
        Map<AdminEvidenceSlot, AdminEvidenceStatus>.from(state.evidenceStatus)
          ..[slot] = bytes == null
              ? AdminEvidenceStatus.failed
              : AdminEvidenceStatus.ready;
    _emitCopy(
      evidenceStatus: updated,
      evidenceVersion: state.evidenceVersion + 1,
    );
  }

  Future<void> checkLease() async {
    if (state.phase != AdminReviewPhase.ready) return;
    final remaining = _session.lease.remainingTime;
    if (remaining <= Duration.zero) {
      await _expire();
    } else if (!isClosed) {
      _emitCopy(remaining: remaining);
    }
  }

  void setCheck(int index, bool value) {
    if (state.phase != AdminReviewPhase.ready) return;
    _emitCopy(checks: _session.updateCheck(state.checks, index, value));
  }

  Future<void> decide(AdminDecision decision, AdminReviewReason? reason) async {
    if (state.phase != AdminReviewPhase.ready || state.isSubmitting) return;
    if (decision == AdminDecision.approve && !state.allChecked) return;
    if (decision != AdminDecision.approve && reason == null) return;
    _emitCopy(isSubmitting: true, errorCode: () => null);
    final result = await _session.decide(decision, reason);
    if (isClosed) return;
    if (result.isSuccess) {
      emit(blankState(phase: AdminReviewPhase.completed));
      return;
    }
    final code = result.failureOrNull?.code ?? 'unknown';
    if (code == 'not_claimed_by_you' || code == 'invalid_state') {
      await _expire(errorCode: code);
      return;
    }
    _emitCopy(isSubmitting: false, errorCode: () => code);
  }

  Future<void> release() => _session.release();

  Future<void> _expire({String? errorCode}) async {
    _session.lease.cancel();
    await evidence.clear();
    if (!isClosed) {
      _emitCopy(
        phase: AdminReviewPhase.expired,
        evidenceStatus: const {},
        evidenceVersion: state.evidenceVersion + 1,
        remaining: Duration.zero,
        isSubmitting: false,
        errorCode: () => errorCode,
      );
    }
  }

  void _emitCopy({
    AdminReviewPhase? phase,
    Map<AdminEvidenceSlot, AdminEvidenceStatus>? evidenceStatus,
    int? evidenceVersion,
    List<bool>? checks,
    Duration? remaining,
    bool? isSubmitting,
    String? Function()? errorCode,
  }) {
    emit(
      state.copyFlowWith(
            phase: phase,
            evidenceStatus: evidenceStatus,
            evidenceVersion: evidenceVersion,
            checks: checks,
            remaining: remaining,
            isSubmitting: isSubmitting,
            errorCode: errorCode,
          )
          as S,
    );
  }

  @override
  Future<void> close() async {
    await _session.dispose();
    return super.close();
  }
}
