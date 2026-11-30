import 'dart:typed_data';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/features/jobs/domain/entities/job_validation.dart';
import 'package:medarkan/features/legal_consultations/domain/entities/legal_owner_entities.dart';
import 'package:medarkan/features/legal_consultations/domain/repositories/legal_owner_repository.dart';
import 'package:medarkan/features/legal_consultations/presentation/utils/legal_owner_memory_holder.dart';

enum LegalOwnerLoad { initial, loading, loaded, failure }

class LegalOwnerEntitlementsState extends Equatable {
  const LegalOwnerEntitlementsState({
    this.status = LegalOwnerLoad.initial,
    this.entitlements,
    this.errorCode,
  });
  final LegalOwnerLoad status;
  final LegalOwnerEntitlements? entitlements;
  final String? errorCode;
  @override
  List<Object?> get props => [status, entitlements, errorCode];
}

class LegalOwnerEntitlementsCubit extends Cubit<LegalOwnerEntitlementsState> {
  LegalOwnerEntitlementsCubit(this._repo)
    : super(const LegalOwnerEntitlementsState());
  final LegalOwnerRepository _repo;
  Future<void> load() async {
    emit(const LegalOwnerEntitlementsState(status: LegalOwnerLoad.loading));
    final r = await _repo.entitlements();
    if (isClosed) return;
    emit(
      r.isFailure
          ? LegalOwnerEntitlementsState(
              status: LegalOwnerLoad.failure,
              errorCode: r.failureOrNull?.code,
            )
          : LegalOwnerEntitlementsState(
              status: LegalOwnerLoad.loaded,
              entitlements: r.dataOrNull,
            ),
    );
  }
}

class LegalOwnerRequestListState extends Equatable {
  const LegalOwnerRequestListState({
    this.status = LegalOwnerLoad.initial,
    this.items = const [],
    this.hasMore = false,
    this.loadingMore = false,
    this.errorCode,
    this.filters = const LegalOwnerFilters(),
  });
  final LegalOwnerLoad status;
  final List<LegalOwnerRequest> items;
  final bool hasMore, loadingMore;
  final String? errorCode;
  final LegalOwnerFilters filters;
  @override
  List<Object?> get props => [
    status,
    items,
    hasMore,
    loadingMore,
    errorCode,
    filters,
  ];
}

class LegalOwnerRequestListCubit extends Cubit<LegalOwnerRequestListState> {
  LegalOwnerRequestListCubit(this._repo)
    : super(const LegalOwnerRequestListState());
  final LegalOwnerRepository _repo;
  static const page = 20;
  String? _cursorCreatedAt;
  String? _cursorId;
  int _loadGeneration = 0;

  List<LegalOwnerRequest> _visibleUnique(Iterable<LegalOwnerRequest> requests) {
    final byId = <String, LegalOwnerRequest>{};
    for (final request in requests) {
      if (request.status != 'draft') byId[request.id] = request;
    }
    return byId.values.toList(growable: false);
  }

  Future<void> load({bool refresh = false, LegalOwnerFilters? filters}) async {
    final selectedFilters = filters ?? state.filters;
    final generation = ++_loadGeneration;
    _cursorCreatedAt = null;
    _cursorId = null;
    emit(
      LegalOwnerRequestListState(
        status: LegalOwnerLoad.loading,
        filters: selectedFilters,
      ),
    );
    final r = await _repo.myRequests(filters: selectedFilters, limit: page);
    if (isClosed || generation != _loadGeneration) return;
    final raw = r.dataOrNull ?? const <LegalOwnerRequest>[];
    if (r.isSuccess) {
      _cursorCreatedAt = raw.isEmpty ? null : raw.last.createdAtRaw;
      _cursorId = raw.isEmpty ? null : raw.last.id;
    }
    emit(
      r.isFailure
          ? LegalOwnerRequestListState(
              status: LegalOwnerLoad.failure,
              errorCode: r.failureOrNull?.code,
              filters: selectedFilters,
            )
          : LegalOwnerRequestListState(
              status: LegalOwnerLoad.loaded,
              items: _visibleUnique(raw),
              hasMore: raw.length == page,
              filters: selectedFilters,
            ),
    );
  }

