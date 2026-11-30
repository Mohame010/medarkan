import 'dart:typed_data';
import 'package:medarkan/features/legal_consultations/domain/entities/legal_owner_entities.dart';

class LegalOwnerMemoryHolder {
  final Map<int, Uint8List> _pages = {};
  LegalOwnerRequest? _request;
  String? _draftId;
  String? _batchId;
  LegalDirectoryConsultant? _consultant;
  Iterable<int> get pages => _pages.keys;
  Uint8List? page(int number) => _pages[number];
  LegalOwnerRequest? get request => _request;
  String? get draftId => _draftId;
  String? get batchId => _batchId;
  LegalDirectoryConsultant? get consultant => _consultant;
  void putPage(int page, Uint8List bytes) =>
      _pages[page] = Uint8List.fromList(bytes);
  void removePage(int page) {
    final value = _pages.remove(page);
    value?.fillRange(0, value.length, 0);
  }

  void putRequest(LegalOwnerRequest request) => _request = request;
  void putDraft(String id, String batch) {
    _draftId = id;
    _batchId = batch;
  }

  void putConsultant(LegalDirectoryConsultant value) => _consultant = value;
  void clear() {
    for (final value in _pages.values) {
      value.fillRange(0, value.length, 0);
    }
    _pages.clear();
    _request = null;
    _draftId = null;
    _batchId = null;
    _consultant = null;
  }
}
