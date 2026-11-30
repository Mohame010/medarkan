import 'package:equatable/equatable.dart';
import 'package:medarkan/core/error/failures.dart';

sealed class PhoneLoginState extends Equatable {
  const PhoneLoginState();

  @override
  List<Object?> get props => [];
}

final class PhoneLoginInitial extends PhoneLoginState {
  const PhoneLoginInitial();
}

final class PhoneLoginLoading extends PhoneLoginState {
  const PhoneLoginLoading();
}

final class PhoneLoginSuccess extends PhoneLoginState {
  const PhoneLoginSuccess(this.normalizedPhone);

  final String normalizedPhone;

  @override
  List<Object?> get props => [normalizedPhone];
}

final class PhoneLoginFailure extends PhoneLoginState {
  const PhoneLoginFailure(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
