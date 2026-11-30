import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/core/location/location_types.dart';
import 'package:medarkan/features/pharmacies/domain/repositories/pharmacy_location_service.dart';
import 'package:medarkan/features/pharmacies/domain/repositories/pharmacy_repository.dart';
import 'package:medarkan/features/pharmacies/domain/usecases/capture_pharmacy_location_use_case.dart';
import 'package:mocktail/mocktail.dart';

class MockPharmacyRepository extends Mock implements PharmacyRepository {}

class FakeLocationService implements PharmacyLocationService {
  bool servicesEnabled = true;
  AppLocationPermission permission = AppLocationPermission.whileInUse;
  AppLocationPermission requestedPermission = AppLocationPermission.whileInUse;
  AppLocationAccuracyAuthorization authorization =
      AppLocationAccuracyAuthorization.precise;
  Stream<AppLocationReading> stream = const Stream.empty();
  Future<bool>? servicesEnabledFuture;

  @override
  Future<AppLocationPermission> checkPermission() async => permission;

  @override
  Future<AppLocationAccuracyAuthorization>
  getAccuracyAuthorization() async => authorization;

  @override
  Stream<AppLocationReading> getPositionStream() => stream;

  @override
  Future<bool> isLocationServiceEnabled() async =>
      servicesEnabledFuture ?? servicesEnabled;

  @override
  Future<bool> openAppSettings() async => true;

  @override
  Future<bool> openLocationSettings() async => true;

  @override
  Future<AppLocationPermission> requestPermission() async =>
      requestedPermission;
}

void main() {
  late FakeLocationService service;
  late MockPharmacyRepository repository;
  late CapturePharmacyLocationUseCase useCase;

  setUp(() {
    service = FakeLocationService();
    repository = MockPharmacyRepository();
    useCase = CapturePharmacyLocationUseCase(
      locationService: service,
      pharmacyRepository: repository,
    );
  });

  test('reports disabled services', () async {
    service.servicesEnabled = false;
    expect(
      (await useCase.capture()).status,
      AppLocationCaptureStatus.servicesDisabled,
    );
  });

  test('reports denied permission after requesting it', () async {
    service.permission = AppLocationPermission.denied;
    service.requestedPermission = AppLocationPermission.denied;
    expect(
      (await useCase.capture()).status,
      AppLocationCaptureStatus.permissionDenied,
    );
  });

  test('reports permanently denied permission', () async {
    service.permission = AppLocationPermission.deniedForever;
    expect(
      (await useCase.capture()).status,
      AppLocationCaptureStatus.permissionDeniedForever,
    );
  });

  test('reports approximate-only authorization as low accuracy', () async {
    service.authorization = AppLocationAccuracyAuthorization.reduced;
    final result = await useCase.capture();
    expect(result.status, AppLocationCaptureStatus.lowAccuracy);
    expect(result.requiresPreciseLocation, isTrue);
  });

  test('reports a poor reading as low accuracy', () async {
    service.stream = Stream.value(
      const AppLocationReading(
        latitude: 30.0444,
        longitude: 31.2357,
        accuracyMeters: 140,
      ),
    );
    final result = await useCase.capture();
    expect(result.status, AppLocationCaptureStatus.lowAccuracy);
    expect(result.requiresPreciseLocation, isTrue);
    expect(useCase.hasPendingCoordinates, isFalse);
  });

  test('reports a deterministic stream timeout', () async {
    service.stream = Stream.error(TimeoutException('test timeout'));
    expect(
      (await useCase.capture()).status,
      AppLocationCaptureStatus.timedOut,
    );
  });

  test('reports an unexpected position error', () async {
    service.stream = Stream.error(StateError('test failure'));
    expect(
      (await useCase.capture()).status,
      AppLocationCaptureStatus.failed,
    );
  });

  test('clears private coordinates after successful confirmation', () async {
    service.stream = Stream.value(_goodReading);
    when(
      () => repository.setLocation(
        pharmacyId: 'pharmacy-id',
        latitude: 30.0444,
        longitude: 31.2357,
      ),
    ).thenAnswer((_) async => const ApiResult.success(null));

    expect(
      (await useCase.capture()).status,
      AppLocationCaptureStatus.ready,
    );
    expect(useCase.hasPendingCoordinates, isTrue);
    expect((await useCase.confirm('pharmacy-id')).isSuccess, isTrue);
    expect(useCase.hasPendingCoordinates, isFalse);
  });

  test('clears private coordinates after failed confirmation', () async {
    service.stream = Stream.value(_goodReading);
    when(
      () => repository.setLocation(
        pharmacyId: any(named: 'pharmacyId'),
        latitude: any(named: 'latitude'),
        longitude: any(named: 'longitude'),
      ),
    ).thenAnswer(
      (_) async => const ApiResult.failure(NetworkFailure(code: 'offline')),
    );

    await useCase.capture();
    expect((await useCase.confirm('pharmacy-id')).isFailure, isTrue);
    expect(useCase.hasPendingCoordinates, isFalse);
  });

  test(
    'cancellation completes capture and clears private coordinates',
    () async {
      final listened = Completer<void>();
      final controller = StreamController<AppLocationReading>(
        onListen: listened.complete,
      );
      service.stream = controller.stream;
      final capture = useCase.capture();
      await listened.future;
      await useCase.cancel();

      expect((await capture).status, AppLocationCaptureStatus.cancelled);
      expect(useCase.hasPendingCoordinates, isFalse);
      expect(controller.hasListener, isFalse);
      await controller.close();
    },
  );

  test(
    'cancellation during a platform check cannot retain coordinates',
    () async {
      final serviceCheck = Completer<bool>();
      service.servicesEnabledFuture = serviceCheck.future;
      service.stream = Stream.value(_goodReading);
      final capture = useCase.capture();

      await useCase.cancel();
      serviceCheck.complete(true);

      expect((await capture).status, AppLocationCaptureStatus.cancelled);
      expect(useCase.hasPendingCoordinates, isFalse);
    },
  );
}

const _goodReading = AppLocationReading(
  latitude: 30.0444,
  longitude: 31.2357,
  accuracyMeters: 20,
);
