import 'dart:isolate';
import 'dart:typed_data';

import 'package:image/image.dart' as image_lib;

const int legalAttachmentMaxBytes = 300 * 1024;

Future<Uint8List?> compressToJpegUnder300Kb(Uint8List source) =>
    Isolate.run(() => _compressJpeg(source, legalAttachmentMaxBytes));

Uint8List? _compressJpeg(Uint8List source, int maxBytes) {
  final sourceImage = image_lib.decodeImage(source);
  if (sourceImage == null) return null;
  var decoded = image_lib.bakeOrientation(sourceImage);

  const maxDimension = 1600;
  if (decoded.width > maxDimension || decoded.height > maxDimension) {
    decoded = decoded.width >= decoded.height
        ? image_lib.copyResize(decoded, width: maxDimension)
        : image_lib.copyResize(decoded, height: maxDimension);
  }

  var quality = 85;
  var encoded = Uint8List.fromList(
    image_lib.encodeJpg(decoded, quality: quality),
  );
  while (encoded.lengthInBytes > maxBytes) {
    if (quality > 45) {
      quality -= 10;
    } else {
      if (decoded.width > 320 || decoded.height > 320) {
        decoded = decoded.width >= decoded.height
            ? image_lib.copyResize(
                decoded,
                width: (decoded.width * .82).round().clamp(320, decoded.width),
              )
            : image_lib.copyResize(
                decoded,
                height: (decoded.height * .82).round().clamp(
                  320,
                  decoded.height,
                ),
              );
      } else {
        quality = (quality - 5).clamp(15, 100);
      }
    }
    encoded = Uint8List.fromList(
      image_lib.encodeJpg(decoded, quality: quality),
    );
    if (decoded.width <= 320 && decoded.height <= 320 && quality <= 15) break;
  }
  return encoded.lengthInBytes <= maxBytes ? encoded : null;
}
