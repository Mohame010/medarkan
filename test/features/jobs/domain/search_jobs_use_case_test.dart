import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/location/location_service.dart';
import 'package:medarkan/core/location/location_types.dart';
import 'package:medarkan/features/jobs/domain/entities/job_search_filters.dart';
import 'package:medarkan/features/jobs/domain/entities/seeker_job.dart';
import 'package:medarkan/features/jobs/domain/entities/seeker_job_page.dart';
import 'package:medarkan/features/jobs/domain/repositories/seeker_job_repository.dart';
import 'package:medarkan/features/jobs/domain/usecases/search_jobs_use_case.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepository extends Mock implements SeekerJobRepository {}

class _FakeFilters extends Fake implements JobSearchFilters {}

class _FakeLocationService implements AppLocationService {
  bool enabled = true;
  AppLocationPermission permission = AppLocationPermission.whileInUse;
  AppLocationPermission requestedPermission = AppLocationPermission.whileInUse;
  AppLocationAccuracyAuthorization authorization =
      AppLocationAccuracyAuthorization.precise;
  Stream<AppLocationReading> stream = const Stream.empty();

  @override
  Future<AppLocationPermission> checkPermission() async => permission;
  @override
  Future<AppLocationAccuracyAuthorization> getAccuracyAuthorization() async =>
      authorization;
  @override
  Stream<AppLocationReading> getPositionStream() => stream;
  @override
  Future<bool> isLocationServiceEnabled() async => enabled;
  @override
  Future<bool> openAppSettings() async => true;
  @override
  Future<bool> openLocationSettings() async => true;
  @override
  Future<AppLocationPermission> requestPermission() async =>
      requestedPermission;
}

void main() {
  setUpAll(() => registerFallbackValue(_FakeFilters()));

  late _MockRepository repository;
  late _FakeLocationService service;
  late SearchJobsUseCase useCase;

  setUp(() {
    repository = _MockRepository();
    service = _FakeLocationService();
    useCase = SearchJobsUseCase(
      repository: repository,
      locationService: service,
    );
  });

  test('rounds private coordinates to three decimals before searching', () async {
    service.stream = Stream.value(
      const AppLocationReading(
        latitude: 30.04449,
        longitude: 31.23571,
        accuracyMeters: 20,
      ),
    );
    when(
      () => repository.search(
        filters: any(named: 'filters'),
        latitude: any(named: 'latitude'),
        longitude: any(named: 'longitude'),
        after: any(named: 'after'),
      ),
    ).thenAnswer((_) async => const ApiResult.success(_emptyPage));

    expect(
      (await useCase.captureLocation()).status,
      AppLocationCaptureStatus.ready,
    );
    await useCase.search(filters: const JobSearchFilters(radiusKm: 10));

    verify(
      () => repository.search(
        filters: const JobSearchFilters(radiusKm: 10),
        latitude: 30.044,
        longitude: 31.236,
        after: null,
      ),
    ).called(1);
    expect(useCase.hasSessionLocation, isTrue);
  });

  test('distance removal clears coordinates and sends null location', () async {
    service.stream = Stream.value(_reading);
    when(
      () => repository.search(
        filters: any(named: 'filters'),
        latitude: any(named: 'latitude'),
        longitude: any(named: 'longitude'),
        after: any(named: 'after'),
      ),
    ).thenAnswer((_) async => const ApiResult.success(_emptyPage));
    await useCase.captureLocation();

    await useCase.search(filters: const JobSearchFilters());

    expect(useCase.hasSessionLocation, isFalse);
    verify(
      () => repository.search(
        filters: const JobSearchFilters(),
        latitude: null,
        longitude: null,
        after: null,
      ),
    ).called(1);
  });

  test('capture failure clears any previous coordinates', () async {
    service.stream = Stream.value(_reading);
    await useCase.captureLocation();
    expect(useCase.hasSessionLocation, isTrue);
    service.stream = Stream.error(StateError('failure'));

    expect(
      (await useCase.captureLocation()).status,
      AppLocationCaptureStatus.failed,
    );
    expect(useCase.hasSessionLocation, isFalse);
  });

  test('reports every permission and service state without coordinates', () async {
    service.enabled = false;
    expect(
      (await useCase.captureLocation()).status,
      AppLocationCaptureStatus.servicesDisabled,
    );
    service.enabled = true;
    service.permission = AppLocationPermission.denied;
    service.requestedPermission = AppLocationPermission.denied;
    expect(
      (await useCase.captureLocation()).status,
      AppLocationCaptureStatus.permissionDenied,
    );
    service.permission = AppLocationPermission.deniedForever;
    expect(
      (await useCase.captureLocation()).status,
      AppLocationCaptureStatus.permissionDeniedForever,
    );
    service.permission = AppLocationPermission.whileInUse;
    service.authorization = AppLocationAccuracyAuthorization.reduced;
    expect(
      (await useCase.captureLocation()).status,
      AppLocationCaptureStatus.lowAccuracy,
    );
    service.authorization = AppLocationAccuracyAuthorization.precise;
    service.stream = Stream.error(TimeoutException('timeout'));
    expect(
      (await useCase.captureLocation()).status,
      AppLocationCaptureStatus.timedOut,
    );
    expect(useCase.hasSessionLocation, isFalse);
  });

  test('dispose cancels an active stream and clears coordinates', () async {
    final listened = Completer<void>();
    final controller = StreamController<AppLocationReading>(
      onListen: listened.complete,
    );
    service.stream = controller.stream;
    final capture = useCase.captureLocation();
    await listened.future;

    await useCase.dispose();

    expect((await capture).status, AppLocationCaptureStatus.cancelled);
    expect(useCase.hasSessionLocation, isFalse);
    expect(controller.hasListener, isFalse);
    await controller.close();
  });

  test('distance search without a captured location fails locally', () async {
    final result = await useCase.search(
      filters: const JobSearchFilters(radiusKm: 5),
    );
    expect(result.failureOrNull?.code, 'location_required');
    verifyNever(
      () => repository.search(
        filters: any(named: 'filters'),
        latitude: any(named: 'latitude'),
        longitude: any(named: 'longitude'),
        after: any(named: 'after'),
      ),
    );
  });
}

const _reading = AppLocationReading(
  latitude: 30.0444,
  longitude: 31.2357,
  accuracyMeters: 20,
);

const _emptyPage = SeekerJobPage(
  items: <SeekerJob>[],
  nextCursor: null,
);
