import 'package:equatable/equatable.dart';

class Pharmacy extends Equatable {
  const Pharmacy({
    required this.id,
    required this.name,
    required this.licenseHolderName,
    required this.managerName,
    required this.licenseNumber,
    required this.governorateId,
    required this.address,
    this.centerCode,
    this.areaCode,
    required this.status,
    required this.locationSet,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final String licenseHolderName;
  final String managerName;
  final String licenseNumber;
  final int governorateId;
  final String address;
  final String? centerCode;
  final String? areaCode;
  final String status;
  final bool locationSet;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get canEdit => status == 'unverified' || status == 'rejected';
  bool get locationLocked => status == 'verified' && locationSet;

  @override
  List<Object?> get props => [
    id,
    name,
    licenseHolderName,
    managerName,
    licenseNumber,
    governorateId,
    address,
    centerCode,
    areaCode,
    status,
    locationSet,
    createdAt,
    updatedAt,
  ];
}
