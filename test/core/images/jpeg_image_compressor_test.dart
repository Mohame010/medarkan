import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as image_lib;
import 'package:medarkan/core/images/jpeg_image_compressor.dart';

void main() {
  test('compresses an image to a valid JPEG below 300 KB', () async {
    final image = image_lib.Image(width: 2400, height: 1800);
    for (var y = 0; y < image.height; y++) {
      for (var x = 0; x < image.width; x++) {
        image.setPixelRgba(
          x,
          y,
          (x * 17 + y * 3) % 256,
          (x * 5 + y * 19) % 256,
          (x * 13 + y * 11) % 256,
          255,
        );
      }
    }

    final source = Uint8List.fromList(image_lib.encodePng(image));
    final result = await compressToJpegUnder300Kb(source);

    expect(result, isNotNull);
    expect(result!.lengthInBytes, lessThanOrEqualTo(legalAttachmentMaxBytes));
    expect(image_lib.decodeJpg(result), isNotNull);
  });
}
