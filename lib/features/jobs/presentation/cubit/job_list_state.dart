import 'package:equatable/equatable.dart';
import 'package:medarkan/features/jobs/domain/entities/job.dart';
import 'package:medarkan/features/jobs/domain/entities/job_page.dart';
import 'package:medarkan/features/pharmacies/domain/entities/pharmacy.dart';

enum JobListStatus { initial, loading, loaded, loadingMore, offline, failure }

class JobListState extends Equatable {
  const JobListState({
    this.status = JobListStatus.initial,
    this.items = const [],
    this.pharmacies = const [],
    this.filter = JobListFilter.all,
    this.pharmacyId,
    this.nextCursor,
    this.errorCode,
  });

  final JobListStatus status;
  final List<Job> items;
  final List<Pharmacy> pharmacies;
  final JobListFilter filter;
  final String? pharmacyId;
  final JobCursor? nextCursor;
  final String? errorCode;

  bool get hasMore => nextCursor != null;

  JobListState copyWith({
    JobListStatus? status,
    List<Job>? items,
    List<Pharmacy>? pharmacies,
    JobListFilter? filter,
    String? Function()? pharmacyId,
    JobCursor? Function()? nextCursor,
    String? Function()? errorCode,
  }) => JobListState(
    status: status ?? this.status,
    items: items ?? this.items,
    pharmacies: pharmacies ?? this.pharmacies,
    filter: filter ?? this.filter,
    pharmacyId: pharmacyId == null ? this.pharmacyId : pharmacyId(),
    nextCursor: nextCursor == null ? this.nextCursor : nextCursor(),
    errorCode: errorCode == null ? this.errorCode : errorCode(),
  );

  @override
  List<Object?> get props => [
    status, items, pharmacies, filter, pharmacyId, nextCursor, errorCode,
  ];
}
