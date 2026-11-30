import 'package:medarkan/features/registration/domain/entities/registration_draft.dart';

abstract interface class RegistrationDraftStore {
  RegistrationDraft? get draft;
  bool get hasDraft;
  void save(RegistrationDraft draft);
  void clear();
}
