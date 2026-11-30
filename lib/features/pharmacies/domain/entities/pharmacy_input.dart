import 'package:equatable/equatable.dart';

class PharmacyInput extends Equatable {
  const PharmacyInput({
    required this.name,
    required this.licenseHolderName,
    required this.managerName,
    required this.licenseNumber,
    required this.governorateId,
    required this.address,
  });

  final String name;
  final String licenseHolderName;
  final String managerName;
  final String licenseNumber;
  final int governorateId;
  final String address;

  @override
  List<Object?> get props => [
    name,
    licenseHolderName,
    managerName,
    licenseNumber,
    governorateId,
    address,
  ];
}
