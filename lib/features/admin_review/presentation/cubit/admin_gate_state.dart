import 'package:equatable/equatable.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_status.dart';

enum AdminGatePhase { loading, known, error }

class AdminGateState extends Equatable {
  const AdminGateState({required this.phase, this.status});
  const AdminGateState.loading() : this(phase: AdminGatePhase.loading);
  const AdminGateState.error() : this(phase: AdminGatePhase.error);

  final AdminGatePhase phase;
  final AdminStatus? status;

  @override
  List<Object?> get props => [phase, status];
}
