import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/location/egypt_location_catalog.dart';

void main() {
  test('catalog provides centers for every Egyptian governorate', () {
    for (var governorateId = 1; governorateId <= 27; governorateId++) {
      expect(
        EgyptLocationCatalog.centersFor(governorateId),
        isNotEmpty,
        reason: 'Missing centers for governorate $governorateId',
      );
    }
  });

  test('catalog preserves nested center areas', () {
    final cairo = EgyptLocationCatalog.center(1, 'cairo');
    expect(cairo, isNotNull);
    expect(cairo!.children.any((area) => area.code == 'nasr_city'), isTrue);
  });
}
