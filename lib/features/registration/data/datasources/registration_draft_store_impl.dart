import 'package:medarkan/features/registration/domain/entities/registration_draft.dart';
import 'package:medarkan/features/registration/domain/stores/registration_draft_store.dart';

class RegistrationDraftStoreImpl implements RegistrationDraftStore {
  RegistrationDraft? _draft;

  @override
  RegistrationDraft? get draft => _draft;

  @override
  bool get hasDraft => _draft != null;

  @override
  void save(RegistrationDraft draft) {
    _draft = draft;
  }

  @override
  void clear() {
    _draft = null;
  }
}
