import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/features/jobs/domain/entities/job_validation.dart';
import 'package:medarkan/features/legal_consultations/domain/entities/legal_consultant_entities.dart';
import 'package:medarkan/features/legal_consultations/domain/repositories/legal_consultant_repository.dart';
import 'package:medarkan/features/legal_consultations/presentation/utils/legal_consultation_memory_holder.dart';

enum LegalLoadStatus { initial, loading, loaded, failure }

class ConsultantDashboardState extends Equatable {
  const ConsultantDashboardState({
    this.status = LegalLoadStatus.initial,
    this.entitlements,
    this.newRequests = 0,
    this.directInquiries = 0,
    this.recentRequests = const [],
    this.latestUrgentRequest,
    this.errorCode,
  });
  final LegalLoadStatus status;
  final ConsultantEntitlements? entitlements;
  final int newRequests;
  final int directInquiries;
  final List<LegalRequestSummary> recentRequests;
  final LegalRequestSummary? latestUrgentRequest;
  final String? errorCode;
  @override
  List<Object?> get props => [
    status,
    entitlements,
    newRequests,
    directInquiries,
    recentRequests,
    latestUrgentRequest,
    errorCode,
  ];
}

class ConsultantDashboardCubit extends Cubit<ConsultantDashboardState> {
  ConsultantDashboardCubit(this._repository)
    : super(const ConsultantDashboardState());
  final LegalConsultantRepository _repository;
  Future<void> load() async {
    emit(const ConsultantDashboardState(status: LegalLoadStatus.loading));
    final entitlements = await _repository.entitlements();
    final requests = await _repository.listRequests(
      filters: const LegalRequestFilters(),
      limit: 100,
    );
    if (isClosed) return;
    if (entitlements.isFailure || requests.isFailure) {
      emit(
        ConsultantDashboardState(
          status: LegalLoadStatus.failure,
          errorCode:
              entitlements.failureOrNull?.code ?? requests.failureOrNull?.code,
        ),
      );
      return;
    }
    final rows = requests.dataOrNull!;
    emit(
      ConsultantDashboardState(
        status: LegalLoadStatus.loaded,
        entitlements: entitlements.dataOrNull,
        newRequests: rows.where((item) => !item.isDirect).length,
        directInquiries: rows.where((item) => item.isDirect).length,
        recentRequests: rows
            .where((item) => !item.isUrgent)
            .take(3)
            .toList(growable: false),
        latestUrgentRequest: rows.where((item) => item.isUrgent).firstOrNull,
      ),
    );
  }
}

class LegalRequestListState extends Equatable {
  const LegalRequestListState({
    this.status = LegalLoadStatus.initial,
    this.items = const [],
    this.filters = const LegalRequestFilters(),
    this.hasMore = false,
    this.loadingMore = false,
    this.errorCode,
  });
  final LegalLoadStatus status;
  final List<LegalRequestSummary> items;
  final LegalRequestFilters filters;
  final bool hasMore;
  final bool loadingMore;
  final String? errorCode;
  LegalRequestListState copyWith({
    LegalLoadStatus? status,
    List<LegalRequestSummary>? items,
    LegalRequestFilters? filters,
    bool? hasMore,
    bool? loadingMore,
    String? Function()? errorCode,
  }) => LegalRequestListState(
    status: status ?? this.status,
    items: items ?? this.items,
    filters: filters ?? this.filters,
    hasMore: hasMore ?? this.hasMore,
    loadingMore: loadingMore ?? this.loadingMore,
    errorCode: errorCode == null ? this.errorCode : errorCode(),
  );
  @override
  List<Object?> get props => [
    status,
    items,
    filters,
    hasMore,
    loadingMore,
    errorCode,
  ];
}

class LegalRequestListCubit extends Cubit<LegalRequestListState> {
  LegalRequestListCubit({
    required LegalConsultantRepository repository,
    required LegalConsultationMemoryHolder holder,
    this.directOnly = false,
  }) : _repository = repository,
       _holder = holder,
       super(const LegalRequestListState());
  final LegalConsultantRepository _repository;
  final LegalConsultationMemoryHolder _holder;
  final bool directOnly;
  static const pageSize = 20;
  int _loadGeneration = 0;

