import 'package:medarkan/core/location/egypt_admin_location.dart';

abstract final class EgyptLocationMatcher {
  static EgyptCenter? center(
    List<EgyptCenter> options,
    String? preferredCode,
    String address,
  ) =>
      options.where((item) => item.code == preferredCode).firstOrNull ??
      _bestMatch<EgyptCenter>(
        options,
        address,
        (item) => [item.nameAr, item.nameEn],
      );

  static EgyptArea? area(
    List<EgyptArea> options,
    String? preferredCode,
    String address,
  ) =>
      options.where((item) => item.code == preferredCode).firstOrNull ??
      _bestMatch<EgyptArea>(
        options,
        address,
        (item) => [item.nameAr, item.nameEn],
      );

  static T? _bestMatch<T>(
    List<T> options,
    String address,
    List<String> Function(T item) names,
  ) {
    final normalizedAddress = normalize(address);
    final matches = options.where(
      (item) => names(
        item,
      ).any((name) => normalizedAddress.contains(normalize(name))),
    );
    return matches.isEmpty ? null : matches.first;
  }

  static String normalize(String value) => value
      .toLowerCase()
      .replaceAll(RegExp(r'[أإآ]'), 'ا')
      .replaceAll('ى', 'ي')
      .replaceAll('ة', 'ه')
      .replaceAll(RegExp(r'[^a-z0-9\u0600-\u06ff]+'), ' ')
      .trim();
}
