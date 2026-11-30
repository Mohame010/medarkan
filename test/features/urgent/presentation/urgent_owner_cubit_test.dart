import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/location/egypt_admin_location.dart';
import 'package:medarkan/core/location/egypt_location_repository.dart';
import 'package:medarkan/features/pharmacies/domain/entities/pharmacy.dart';
import 'package:medarkan/features/pharmacies/domain/usecases/list_my_pharmacies_use_case.dart';
import 'package:medarkan/features/urgent/domain/entities/urgent_entities.dart';
import 'package:medarkan/features/urgent/domain/usecases/urgent_service_use_case.dart';
import 'package:medarkan/features/urgent/presentation/cubit/urgent_owner_cubit.dart';
import 'package:mocktail/mocktail.dart';

class _MockUrgentService extends Mock implements UrgentServiceUseCase {}

class _FakePharmacies extends Fake implements ListMyPharmaciesUseCase {
  @override
  Future<ApiResult<List<Pharmacy>>> call() async => const ApiResult.success([]);
}

class _FakeLocations implements EgyptLocationRepository {
  @override
  Future<ApiResult<List<EgyptCenter>>> getCentersForGovernorates(
    Iterable<int> governorateIds,
  ) async => const ApiResult.success([]);
}

UrgentRequest _request(String id, String status) => UrgentRequest(
  id: id,
  pharmacyName: 'Pharmacy',
  area: 'Dokki',
  startsAt: DateTime(2026, 10, 28),
  durationHours: 8,
  feePiasters: 50000,
  status: status,
  paymentStatus: 'paid',
  createdAtRaw: '2026-10-27T10:00:00Z',
);

final _submittedResponse = UrgentOwnerResponse(
  id: 'response-1',
  status: 'submitted',
  etaMinutes: 30,
  fullName: 'Applicant',
  graduationYear: 2024,
  createdAt: DateTime(2026, 10, 27),
);

final _chosenResponse = UrgentOwnerResponse(
  id: 'response-1',
  status: 'chosen',
  etaMinutes: 30,
  fullName: 'Applicant',
  graduationYear: 2024,
  createdAt: DateTime(2026, 10, 27),
);

void main() {
  test('separates matched and completed requests into successful requests', () {
    final state = UrgentOwnerState(
      requests: [
        _request('live', 'live'),
        _request('matched', 'matched'),
        _request('completed', 'completed'),
        _request('cancelled', 'cancelled'),
      ],
    );

    expect(state.successfulRequests.map((request) => request.id), [
      'matched',
      'completed',
    ]);
    expect(state.urgentRequests.map((request) => request.id), [
      'live',
      'cancelled',
    ]);
  });

  test('chooses the applicant before requesting contact details', () async {
    final calls = <String>[];
    final service = _MockUrgentService();
    var wasChosen = false;

    when(() => service.responses('request-1')).thenAnswer(
      (_) async => ApiResult.success([
        if (wasChosen) _chosenResponse else _submittedResponse,
      ]),
    );
    when(() => service.choose('response-1')).thenAnswer((_) async {
      calls.add('choose');
      wasChosen = true;
      return const ApiResult.success(null);
    });
    when(() => service.listMine()).thenAnswer(
      (_) async => ApiResult.success(
        UrgentPage([_request('request-1', 'matched')], null),
      ),
    );
    when(() => service.ownerResponseContact('response-1')).thenAnswer((
      _,
    ) async {
      calls.add('contact');
      expect(wasChosen, isTrue);
      return const ApiResult.success('+201000000000');
    });

    final cubit = UrgentOwnerCubit(
      service: service,
      pharmacies: _FakePharmacies(),
      locations: _FakeLocations(),
    );
    await cubit.loadResponses('request-1');

    final phone = await cubit.chooseAndGetContact('response-1');

    expect(phone, '+201000000000');
    expect(calls, ['choose', 'contact']);
    expect(cubit.state.requests.single.status, 'matched');
    expect(cubit.state.responses, [_chosenResponse]);
    expect(cubit.state.choosingResponseId, isNull);
    await cubit.close();
  });
}
