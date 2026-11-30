import 'dart:typed_data';

import 'package:medarkan/features/legal_consultations/domain/entities/legal_consultant_entities.dart';

/// Ephemeral case data. Never persisted, logged, routed, or placed in Cubit state.
class LegalConsultationMemoryHolder {
  final Map<String, String> _descriptions = {};
  final Map<int, Uint8List> _attachments = {};
  LegalMatch? _match;
  ConsultantOwnProfile? _profile;

  String? description(String requestId) => _descriptions[requestId];
  LegalMatch? get match => _match;
  ConsultantOwnProfile? get profile => _profile;
  Uint8List? attachment(int page) => _attachments[page];
  Iterable<int> get attachmentPages => _attachments.keys;

  void putDescription(String requestId, String? value) {
    if (value != null) _descriptions[requestId] = value;
  }

  void putMatch(LegalMatch value) => _match = value;
  void putProfile(ConsultantOwnProfile value) => _profile = value;
  void putAttachment(int page, Uint8List bytes) =>
      _attachments[page] = Uint8List.fromList(bytes);

  void clearAttachments() {
    for (final bytes in _attachments.values) {
      bytes.fillRange(0, bytes.length, 0);
    }
    _attachments.clear();
  }

  void clear() {
    clearAttachments();
    _descriptions.clear();
    _match = null;
    _profile = null;
  }
}
