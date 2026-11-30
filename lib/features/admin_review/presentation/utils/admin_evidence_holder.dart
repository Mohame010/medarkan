import 'dart:typed_data';

import 'package:flutter/painting.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_evidence_slot.dart';

class AdminEvidenceHolder {
  final Map<AdminEvidenceSlot, Uint8List> _bytes = {};

  Uint8List? bytesFor(AdminEvidenceSlot slot) => _bytes[slot];

  void put(AdminEvidenceSlot slot, Uint8List bytes) => _bytes[slot] = bytes;

  bool get isEmpty => _bytes.isEmpty;

  Future<void> clear() async {
    final images = _bytes.values.map(MemoryImage.new).toList(growable: false);
    _bytes.clear();
    for (final image in images) {
      await image.evict();
    }
    PaintingBinding.instance.imageCache
      ..clear()
      ..clearLiveImages();
  }
}
