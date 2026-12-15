import 'package:equatable/equatable.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_legal_consultation.dart';

enum AdminLegalLoad { initial, loading, loaded, failure }

class AdminLegalConsultationsState extends Equatable {
  const AdminLegalConsultationsState({
    this.status = AdminLegalLoad.initial,
    this.items = const [],
    this.filterStatus,
    this.hasMore = false,
    this.loadingMore = false,
    this.actingId,
    this.action,
    this.errorCode,
    this.proposalsByRequestId = const {},
    this.loadingProposalsIds = const {},
  });

  final AdminLegalLoad status;
  final List<AdminLegalConsultation> items;
  final String? filterStatus;
  final bool hasMore;
  final bool loadingMore;
  final String? actingId;
  final String? action;
  final String? errorCode;
  final Map<String, List<AdminLegalProposal>> proposalsByRequestId;
  final Set<String> loadingProposalsIds;

  AdminLegalConsultationsState copyWith({
    AdminLegalLoad? status,
    List<AdminLegalConsultation>? items,
    String? Function()? filterStatus,
    bool? hasMore,
    bool? loadingMore,
    String? Function()? actingId,
    String? Function()? action,
    String? Function()? errorCode,
    Map<String, List<AdminLegalProposal>>? proposalsByRequestId,
    Set<String>? loadingProposalsIds,
  }) => AdminLegalConsultationsState(
    status: status ?? this.status,
    items: items ?? this.items,
    filterStatus: filterStatus == null ? this.filterStatus : filterStatus(),
    hasMore: hasMore ?? this.hasMore,
    loadingMore: loadingMore ?? this.loadingMore,
    actingId: actingId == null ? this.actingId : actingId(),
    action: action == null ? this.action : action(),
    errorCode: errorCode == null ? this.errorCode : errorCode(),
    proposalsByRequestId: proposalsByRequestId ?? this.proposalsByRequestId,
    loadingProposalsIds: loadingProposalsIds ?? this.loadingProposalsIds,
  );

  @override
  List<Object?> get props => [
    status,
    items,
    filterStatus,
    hasMore,
    loadingMore,
    actingId,
    action,
    errorCode,
    proposalsByRequestId,
    loadingProposalsIds,
  ];
}
