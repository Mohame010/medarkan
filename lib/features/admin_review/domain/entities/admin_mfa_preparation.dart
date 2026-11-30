import 'package:equatable/equatable.dart';

class AdminMfaPreparation extends Equatable {
  const AdminMfaPreparation({
    required this.factorId,
    required this.isEnrollment,
    this.secret,
  });

  final String factorId;
  final bool isEnrollment;
  final String? secret;

  @override
  List<Object?> get props => [factorId, isEnrollment];
}
