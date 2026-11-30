import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_pharmacy_queue_item.dart';
import 'package:medarkan/features/admin_review/domain/usecases/list_admin_pharmacy_queue_use_case.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_pharmacy_queue_cubit.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_pharmacy_queue_state.dart';
import 'package:mocktail/mocktail.dart';

class MockListPharmacyQueue extends Mock
    implements ListAdminPharmacyQueueUseCase {}

AdminPharmacyQueueItem item(int index) => AdminPharmacyQueueItem(
  requestId: '00000000-0000-4000-8000-${index.toString().padLeft(12, '0')}',
  applicantRelation: 'manager',
  applicantIdType: 'national_id',
  submittedAt: DateTime.utc(2026, 10, 16).add(Duration(minutes: index)),
  pharmacyName: 'Private pharmacy $index',
  claimedByMe: false,
  claimedByOther: false,
  duplicateClaimsCount: 0,
  licenseAlreadyVerified: false,
);

void main() {
  late MockListPharmacyQueue listQueue;

  setUp(() => listQueue = MockListPharmacyQueue());

  blocTest<AdminPharmacyQueueCubit, AdminPharmacyQueueState>(
    'paginates by the last submitted_at and request_id and de-duplicates',
    build: () {
      final first = List.generate(AdminPharmacyQueueCubit.pageSize, item);
      when(
        () => listQueue(limit: AdminPharmacyQueueCubit.pageSize),
      ).thenAnswer((_) async => ApiResult.success(first));
      when(
        () => listQueue(
          limit: AdminPharmacyQueueCubit.pageSize,
          afterSubmittedAt: first.last.submittedAt,
          afterId: first.last.requestId,
        ),
      ).thenAnswer((_) async => ApiResult.success([first.last, item(100)]));
      return AdminPharmacyQueueCubit(listQueue: listQueue);
    },
    act: (cubit) async {
      await cubit.load();
      await cubit.loadMore();
    },
    verify: (cubit) {
      expect(cubit.state.items.length, 21);
      expect(cubit.state.items.last.requestId, item(100).requestId);
    },
  );

  test('refresh replaces the page and loadIfNeeded loads only once', () async {
    when(
      () => listQueue(limit: AdminPharmacyQueueCubit.pageSize),
    ).thenAnswer((_) async => ApiResult.success([item(1)]));
    final cubit = AdminPharmacyQueueCubit(listQueue: listQueue);
    addTearDown(cubit.close);

    await cubit.loadIfNeeded();
    await cubit.loadIfNeeded();
    verify(() => listQueue(limit: AdminPharmacyQueueCubit.pageSize)).called(1);

    when(
      () => listQueue(limit: AdminPharmacyQueueCubit.pageSize),
    ).thenAnswer((_) async => ApiResult.success([item(2)]));
    await cubit.refresh();
    expect(cubit.state.items.single.requestId, item(2).requestId);
  });

  test('a second loadMore during an in-flight request is ignored', () async {
    final first = List.generate(AdminPharmacyQueueCubit.pageSize, item);
    final pending = Completer<ApiResult<List<AdminPharmacyQueueItem>>>();
    when(
      () => listQueue(limit: AdminPharmacyQueueCubit.pageSize),
    ).thenAnswer((_) async => ApiResult.success(first));
    when(
      () => listQueue(
        limit: AdminPharmacyQueueCubit.pageSize,
        afterSubmittedAt: first.last.submittedAt,
        afterId: first.last.requestId,
      ),
    ).thenAnswer((_) => pending.future);
    final cubit = AdminPharmacyQueueCubit(listQueue: listQueue);
    addTearDown(cubit.close);
    await cubit.load();

    final firstCall = cubit.loadMore();
    final secondCall = cubit.loadMore();
    pending.complete(const ApiResult.success([]));
    await Future.wait([firstCall, secondCall]);

    verify(
      () => listQueue(
        limit: AdminPharmacyQueueCubit.pageSize,
        afterSubmittedAt: first.last.submittedAt,
        afterId: first.last.requestId,
      ),
    ).called(1);
  });
}
