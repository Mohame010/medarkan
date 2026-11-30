import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/auth/domain/repositories/auth_repository.dart';
import 'package:medarkan/features/auth/domain/usecases/sign_out_use_case.dart';
import 'package:medarkan/features/notifications/domain/usecases/notification_token_use_case.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockNotificationTokenUseCase extends Mock
    implements NotificationTokenUseCase {}

void main() {
  test('unregisters the notification token before Supabase sign-out', () async {
    final calls = <String>[];
    final auth = _MockAuthRepository();
    final token = _MockNotificationTokenUseCase();
    when(() => token.unregisterBeforeSignOut()).thenAnswer((_) async {
      calls.add('unregister');
    });
    when(() => auth.signOut()).thenAnswer((_) async {
      calls.add('signOut');
      return const ApiResult.success(null);
    });

    final result = await SignOutUseCase(
      repository: auth,
      notificationToken: token,
    )();

    expect(result.isSuccess, isTrue);
    expect(calls, ['unregister', 'signOut']);
  });
}
