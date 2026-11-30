import 'package:medarkan/features/pharmacies/domain/entities/pharmacy.dart';

class PharmacyModel extends Pharmacy {
  const PharmacyModel({
    required super.id,
    required super.name,
    required super.licenseHolderName,
    required super.managerName,
    required super.licenseNumber,
    required super.governorateId,
    required super.address,
    super.centerCode,
    super.areaCode,
    required super.status,
    required super.locationSet,
    required super.createdAt,
    required super.updatedAt,
  });

  factory PharmacyModel.fromMap(Map<String, dynamic> map) => PharmacyModel(
    id: map['id'] as String,
    name: map['name'] as String,
    licenseHolderName: map['license_holder_name'] as String,
    managerName: (map['manager_name'] as String?) ?? '',
    licenseNumber: map['license_number'] as String,
    governorateId: (map['governorate_id'] as num).toInt(),
    address: map['address'] as String,
    centerCode: map['center_code'] as String?,
    areaCode: map['area_code'] as String?,
    status: map['status'] as String,
    locationSet: map['location_set'] as bool,
    createdAt: DateTime.parse(map['created_at'] as String),
    updatedAt: DateTime.parse(map['updated_at'] as String),
  );
}
