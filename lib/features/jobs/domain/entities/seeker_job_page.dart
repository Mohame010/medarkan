import 'package:equatable/equatable.dart';
import 'package:medarkan/features/jobs/domain/entities/seeker_job.dart';

class SeekerJobCursor extends Equatable {
  const SeekerJobCursor({required this.createdAtRaw, required this.id});

  final String createdAtRaw;
  final String id;

  @override
  List<Object> get props => [createdAtRaw, id];
}

class SeekerJobPage extends Equatable {
  const SeekerJobPage({required this.items, required this.nextCursor});

  final List<SeekerJob> items;
  final SeekerJobCursor? nextCursor;

  @override
  List<Object?> get props => [items, nextCursor];
}