  Future<void> load({bool refresh = false}) async {
    final generation = ++_loadGeneration;
    emit(
      state.copyWith(
        status: LegalLoadStatus.loading,
        items: refresh ? state.items : const [],
        hasMore: refresh && state.hasMore,
        loadingMore: false,
        errorCode: () => null,
      ),
    );
    final result = await _repository.listRequests(
      filters: state.filters,
      limit: pageSize,
    );
    if (isClosed || generation != _loadGeneration) return;
    if (result.isFailure) {
      emit(
        state.copyWith(
          status: LegalLoadStatus.failure,
          errorCode: () => result.failureOrNull?.code,
        ),
      );
      return;
    }
    final items = _sanitize(result.dataOrNull!);
    emit(
      state.copyWith(
        status: LegalLoadStatus.loaded,
        items: items,
        hasMore: result.dataOrNull!.length == pageSize,
      ),
    );
  }

  Future<void> applyFilters(LegalRequestFilters filters) async {
    if (filters == state.filters) return;
    emit(
      state.copyWith(
        filters: filters,
        items: const [],
        hasMore: false,
        loadingMore: false,
      ),
    );
    await load();
  }

  Future<void> loadMore() async {
    if (!state.hasMore || state.loadingMore || state.items.isEmpty) return;
    final generation = _loadGeneration;
    emit(state.copyWith(loadingMore: true));
    final last = state.items.last;
    final result = await _repository.listRequests(
      filters: state.filters,
      afterPublishedAt: last.publishedAtRaw,
      afterId: last.id,
      limit: pageSize,
    );
    if (isClosed || generation != _loadGeneration) return;
    if (result.isFailure) {
      emit(
        state.copyWith(
          loadingMore: false,
          errorCode: () => result.failureOrNull?.code,
        ),
      );
      return;
    }
    final incoming = _sanitize(result.dataOrNull!);
    final ids = state.items.map((item) => item.id).toSet();
    emit(
      state.copyWith(
        items: [...state.items, ...incoming.where((item) => ids.add(item.id))],
        hasMore: result.dataOrNull!.length == pageSize,
        loadingMore: false,
      ),
    );
  }

  List<LegalRequestSummary> _sanitize(List<LegalRequestSummary> rows) => rows
      .where((item) => !directOnly || item.isDirect)
      .map((item) {
        _holder.putDescription(item.id, item.description);
        return LegalRequestSummary(
          id: item.id,
          category: item.category,
          urgency: item.urgency,
          governorateId: item.governorateId,
          title: item.title,
          description: item.description,
          attachmentCount: item.attachmentCount,
          isDirect: item.isDirect,
          publishedAtRaw: item.publishedAtRaw,
          expiresAt: item.expiresAt,
          status: item.status,
          pharmacyName: item.pharmacyName,
        );
      })
      .toList(growable: false);
}

class LegalRequestDetailsState extends Equatable {
  const LegalRequestDetailsState({
    this.status = LegalLoadStatus.initial,
    this.request,
    this.canPropose = false,
    this.isVerified = false,
    this.freeRemaining = 0,
    this.subscriptionRemaining = 0,
    this.submitting = false,
    this.completedAction,
    this.errorCode,
  });
  final LegalLoadStatus status;
  final LegalRequestSummary? request;
  final bool canPropose;
  final bool isVerified;
  final int freeRemaining;
  final int subscriptionRemaining;
  final bool submitting;
  final String? completedAction;
  final String? errorCode;
  LegalRequestDetailsState copyWith({
    LegalLoadStatus? status,
    LegalRequestSummary? request,
    bool? canPropose,
    bool? isVerified,
    int? freeRemaining,
    int? subscriptionRemaining,
    bool? submitting,
    String? Function()? completedAction,
    String? Function()? errorCode,
  }) => LegalRequestDetailsState(
    status: status ?? this.status,
    request: request ?? this.request,
    canPropose: canPropose ?? this.canPropose,
    isVerified: isVerified ?? this.isVerified,
    freeRemaining: freeRemaining ?? this.freeRemaining,
    subscriptionRemaining: subscriptionRemaining ?? this.subscriptionRemaining,
    submitting: submitting ?? this.submitting,
    completedAction: completedAction == null
        ? this.completedAction
        : completedAction(),
    errorCode: errorCode == null ? this.errorCode : errorCode(),
  );
  @override
  List<Object?> get props => [
    status,
    request,
    canPropose,
    isVerified,
    freeRemaining,
    subscriptionRemaining,
    submitting,
    completedAction,
    errorCode,
  ];
}