  Future<void> setStatusFilter(String? status) {
    if (state.filters.status == status) return Future.value();
    return load(filters: LegalOwnerFilters(status: status));
  }

  Future<void> loadMore() {
    if (!state.hasMore ||
        state.loadingMore ||
        _cursorCreatedAt == null ||
        _cursorId == null) {
      return Future.value();
    }
    final generation = _loadGeneration;
    final filters = state.filters;
    emit(
      LegalOwnerRequestListState(
        status: state.status,
        items: state.items,
        hasMore: state.hasMore,
        loadingMore: true,
        filters: state.filters,
      ),
    );
    return _repo
        .myRequests(
          filters: filters,
          afterCreatedAt: _cursorCreatedAt,
          afterId: _cursorId,
          limit: page,
        )
        .then((r) {
          if (isClosed || generation != _loadGeneration) return;
          if (r.isFailure) {
            emit(
              LegalOwnerRequestListState(
                status: state.status,
                items: state.items,
                hasMore: state.hasMore,
                errorCode: r.failureOrNull?.code,
                filters: filters,
              ),
            );
            return;
          }
          final raw = r.dataOrNull!;
          if (raw.isNotEmpty) {
            _cursorCreatedAt = raw.last.createdAtRaw;
            _cursorId = raw.last.id;
          }
          final ids = state.items.map((e) => e.id).toSet();
          final next = _visibleUnique(raw).where((e) => ids.add(e.id));
          emit(
            LegalOwnerRequestListState(
              status: LegalOwnerLoad.loaded,
              items: [...state.items, ...next],
              hasMore: raw.length == page,
              filters: filters,
            ),
          );
        });
  }
}

class LegalOwnerRequestDetailsState extends Equatable {
  const LegalOwnerRequestDetailsState({
    this.status = LegalOwnerLoad.initial,
    this.request,
    this.proposals = const [],
    this.hasMore = false,
    this.loadingMore = false,
    this.errorCode,
    this.action,
  });
  final LegalOwnerLoad status;
  final LegalOwnerRequest? request;
  final List<LegalOwnerProposal> proposals;
  final bool hasMore, loadingMore;
  final String? errorCode, action;
  @override
  List<Object?> get props => [
    status,
    request,
    proposals,
    hasMore,
    loadingMore,
    errorCode,
    action,
  ];
}

