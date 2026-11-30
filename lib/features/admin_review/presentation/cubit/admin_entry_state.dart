import 'package:equatable/equatable.dart';

class AdminEntryState extends Equatable {
  const AdminEntryState({this.isAdmin = false});
  final bool isAdmin;
  @override
  List<Object?> get props => [isAdmin];
}
