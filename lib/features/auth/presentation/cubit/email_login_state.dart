import 'package:equatable/equatable.dart';
import 'package:medarkan/core/error/failures.dart';

sealed class EmailLoginState extends Equatable {
  const EmailLoginState();

  @override
  List<Object?> get props => [];
}

final class EmailLoginInitial extends EmailLoginState {
  const EmailLoginInitial();
}

final class EmailLoginLoading extends EmailLoginState {
  const EmailLoginLoading();
}

final class EmailLoginSuccess extends EmailLoginState {
  const EmailLoginSuccess(this.email);

  final String email;

  @override
  List<Object?> get props => [email];
}

final class EmailLoginFailure extends EmailLoginState {
  const EmailLoginFailure(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