class LegalOwnerRequestDetailsCubit
    extends Cubit<LegalOwnerRequestDetailsState> {
  LegalOwnerRequestDetailsCubit(this._repo, this.requestId, this._holder)
    : super(const LegalOwnerRequestDetailsState());
  final LegalOwnerRepository _repo;
  final String requestId;
  final LegalOwnerMemoryHolder _holder;
  static const _proposalPage = 20;
  Future<void> load() async {
    emit(const LegalOwnerRequestDetailsState(status: LegalOwnerLoad.loading));
    final request = await _repo.request(requestId);
    if (isClosed) return;
    if (request.isFailure) {
      emit(
        LegalOwnerRequestDetailsState(
          status: LegalOwnerLoad.failure,
          errorCode: request.failureOrNull?.code,
        ),
      );
      return;
    }
    _holder.putRequest(request.dataOrNull!);
    final proposals = await _repo.proposals(requestId, limit: _proposalPage);
    if (isClosed) return;
    emit(
      LegalOwnerRequestDetailsState(
        status: proposals.isFailure
            ? LegalOwnerLoad.failure
            : LegalOwnerLoad.loaded,
        request: request.dataOrNull,
        proposals: proposals.dataOrNull ?? const [],
        hasMore: (proposals.dataOrNull?.length ?? 0) == _proposalPage,
        errorCode: proposals.failureOrNull?.code,
      ),
    );
  }

  Future<void> loadMoreProposals() async {
    if (!state.hasMore || state.loadingMore || state.proposals.isEmpty) return;
    emit(
      LegalOwnerRequestDetailsState(
        status: state.status,
        request: state.request,
        proposals: state.proposals,
        hasMore: state.hasMore,
        loadingMore: true,
      ),
    );
    final last = state.proposals.last;
    final result = await _repo.proposals(
      requestId,
      afterCreatedAt: last.createdAtRaw,
      afterId: last.id,
      limit: _proposalPage,
    );
    if (isClosed) return;
    if (result.isFailure) {
      emit(
        LegalOwnerRequestDetailsState(
          status: state.status,
          request: state.request,
          proposals: state.proposals,
          hasMore: state.hasMore,
          errorCode: result.failureOrNull?.code,
        ),
      );
      return;
    }
    final existing = state.proposals.map((proposal) => proposal.id).toSet();
    final next = result.dataOrNull!;
    emit(
      LegalOwnerRequestDetailsState(
        status: LegalOwnerLoad.loaded,
        request: state.request,
        proposals: [
          ...state.proposals,
          ...next.where((proposal) => existing.add(proposal.id)),
        ],
        hasMore: next.length == _proposalPage,
      ),
    );
  }

  Future<void> choose(String id) async {
    final r = await _repo.choose(id);
    if (isClosed) return;
    emit(
      LegalOwnerRequestDetailsState(
        status: state.status,
        request: state.request,
        proposals: state.proposals,
        hasMore: state.hasMore,
        action: r.isSuccess ? 'chosen' : null,
        errorCode: r.failureOrNull?.code,
      ),
    );
    if (r.isSuccess) await load();
  }

  Future<void> shortlist(String id) async {
    final result = await _repo.shortlist(id);
    if (isClosed) return;
    emit(
      LegalOwnerRequestDetailsState(
        status: state.status,
        request: state.request,
        proposals: state.proposals,
        hasMore: state.hasMore,
        action: result.isSuccess ? 'shortlisted' : null,
        errorCode: result.failureOrNull?.code,
      ),
    );
    if (result.isSuccess) await load();
  }

  Future<void> cancel() async {
    final r = await _repo.cancel(requestId);
    if (isClosed) return;
    emit(
      LegalOwnerRequestDetailsState(
        status: state.status,
        request: state.request,
        proposals: state.proposals,
        action: r.isSuccess ? 'cancelled' : null,
        errorCode: r.failureOrNull?.code,
      ),
    );
    if (r.isSuccess) await load();
  }

  Future<void> complete() async {
    final r = await _repo.complete(requestId);
    if (isClosed) return;
    emit(
      LegalOwnerRequestDetailsState(
        status: state.status,
        request: state.request,
        proposals: state.proposals,
        action: r.isSuccess ? 'completed' : null,
        errorCode: r.failureOrNull?.code,
      ),
    );
    if (r.isSuccess) await load();
  }

  Future<void> review(int stars, String comment) async {
    final clean = comment.trim();
    if (stars < 1 || stars > 5) {
      emit(
        LegalOwnerRequestDetailsState(
          status: state.status,
          request: state.request,
          proposals: state.proposals,
          errorCode: 'invalid_stars',
        ),
      );
      return;
    }
    if (clean.length > 800) {
      emit(
        LegalOwnerRequestDetailsState(
          status: state.status,
          request: state.request,
          proposals: state.proposals,
          errorCode: 'invalid_comment',
        ),
      );
      return;
    }
    if (JobValidation.containsContactInfo(clean)) {
      emit(
        LegalOwnerRequestDetailsState(
          status: state.status,
          request: state.request,
          proposals: state.proposals,
          errorCode: 'contact_info_not_allowed',
        ),
      );
      return;
    }
    final r = await _repo.review(requestId, stars, clean);
    if (isClosed) return;
    emit(
      LegalOwnerRequestDetailsState(
        status: state.status,
        request: state.request,
        proposals: state.proposals,
        action: r.isSuccess ? 'reviewed' : null,
        errorCode: r.failureOrNull?.code,
      ),
    );
  }

  @override
  Future<void> close() {
    _holder.clear();
    return super.close();
  }
}

