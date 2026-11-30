import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/location/egypt_admin_location.dart';
import 'package:medarkan/core/location/egypt_location_matcher.dart';

void main() {
  const areas = [
    EgyptArea(code: 'dokki', nameAr: 'الدقي', nameEn: 'Dokki'),
    EgyptArea(code: 'haram', nameAr: 'الهرم', nameEn: 'Haram'),
  ];
  const centers = [
    EgyptCenter(
      code: 'giza',
      governorateId: 2,
      nameAr: 'الجيزة',
      nameEn: 'Giza',
      areas: areas,
    ),
  ];

  test('prefers the structured pharmacy center code', () {
    expect(
      EgyptLocationMatcher.center(centers, 'giza', 'عنوان غير منظم')?.code,
      'giza',
    );
  });

  test('infers Arabic center and area names from a legacy address', () {
    final center = EgyptLocationMatcher.center(
      centers,
      null,
      'شارع التحرير، الجيزة',
    );
    final area = EgyptLocationMatcher.area(
      center?.areas ?? const [],
      null,
      'شارع التحرير، الدقي',
    );

    expect(center?.code, 'giza');
    expect(area?.code, 'dokki');
  });

  test('does not guess when a legacy address has no known name', () {
    expect(
      EgyptLocationMatcher.center(centers, null, 'شارع التحرير')?.code,
      isNull,
    );
  });
}
