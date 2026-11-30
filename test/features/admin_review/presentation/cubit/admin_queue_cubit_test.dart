import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_queue_item.dart';
import 'package:medarkan/features/admin_review/domain/usecases/list_admin_queue_use_case.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_queue_cubit.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_queue_state.dart';
import 'package:mocktail/mocktail.dart';

class MockListAdminQueue extends Mock implements ListAdminQueueUseCase {}

AdminQueueItem queueItem(int index) => AdminQueueItem(
  requestId: '00000000-0000-4000-8000-${index.toString().padLeft(12, '0')}',
  kind: 'pharmacist',
  documentType: 'syndicate_card',
  submittedAt: DateTime.utc(2026, 10, 16).subtract(Duration(minutes: index)),
  submittedFullName: 'Applicant $index',
  registrationNumber: '$index',
  branchNameAr: 'القاهرة',
  branchNameEn: 'Cairo',
  claimedExpiryDate: DateTime.utc(2027),
  claimedByMe: false,
  claimedByOther: false,
  duplicateClaimsCount: 0,
  numberAlreadyVerified: false,
);

void main() {
  test(
    'loads the next page using the last row cursor and de-duplicates',
    () async {
      final listQueue = MockListAdminQueue();
      final firstPage = List.generate(AdminQueueCubit.pageSize, queueItem);
      final duplicate = firstPage.last;
      final newItem = queueItem(100);
      when(
        () => listQueue(limit: AdminQueueCubit.pageSize),
      ).thenAnswer((_) async => ApiResult.success(firstPage));
      when(
        () => listQueue(
          limit: AdminQueueCubit.pageSize,
          afterSubmittedAt: duplicate.submittedAt,
          afterId: duplicate.requestId,
        ),
      ).thenAnswer((_) async => ApiResult.success([duplicate, newItem]));

      final cubit = AdminQueueCubit(listQueue: listQueue);
      addTearDown(cubit.close);
      await cubit.load();
      await cubit.loadMore();

      expect(cubit.state.phase, AdminQueuePhase.loaded);
      expect(cubit.state.items, [...firstPage, newItem]);
      expect(cubit.state.hasMore, isFalse);
      verify(
        () => listQueue(
          limit: AdminQueueCubit.pageSize,
          afterSubmittedAt: duplicate.submittedAt,
          afterId: duplicate.requestId,
        ),
      ).called(1);
    },
  );
}