class LegalRequestDetailsCubit extends Cubit<LegalRequestDetailsState> {
  LegalRequestDetailsCubit({
    required this.requestId,
    required LegalConsultantRepository repository,
    required LegalConsultationMemoryHolder holder,
  }) : _repository = repository,
       _holder = holder,
       super(const LegalRequestDetailsState());
  final String requestId;
  final LegalConsultantRepository _repository;
  final LegalConsultationMemoryHolder _holder;
  static final _proposalTextAllowed = RegExp(
    r'^[\p{L}\p{M}\p{N} .,!?،؛؟:;()\-/\x27\x22]+$',
    unicode: true,
  );

  Future<void> load() async {
    emit(state.copyWith(status: LegalLoadStatus.loading));
    final request = await _repository.getRequest(requestId);
    final entitlement = await _repository.entitlements();
    if (isClosed) return;
    if (request.isFailure || entitlement.isFailure) {
      emit(
        state.copyWith(
          status: LegalLoadStatus.failure,
          errorCode: () =>
              request.failureOrNull?.code ?? entitlement.failureOrNull?.code,
        ),
      );
      return;
    }
    final row = request.dataOrNull!;
    _holder.putDescription(row.id, row.description);
    emit(
      state.copyWith(
        status: LegalLoadStatus.loaded,
        request: LegalRequestSummary(
          id: row.id,
          category: row.category,
          urgency: row.urgency,
          governorateId: row.governorateId,
          title: row.title,
          description: null,
          attachmentCount: row.attachmentCount,
          isDirect: row.isDirect,
          publishedAtRaw: row.publishedAtRaw,
          expiresAt: row.expiresAt,
          status: row.status,
          pharmacyName: row.pharmacyName,
        ),
        canPropose: entitlement.dataOrNull!.canPropose,
        isVerified: entitlement.dataOrNull!.isVerified,
        freeRemaining: entitlement.dataOrNull!.freeRemaining,
        subscriptionRemaining: entitlement.dataOrNull!.subscriptionRemaining,
      ),
    );
  }

  String? validateMessage(String message) {
    final clean = message.trim();
    if (clean.isEmpty || clean.runes.length > 1000) {
      return 'invalid_proposal';
    }
    if (!_proposalTextAllowed.hasMatch(clean)) {
      return 'invalid_proposal';
    }
    if (JobValidation.containsContactInfo(clean)) {
      return 'contact_info_not_allowed';
    }
    return null;
  }

  Future<void> submit({required String message, required bool consent}) async {
    final validation = validateMessage(message);
    if (validation != null) {
      emit(state.copyWith(errorCode: () => validation));
      return;
    }
    if (!consent) {
      emit(state.copyWith(errorCode: () => 'consent_required'));
      return;
    }
    emit(state.copyWith(submitting: true, errorCode: () => null));
    final result = await _repository.submitProposal(
      requestId: requestId,
      message: message.trim(),
      consent: true,
    );
    if (isClosed) return;
    emit(
      state.copyWith(
        submitting: false,
        completedAction: () => result.isSuccess ? 'submitted' : null,
        errorCode: () => result.failureOrNull?.code,
      ),
    );
  }

  Future<void> decline() async {
    emit(state.copyWith(submitting: true, errorCode: () => null));
    final result = await _repository.declineDirect(requestId);
    if (isClosed) return;
    emit(
      state.copyWith(
        submitting: false,
        completedAction: () => result.isSuccess ? 'declined' : null,
        errorCode: () => result.failureOrNull?.code,
      ),
    );
  }
}

