import 'package:equatable/equatable.dart';

sealed class OtpTarget extends Equatable {
  const OtpTarget({required this.destination});

  final String destination;

  @override
  List<Object?> get props => [destination];
}

final class PhoneTarget extends OtpTarget {
  const PhoneTarget(String phone) : super(destination: phone);
}

final class EmailTarget extends OtpTarget {
  const EmailTarget(String email) : super(destination: email);
}
