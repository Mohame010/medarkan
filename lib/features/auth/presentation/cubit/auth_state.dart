import 'package:equatable/equatable.dart';
import 'package:medarkan/features/auth/domain/entities/auth_user.dart';

enum RegistrationStatus { resolving, complete, incomplete, error }

sealed class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

final class AuthInitial extends AuthState {
  const AuthInitial();
}

final class Unauthenticated extends AuthState {
  const Unauthenticated();
}

final class Authenticated extends AuthState {
  const Authenticated({
    required this.user,
    this.registrationStatus = RegistrationStatus.resolving,
    this.roles = const [],
    this.roleErrorMessage,
  });

  final AuthUser user;
  final RegistrationStatus registrationStatus;
  final List<String> roles;
  final String? roleErrorMessage;

  Authenticated copyWith({
    AuthUser? user,
    RegistrationStatus? registrationStatus,
    List<String>? roles,
    String? Function()? roleErrorMessage,
  }) {
    return Authenticated(
      user: user ?? this.user,
      registrationStatus: registrationStatus ?? this.registrationStatus,
      roles: roles ?? this.roles,
      roleErrorMessage: roleErrorMessage != null
          ? roleErrorMessage()
          : this.roleErrorMessage,
    );
  }

  @override
  List<Object?> get props => [
    user,
    registrationStatus,
    roles,
    roleErrorMessage,
  ];
}
