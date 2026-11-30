import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/features/notifications/domain/entities/notification_entities.dart';
import 'package:medarkan/features/notifications/domain/usecases/notification_inbox_use_case.dart';
import 'package:medarkan/features/notifications/presentation/cubit/notification_inbox_cubit.dart';
import 'package:medarkan/features/notifications/presentation/cubit/notification_inbox_state.dart';
import 'package:mocktail/mocktail.dart';

class _MockInbox extends Mock implements NotificationInboxUseCase {}

void main() {
  late _MockInbox inbox;

  setUpAll(() {
    registerFallbackValue(
      const NotificationCursor(createdAtRaw: _createdAt, id: _firstId),
    );
  });

  setUp(() => inbox = _MockInbox());

  test('loads first page and preserves the raw cursor for load more', () async {
    const cursor = NotificationCursor(createdAtRaw: _createdAt, id: _firstId);
    when(() => inbox.list()).thenAnswer(
      (_) async => ApiResult.success(
        NotificationPage(items: [_first], nextCursor: cursor),
      ),
    );
    when(() => inbox.list(after: cursor)).thenAnswer(
      (_) async => ApiResult.success(
        NotificationPage(items: [_first, _second], nextCursor: null),
      ),
    );
    final cubit = NotificationInboxCubit(inbox: inbox);

    await cubit.load();
    await cubit.loadMore();

    expect(cubit.state.items, [_first, _second]);
    verify(() => inbox.list(after: cursor)).called(1);
    await cubit.close();
  });

  test('guards concurrent load more calls', () async {
    const cursor = NotificationCursor(createdAtRaw: _createdAt, id: _firstId);
    when(() => inbox.list()).thenAnswer(
      (_) async => ApiResult.success(
        NotificationPage(items: [_first], nextCursor: cursor),
      ),
    );
    when(() => inbox.list(after: cursor)).thenAnswer((_) async {
      await Future<void>.delayed(const Duration(milliseconds: 10));
      return ApiResult.success(
        NotificationPage(items: [_second], nextCursor: null),
      );
    });
    final cubit = NotificationInboxCubit(inbox: inbox);
    await cubit.load();

    await Future.wait([cubit.loadMore(), cubit.loadMore()]);

    verify(() => inbox.list(after: cursor)).called(1);
    await cubit.close();
  });

  test('marks one and all notifications read', () async {
    when(() => inbox.list()).thenAnswer(
      (_) async => ApiResult.success(
        NotificationPage(items: [_first, _second], nextCursor: null),
      ),
    );
    when(
      () => inbox.markRead(_firstId),
    ).thenAnswer((_) async => const ApiResult.success(null));
    when(
      () => inbox.markAllRead(),
    ).thenAnswer((_) async => const ApiResult.success(2));
    final cubit = NotificationInboxCubit(inbox: inbox);
    await cubit.load();

    await cubit.markRead(_firstId);
    expect(cubit.state.items.first.isRead, isTrue);
    await cubit.markAllRead();
    expect(cubit.state.items.every((item) => item.isRead), isTrue);
    await cubit.close();
  });

  test('exposes offline failure and refresh can recover', () async {
    var calls = 0;
    when(() => inbox.list()).thenAnswer((_) async {
      calls++;
      if (calls == 1) {
        return const ApiResult.failure(NetworkFailure(code: 'offline'));
      }
      return ApiResult.success(
        NotificationPage(items: [_first], nextCursor: null),
      );
    });
    final cubit = NotificationInboxCubit(inbox: inbox);

    await cubit.load();
    expect(cubit.state.failureCode, 'offline');
    expect(cubit.state.status, NotificationInboxStatus.error);

    await cubit.refresh();
    expect(cubit.state.status, NotificationInboxStatus.loaded);
    expect(cubit.state.items, [_first]);
    expect(cubit.state.failureCode, isNull);
    await cubit.close();
  });
}

const _createdAt = '2026-10-22T10:20:30.123456+00:00';
const _firstId = '00000000-0000-4000-8000-000000000001';
final _first = AppNotification(
  id: _firstId,
  eventType: NotificationEventTypes.newApplication,
  entityId: '00000000-0000-4000-8000-000000000002',
  data: {'job_id': '00000000-0000-4000-8000-000000000003'},
  createdAtRaw: _createdAt,
  createdAt: DateTime.utc(2026, 10, 22),
);
final _second = AppNotification(
  id: '00000000-0000-4000-8000-000000000004',
  eventType: NotificationEventTypes.applicationStatusChanged,
  entityId: '00000000-0000-4000-8000-000000000005',
  data: {'job_id': '00000000-0000-4000-8000-000000000003', 'status': 'hired'},
  createdAtRaw: '2026-10-21T10:20:30.123456+00:00',
  createdAt: DateTime.utc(2026, 10, 21),
);