class LegalProposalListState extends Equatable {
  const LegalProposalListState({
    this.status = LegalLoadStatus.initial,
    this.items = const [],
    this.hasMore = false,
    this.loadingMore = false,
    this.errorCode,
  });
  final LegalLoadStatus status;
  final List<LegalProposal> items;
  final bool hasMore;
  final bool loadingMore;
  final String? errorCode;
  @override
  List<Object?> get props => [status, items, hasMore, loadingMore, errorCode];
}

class LegalProposalListCubit extends Cubit<LegalProposalListState> {
  LegalProposalListCubit(this._repository)
    : super(const LegalProposalListState());
  final LegalConsultantRepository _repository;
  Future<void> load() async {
    emit(const LegalProposalListState(status: LegalLoadStatus.loading));
    final result = await _repository.myProposals();
    if (isClosed) return;
    emit(
      result.isSuccess
          ? LegalProposalListState(
              status: LegalLoadStatus.loaded,
              items: result.dataOrNull!,
              hasMore: result.dataOrNull!.length == 20,
            )
          : LegalProposalListState(
              status: LegalLoadStatus.failure,
              errorCode: result.failureOrNull?.code,
            ),
    );
  }

  Future<void> loadMore() async {
    if (!state.hasMore || state.loadingMore || state.items.isEmpty) return;
    emit(
      LegalProposalListState(
        status: state.status,
        items: state.items,
        hasMore: state.hasMore,
        loadingMore: true,
      ),
    );
    final last = state.items.last;
    final result = await _repository.myProposals(
      afterCreatedAt: last.createdAtRaw,
      afterId: last.id,
    );
    if (isClosed) return;
    if (result.isFailure) {
      emit(
        LegalProposalListState(
          status: state.status,
          items: state.items,
          hasMore: state.hasMore,
          errorCode: result.failureOrNull?.code,
        ),
      );
      return;
    }
    final additions = result.dataOrNull!;
    final known = state.items.map((item) => item.id).toSet();
    emit(
      LegalProposalListState(
        status: LegalLoadStatus.loaded,
        items: [
          ...state.items,
          ...additions.where((item) => known.add(item.id)),
        ],
        hasMore: additions.length == 20,
      ),
    );
  }

  Future<void> withdraw(String id) async {
    final result = await _repository.withdrawProposal(id);
    if (isClosed) return;
    if (result.isFailure) {
      emit(
        LegalProposalListState(
          status: LegalLoadStatus.loaded,
          items: state.items,
          hasMore: state.hasMore,
          errorCode: result.failureOrNull?.code,
        ),
      );
    } else {
      await load();
    }
  }
}

class LegalMatchCubit extends Cubit<LegalLoadStatus> {
  LegalMatchCubit({
    required this.requestId,
    required LegalConsultantRepository repository,
    required LegalConsultationMemoryHolder holder,
  }) : _repository = repository,
       _holder = holder,
       super(LegalLoadStatus.initial);
  final String requestId;
  final LegalConsultantRepository _repository;
  final LegalConsultationMemoryHolder _holder;
  String? errorCode;
  Future<void> load() async {
    emit(LegalLoadStatus.loading);
    final result = await _repository.getMatch(requestId);
    if (isClosed) return;
    if (result.isFailure) {
      errorCode = result.failureOrNull?.code;
      emit(LegalLoadStatus.failure);
    } else {
      _holder.putMatch(result.dataOrNull!);
      emit(LegalLoadStatus.loaded);
    }
  }

  @override
  Future<void> close() async {
    _holder.clear();
    return super.close();
  }
}

class ConsultantProfileState extends Equatable {
  const ConsultantProfileState({
    this.status = LegalLoadStatus.initial,
    this.reviews = const [],
    this.plans = const [],
    this.saving = false,
    this.loadingMore = false,
    this.hasMoreReviews = false,
    this.errorCode,
  });
  final LegalLoadStatus status;
  final List<ConsultantReview> reviews;
  final List<ConsultantPlan> plans;
  final bool saving;
  final bool loadingMore;
  final bool hasMoreReviews;
  final String? errorCode;
  @override
  List<Object?> get props => [
    status,
    reviews,
    plans,
    saving,
    loadingMore,
    hasMoreReviews,
    errorCode,
  ];
}

