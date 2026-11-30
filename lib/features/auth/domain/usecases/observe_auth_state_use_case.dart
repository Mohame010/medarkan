import 'package:medarkan/features/auth/domain/entities/auth_user.dart';
import 'package:medarkan/features/auth/domain/repositories/auth_repository.dart';

class ObserveAuthStateUseCase {
  const ObserveAuthStateUseCase(this._repository);

  final AuthRepository _repository;

  Stream<AuthUser?> call() {
    return _repository.observeAuthState();
  }

  AuthUser? get currentUser => _repository.currentUser;
}
