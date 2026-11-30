import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/location/location_types.dart';
import 'package:medarkan/features/pharmacies/domain/entities/pharmacy.dart';
import 'package:medarkan/features/pharmacies/domain/usecases/capture_pharmacy_location_use_case.dart';
import 'package:medarkan/features/pharmacies/domain/usecases/get_pharmacy_use_case.dart';
import 'package:medarkan/features/pharmacies/presentation/cubit/pharmacy_location_cubit.dart';
import 'package:medarkan/features/pharmacies/presentation/cubit/pharmacy_location_state.dart';
import 'package:mocktail/mocktail.dart';

class MockGetPharmacy extends Mock implements GetPharmacyUseCase {}

class MockCaptureLocation extends Mock
    implements CapturePharmacyLocationUseCase {}

void main() {
  late MockGetPharmacy getPharmacy;
  late MockCaptureLocation captureLocation;

  setUp(() {
    getPharmacy = MockGetPharmacy();
    captureLocation = MockCaptureLocation();
    when(() => captureLocation.cancel()).thenAnswer((_) async {});
  });

  test(
    'verified pharmacy without location gets permanent warning state',
    () async {
      when(
        () => getPharmacy('pharmacy-id'),
      ).thenAnswer((_) async => ApiResult.success(_verifiedPharmacy));
      final cubit = _buildCubit(getPharmacy, captureLocation);

      await cubit.load();

      expect(cubit.state.status, PharmacyLocationStatus.rationale);
      expect(cubit.state.isVerifiedWithoutLocation, isTrue);
      await cubit.close();
    },
  );

  test('verified pharmacy with location is locked', () async {
    when(() => getPharmacy('pharmacy-id')).thenAnswer(
      (_) async =>
          ApiResult.success(_verifiedPharmacy.copyWithLocationForTest(true)),
    );
    final cubit = _buildCubit(getPharmacy, captureLocation);

    await cubit.load();

    expect(cubit.state.status, PharmacyLocationStatus.locked);
    await cubit.close();
  });

  test('approximate-only capture enters the low accuracy state', () async {
    when(() => captureLocation.capture()).thenAnswer(
      (_) async => const AppLocationCaptureResult(
        AppLocationCaptureStatus.lowAccuracy,
        requiresPreciseLocation: true,
      ),
    );
    final cubit = _buildCubit(getPharmacy, captureLocation);

    await cubit.capture();

    expect(cubit.state.status, PharmacyLocationStatus.lowAccuracy);
    await cubit.close();
  });

  test('confirmation state contains no coordinates', () async {
    when(() => captureLocation.capture()).thenAnswer(
      (_) async => const AppLocationCaptureResult(
        AppLocationCaptureStatus.ready,
        quality: AppLocationAccuracyQuality.excellent,
      ),
    );
    final cubit = _buildCubit(getPharmacy, captureLocation);

    await cubit.capture();

    expect(cubit.state.status, PharmacyLocationStatus.confirmation);
    expect(cubit.state.props.whereType<double>(), isEmpty);
    expect(cubit.state.toString(), isNot(contains('30.0444')));
    expect(cubit.state.toString(), isNot(contains('31.2357')));
    await cubit.close();
  });

  test('closing the cubit cancels and clears its factory use case', () async {
    final cubit = _buildCubit(getPharmacy, captureLocation);
    await cubit.close();
    verify(() => captureLocation.cancel()).called(1);
  });
}

PharmacyLocationCubit _buildCubit(
  GetPharmacyUseCase getPharmacy,
  CapturePharmacyLocationUseCase captureLocation,
) => PharmacyLocationCubit(
  pharmacyId: 'pharmacy-id',
  getPharmacy: getPharmacy,
  captureLocation: captureLocation,
);

final _verifiedPharmacy = Pharmacy(
  id: 'pharmacy-id',
  name: 'Pharmacy',
  licenseHolderName: 'Owner Name',
  managerName: 'Manager Name',
  licenseNumber: '123',
  governorateId: 1,
  address: 'Address',
  status: 'verified',
  locationSet: false,
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
);

extension on Pharmacy {
  Pharmacy copyWithLocationForTest(bool value) => Pharmacy(
    id: id,
    name: name,
    licenseHolderName: licenseHolderName,
    managerName: managerName,
    licenseNumber: licenseNumber,
    governorateId: governorateId,
    address: address,
    status: status,
    locationSet: value,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );
}
