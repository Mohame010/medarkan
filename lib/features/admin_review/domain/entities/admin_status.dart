import 'package:equatable/equatable.dart';

class AdminStatus extends Equatable {
  const AdminStatus({required this.isAdmin, required this.isAal2});

  final bool isAdmin;
  final bool isAal2;

  @override
  List<Object?> get props => [isAdmin, isAal2];
}
