import 'package:medarkan/features/registration/domain/stores/registration_draft_store.dart';

class ClearRegistrationDraftUseCase {
  const ClearRegistrationDraftUseCase({
    required RegistrationDraftStore draftStore,
  }) : _draftStore = draftStore;

  final RegistrationDraftStore _draftStore;

  void call() {
    _draftStore.clear();
  }
}
