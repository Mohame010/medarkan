import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/auth/domain/repositories/auth_repository.dart';
import 'package:medarkan/features/notifications/domain/usecases/notification_token_use_case.dart';

class SignOutUseCase {
  const SignOutUseCase({
    required AuthRepository repository,
    required NotificationTokenUseCase notificationToken,
  }) : _repository = repository,
       _notificationToken = notificationToken;

  final AuthRepository _repository;
  final NotificationTokenUseCase _notificationToken;

  Future<ApiResult<void>> call() async {
    await _notificationToken.unregisterBeforeSignOut();
    return _repository.signOut();
  }
}
