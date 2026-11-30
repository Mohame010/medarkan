import 'package:equatable/equatable.dart';
import 'package:medarkan/features/jobs/domain/entities/job.dart';

enum JobListFilter { all, open, closed, expired }

class JobCursor extends Equatable {
  const JobCursor({required this.createdAtRaw, required this.id});

  final String createdAtRaw;
  final String id;

  @override
  List<Object> get props => [createdAtRaw, id];
}

class JobPage extends Equatable {
  const JobPage({required this.items, required this.nextCursor});

  final List<Job> items;
  final JobCursor? nextCursor;

  @override
  List<Object?> get props => [items, nextCursor];
}
