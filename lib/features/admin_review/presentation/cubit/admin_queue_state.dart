import 'package:equatable/equatable.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_queue_item.dart';

enum AdminQueuePhase { loading, loaded, error }

class AdminQueueState extends Equatable {
  const AdminQueueState({
    this.phase = AdminQueuePhase.loading,
    this.items = const [],
    this.hasMore = true,
    this.isRefreshing = false,
    this.isLoadingMore = false,
    this.errorCode,
  });

  final AdminQueuePhase phase;
  final List<AdminQueueItem> items;
  final bool hasMore;
  final bool isRefreshing;
  final bool isLoadingMore;
  final String? errorCode;

  AdminQueueState copyWith({
    AdminQueuePhase? phase,
    List<AdminQueueItem>? items,
    bool? hasMore,
    bool? isRefreshing,
    bool? isLoadingMore,
    String? Function()? errorCode,
  }) => AdminQueueState(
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