class ConsultantProfileCubit extends Cubit<ConsultantProfileState> {
  ConsultantProfileCubit(this._repository, this._holder)
    : super(const ConsultantProfileState());
  final LegalConsultantRepository _repository;
  final LegalConsultationMemoryHolder _holder;
  Future<void> load() async {
    emit(const ConsultantProfileState(status: LegalLoadStatus.loading));
    final profile = await _repository.getProfile();
    final reviews = await _repository.reviews();
    final plans = await _repository.plans();
    if (isClosed) return;
    if (profile.isFailure || reviews.isFailure || plans.isFailure) {
      emit(
        ConsultantProfileState(
          status: LegalLoadStatus.failure,
          errorCode:
              profile.failureOrNull?.code ??
              reviews.failureOrNull?.code ??
              plans.failureOrNull?.code,
        ),
      );
    } else {
      _holder.putProfile(profile.dataOrNull!);
      emit(
        ConsultantProfileState(
          status: LegalLoadStatus.loaded,
          reviews: reviews.dataOrNull!,
          plans: plans.dataOrNull!,
          hasMoreReviews: reviews.dataOrNull!.length == 20,
        ),
      );
    }
  }

  Future<void> loadMoreReviews() async {
    if (!state.hasMoreReviews || state.loadingMore || state.reviews.isEmpty) {
      return;
    }
    emit(
      ConsultantProfileState(
        status: state.status,
        reviews: state.reviews,
        plans: state.plans,
        saving: state.saving,
        loadingMore: true,
        hasMoreReviews: true,
      ),
    );
    final last = state.reviews.last;
    final result = await _repository.reviews(
      afterCreatedAt: last.createdAtRaw,
      afterRequestId: last.requestId,
    );
    if (isClosed) return;
    if (result.isFailure) {
      emit(
        ConsultantProfileState(
          status: state.status,
          reviews: state.reviews,
          plans: state.plans,
          hasMoreReviews: state.hasMoreReviews,
          errorCode: result.failureOrNull?.code,
        ),
      );
      return;
    }
    final additions = result.dataOrNull!;
    final known = state.reviews.map((item) => item.requestId).toSet();
    emit(
      ConsultantProfileState(
        status: state.status,
        reviews: [
          ...state.reviews,
          ...additions.where((item) => known.add(item.requestId)),
        ],
        plans: state.plans,
        hasMoreReviews: additions.length == 20,
      ),
    );
  }

  Future<void> save({
    required List<String> specialties,
    required String bio,
    required String rateEgp,
  }) async {
    final rate = int.tryParse(rateEgp.trim());
    String? code;
    if (specialties.isEmpty || specialties.length > 5) {
      code = 'invalid_specialties';
    }
    if (bio.trim().length > 300) code = 'invalid_bio';
    if (JobValidation.containsContactInfo(bio)) {
      code = 'contact_info_not_allowed';
    }
    if (rate == null || rate < 100 || rate > 10000) code = 'invalid_rate';
    if (code != null) {
      emit(
        ConsultantProfileState(
          status: state.status,
          reviews: state.reviews,
          plans: state.plans,
          hasMoreReviews: state.hasMoreReviews,
          errorCode: code,
        ),
      );
      return;
    }
    emit(
      ConsultantProfileState(
        status: state.status,
        reviews: state.reviews,
        plans: state.plans,
        saving: true,
        hasMoreReviews: state.hasMoreReviews,
      ),
    );
    final result = await _repository.updateProfile(
      specialties: specialties,
      bio: bio.trim(),
      hourlyRatePiasters: rate! * 100,
    );
    if (isClosed) return;
    if (result.isFailure) {
      emit(
        ConsultantProfileState(
          status: state.status,
          reviews: state.reviews,
          plans: state.plans,
          hasMoreReviews: state.hasMoreReviews,
          errorCode: result.failureOrNull?.code,
        ),
      );
    } else {
      await load();
    }
  }

  @override
  Future<void> close() async {
    _holder.clear();
    return super.close();
  }
}
