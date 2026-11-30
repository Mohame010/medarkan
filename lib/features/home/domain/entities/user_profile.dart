import 'package:equatable/equatable.dart';

class UserProfile extends Equatable {
  const UserProfile({
    required this.id,
    required this.fullName,
    required this.verificationStatus,
  });

  final String id;
  final String fullName;
  final String verificationStatus;

  bool get isUnverified => verificationStatus == 'unverified';
  bool get isPending => verificationStatus == 'pending';
  bool get isVerified => verificationStatus == 'verified';
  bool get isRejected => verificationStatus == 'rejected';

  @override
  List<Object?> get props => [id, fullName, verificationStatus];
}