class LegalRequestDraftState extends Equatable {
  const LegalRequestDraftState({
    this.status = LegalOwnerLoad.initial,
    this.pageCount = 0,
    this.uploaded = 0,
    this.progress = 0,
    this.errorCode,
    this.published = false,
  });
  final LegalOwnerLoad status;
  final int pageCount, uploaded;
  final double progress;
  final String? errorCode;
  final bool published;
  @override
  List<Object?> get props => [
    status,
    pageCount,
    uploaded,
    progress,
    errorCode,
    published,
  ];
}

class LegalRequestDraftCubit extends Cubit<LegalRequestDraftState> {
  LegalRequestDraftCubit(this._repo, this._holder)
    : super(const LegalRequestDraftState());
  final LegalOwnerRepository _repo;
  final LegalOwnerMemoryHolder _holder;

  List<int> get stagedPages => _holder.pages.toList(growable: false)..sort();
  Uint8List? stagedPage(int page) => _holder.page(page);

  void stagePage(int page, Uint8List bytes) {
    _holder.putPage(page, bytes);
    emit(
      LegalRequestDraftState(
        status: LegalOwnerLoad.loaded,
        pageCount: _holder.pages.length,
        uploaded: state.uploaded,
        progress: state.progress,
      ),
    );
  }

  Future<bool> create({
    required String category,
    required String urgency,
    required String title,
    required String description,
    String? pharmacyId,
    String? consultantId,
    String? contactPhone,
  }) async {
    emit(
      LegalRequestDraftState(
        status: LegalOwnerLoad.loading,
        pageCount: _holder.pages.length,
      ),
    );
    final r = await _repo.createDraft(
      category: category,
      urgency: urgency,
      title: title,
      description: description,
      pharmacyId: pharmacyId,
      consultantId: consultantId,
      contactPhone: contactPhone,
    );
    if (isClosed) return false;
    if (r.isFailure) {
      emit(
        LegalRequestDraftState(
          status: LegalOwnerLoad.failure,
          pageCount: _holder.pages.length,
          errorCode: r.failureOrNull?.code,
        ),
      );
      return false;
    }
    _holder.putDraft(r.dataOrNull!.requestId, r.dataOrNull!.uploadBatchId);
    emit(
      LegalRequestDraftState(
        status: LegalOwnerLoad.loaded,
        pageCount: _holder.pages.length,
      ),
    );
    return true;
  }

  Future<void> addPage(int page, List<int> bytes) async {
    final batch = _holder.batchId;
    if (batch == null) return;
    _holder.putPage(page, Uint8List.fromList(bytes));
    emit(
      LegalRequestDraftState(
        status: LegalOwnerLoad.loaded,
        pageCount: _holder.pages.length,
        uploaded: state.uploaded,
        progress: state.progress,
      ),
    );
    final r = await _repo.upload(batch, page, _holder.page(page)!);
    if (isClosed) return;
    emit(
      LegalRequestDraftState(
        status: r.isFailure ? LegalOwnerLoad.failure : LegalOwnerLoad.loaded,
        pageCount: _holder.pages.length,
        uploaded: r.isSuccess ? state.uploaded + 1 : state.uploaded,
        progress: r.isSuccess ? 1 : 0,
        errorCode: r.failureOrNull?.code,
      ),
    );
  }

