import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/features/urgent/domain/entities/urgent_entities.dart';
import 'package:medarkan/features/urgent/domain/usecases/urgent_service_use_case.dart';
import 'package:medarkan/features/urgent/presentation/cubit/urgent_list_cubit.dart';
import 'package:mocktail/mocktail.dart';

class _MockUrgentService extends Mock implements UrgentServiceUseCase {}

void main() {
  late _MockUrgentService service;
  final request = UrgentRequest(
    id: '10000000-0000-4000-8000-000000000001',
    pharmacyName: 'Pharmacy',
    area: 'Dokki',
    startsAt: DateTime.utc(2026, 10, 25, 12),
    durationHours: 8,
    feePiasters: 50000,
    status: 'live',
    paymentStatus: 'paid',
    expiresAt: DateTime.utc(2026, 10, 25, 11),
    createdAtRaw: '2026-10-25T09:00:00Z',
  );

  setUp(() {
    service = _MockUrgentService();
  });

  blocTest<UrgentListCubit, UrgentListState>(
    'loads live requests',
    build: () {
      when(
        () => service.listLive(),
      ).thenAnswer((_) async => ApiResult.success(UrgentPage([request], null)));
      when(
        () => service.countLive(),
      ).thenAnswer((_) async => const ApiResult.success(1));
      return UrgentListCubit(service: service);
    },
    act: (cubit) => cubit.load(),
    expect: () => [
      isA<UrgentListState>().having(
        (state) => state.status,
        'status',
        UrgentLoadStatus.loading,
      ),
      isA<UrgentListState>()
          .having((state) => state.status, 'status', UrgentLoadStatus.loaded)
          .having((state) => state.items, 'items', [request]),
    ],
  );

  blocTest<UrgentListCubit, UrgentListState>(
    'maps offline failures to the offline state',
    build: () {
      when(() => service.listLive()).thenAnswer(
        (_) async => const ApiResult.failure(NetworkFailure(code: 'offline')),
      );
      return UrgentListCubit(service: service);
    },
    act: (cubit) => cubit.load(),
    expect: () => [
      isA<UrgentListState>().having(
        (state) => state.status,
        'status',
        UrgentLoadStatus.loading,
      ),
      isA<UrgentListState>().having(
        (state) => state.status,
        'status',
        UrgentLoadStatus.offline,
      ),
    ],
  );

  blocTest<UrgentListCubit, UrgentListState>(
    'marks the request responded after a successful response',
    build: () {
      when(
        () => service.respond(
          requestId: request.id,
          etaMinutes: 30,
          consent: true,
        ),
      ).thenAnswer(
        (_) async =>
            const ApiResult.success('20000000-0000-4000-8000-000000000002'),
      );
      return UrgentListCubit(service: service);
    },
    seed: () =>
        UrgentListState(status: UrgentLoadStatus.loaded, items: [request]),
    act: (cubit) => cubit.respond(request.id, 30, true),
    verify: (cubit) => expect(cubit.state.items.single.responded, isTrue),
  );
}
