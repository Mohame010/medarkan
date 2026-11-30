import 'package:medarkan/features/jobs/domain/entities/job.dart';
import 'package:medarkan/features/jobs/domain/entities/seeker_job.dart';
import 'package:medarkan/features/pharmacies/domain/entities/pharmacy.dart';

Job jobFixture({
  String id = '00000000-0000-4000-8000-000000000002',
  String status = 'open',
  DateTime? expiresAt,
  String createdAtRaw = '2026-10-19T10:20:30.123456+00:00',
}) => Job(
  id: id,
  pharmacyId: '00000000-0000-4000-8000-000000000001',
  pharmacyName: 'Test Pharmacy',
  pharmacyVerified: true,
  pharmacyLocationSet: true,
  title: 'Community pharmacist',
  description: 'A clear description with enough characters.',
  targetRole: 'pharmacist',
  employmentType: 'full_time',
  governorateId: 1,
  area: 'Downtown',
  salaryMinPiasters: 500000,
  salaryMaxPiasters: 700000,
  salaryPeriod: 'month',
  housingProvided: false,
  transportAllowance: true,
  status: status,
  expiresAt: expiresAt ?? DateTime.utc(2026, 11),
  createdAtRaw: createdAtRaw,
  updatedAt: DateTime.utc(2026, 10, 19),
);

Pharmacy pharmacyFixture({String status = 'verified', bool locationSet = true}) =>
    Pharmacy(
      id: '00000000-0000-4000-8000-000000000001',
      name: 'Test Pharmacy',
      licenseHolderName: 'Holder Name',
      managerName: 'Manager Name',
      licenseNumber: 'ABC-1',
      governorateId: 1,
      address: 'A complete pharmacy address',
      status: status,
      locationSet: locationSet,
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
    );

SeekerJob seekerJobFixture({
  String id = '00000000-0000-4000-8000-000000000002',
  String? description = 'Plain description with https://example.com and **text**.',
  String createdAtRaw = '2026-10-19T10:20:30.123456+00:00',
  double? distanceKm = 2.5,
}) => SeekerJob(
  id: id,
  title: 'Community pharmacist',
  description: description,
  targetRole: 'pharmacist',
  employmentType: 'full_time',
  area: 'Downtown',
  salaryMinPiasters: 500000,
  salaryMaxPiasters: 700000,
  salaryPeriod: 'month',
  housingProvided: true,
  transportAllowance: true,
  governorateId: 1,
  governorateNameAr: 'القاهرة',
  governorateNameEn: 'Cairo',
  pharmacyName: 'Test Pharmacy',
  createdAtRaw: createdAtRaw,
  expiresAt: DateTime.utc(2026, 11),
  distanceKm: distanceKm,
);