  Future<bool> uploadStagedPages() async {
    final batch = _holder.batchId;
    if (batch == null || _holder.pages.isEmpty) return false;
    final pages = _holder.pages.toList(growable: false)..sort();
    var uploaded = 0;
    for (final page in pages) {
      final bytes = _holder.page(page);
      if (bytes == null) continue;
      emit(
        LegalRequestDraftState(
          status: LegalOwnerLoad.loading,
          pageCount: pages.length,
          uploaded: uploaded,
          progress: uploaded / pages.length,
        ),
      );
      final result = await _repo.upload(batch, page, bytes);
      if (isClosed) return false;
      if (result.isFailure) {
        emit(
          LegalRequestDraftState(
            status: LegalOwnerLoad.failure,
            pageCount: pages.length,
            uploaded: uploaded,
            progress: uploaded / pages.length,
            errorCode: result.failureOrNull?.code,
          ),
        );
        return false;
      }
      uploaded++;
    }
    emit(
      LegalRequestDraftState(
        status: LegalOwnerLoad.loaded,
        pageCount: pages.length,
        uploaded: uploaded,
        progress: 1,
      ),
    );
    return true;
  }

  Future<void> publish() async {
    final id = _holder.draftId;
    if (id == null) return;
    final r = await _repo.publish(id);
    if (isClosed) return;
    emit(
      LegalRequestDraftState(
        status: r.isSuccess ? LegalOwnerLoad.loaded : LegalOwnerLoad.failure,
        pageCount: _holder.pages.length,
        uploaded: state.uploaded,
        published: r.isSuccess,
        errorCode: r.failureOrNull?.code,
      ),
    );
  }

  Future<void> removePage(int page) async {
    final batch = _holder.batchId;
    if (batch != null) await _repo.removeUpload(batch, page);
    _holder.removePage(page);
    emit(
      LegalRequestDraftState(
        status: LegalOwnerLoad.loaded,
        pageCount: _holder.pages.length,
        uploaded: state.uploaded > 0 ? state.uploaded - 1 : 0,
      ),
    );
  }

  @override
  Future<void> close() {
    _holder.clear();
    return super.close();
  }
}

class LegalDirectoryState extends Equatable {
  const LegalDirectoryState({
    this.status = LegalOwnerLoad.initial,
    this.items = const [],
    this.hasMore = false,
    this.loadingMore = false,
    this.errorCode,
  });
  final LegalOwnerLoad status;
  final List<LegalDirectoryConsultant> items;
  final bool hasMore, loadingMore;
  final String? errorCode;
  @override
  List<Object?> get props => [status, items, hasMore, loadingMore, errorCode];
}

class LegalDirectoryCubit extends Cubit<LegalDirectoryState> {
  LegalDirectoryCubit(this._repo) : super(const LegalDirectoryState());
  final LegalOwnerRepository _repo;
  String? specialty;
  int? governorate;
  double? minRating;
  int? maxRate;
  String sort = 'rating';
  Future<void> load({bool refresh = false}) async {
    emit(const LegalDirectoryState(status: LegalOwnerLoad.loading));
    final r = await _repo.consultants(
      specialty: specialty,
      governorateId: governorate,
      minRating: minRating,
      maxRatePiasters: maxRate,
      sort: sort,
    );
    if (isClosed) return;
    emit(
      r.isFailure
          ? LegalDirectoryState(
              status: LegalOwnerLoad.failure,
              errorCode: r.failureOrNull?.code,
            )
          : LegalDirectoryState(
              status: LegalOwnerLoad.loaded,
              items: r.dataOrNull!,
              hasMore: r.dataOrNull!.length == 20,
            ),
    );
  }

  Future<void> reloadFilters({
    String? specialty,
    int? governorate,
    double? minRating,
    int? maxRate,
    String? sort,
  }) async {
    this.specialty = specialty ?? this.specialty;
    this.governorate = governorate ?? this.governorate;
    this.minRating = minRating ?? this.minRating;
    this.maxRate = maxRate ?? this.maxRate;
    if (sort != null) this.sort = sort;
    await load(refresh: true);
  }
}
