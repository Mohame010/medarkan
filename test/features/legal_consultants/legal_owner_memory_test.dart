import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/features/legal_consultations/presentation/utils/legal_owner_memory_holder.dart';

void main() {
  test('owner attachment bytes are copied and cleared on route exit', () {
    final holder = LegalOwnerMemoryHolder();
    final source = Uint8List.fromList([1, 2, 3]);
    holder.putPage(1, source);
    source[0] = 9;
    final retained = holder.page(1)!;
    expect(retained, [1, 2, 3]);
    holder.clear();
    expect(retained, [0, 0, 0]);
    expect(holder.pages, isEmpty);
  });
}
