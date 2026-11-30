import 'package:equatable/equatable.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_pharmacy_queue_item.dart';

enum AdminPharmacyQueuePhase { initial, loading, loaded, error }

class AdminPharmacyQueueState extends Equatable {
  const AdminPharmacyQueueState({
    this.phase = AdminPharmacyQueuePhase.initial,
    this.items = const [],
    this.hasMore = true,
    this.isRefreshing = false,
    this.isLoadingMore = false,
    this.errorCode,
  });

  final AdminPharmacyQueuePhase phase;
  final List<AdminPharmacyQueueItem> items;
  final bool hasMore;
  final bool isRefreshing;
  final bool isLoadingMore;
  final String? errorCode;

  AdminPharmacyQueueItem? itemById(String requestId) =>
      items.where((item) => item.requestId == requestId).firstOrNull;

  AdminPharmacyQueueState copyWith({
    AdminPharmacyQueuePhase? phase,
    List<AdminPharmacyQueueItem>? items,
    bool? hasMore,
    bool? isRefreshing,
    bool? isLoadingMore,
    String? Function()? errorCode,
  }) => AdminPharmacyQueueState(
    phase: phase ?? this.phase,
    items: items ?? this.items,
    hasMore: hasMore ?? this.hasMore,
    isRefreshing: isRefreshing ?? this.isRefreshing,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    errorCode: errorCode != null ? errorCode() : this.errorCode,
  );

  @override
  List<Object?> get props => [
    phase,
    items,
    hasMore,
    isRefreshing,
    isLoadingMore,
    errorCode,
  ];
}
