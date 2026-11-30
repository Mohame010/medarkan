import 'package:equatable/equatable.dart';

class EgyptArea extends Equatable {
  const EgyptArea({
    required this.code,
    required this.nameAr,
    required this.nameEn,
  });

  final String code;
  final String nameAr;
  final String nameEn;

  String localizedName(String languageCode) =>
      languageCode == 'ar' ? nameAr : nameEn;

  @override
  List<Object?> get props => [code, nameAr, nameEn];
}

class EgyptCenter extends Equatable {
  const EgyptCenter({
    required this.code,
    required this.governorateId,
    required this.nameAr,
    required this.nameEn,
    this.areas = const [],
  });

  final String code;
  final int governorateId;
  final String nameAr;
  final String nameEn;
  final List<EgyptArea> areas;

  String localizedName(String languageCode) =>
      languageCode == 'ar' ? nameAr : nameEn;

  @override
  List<Object?> get props => [code, governorateId, nameAr, nameEn, areas];
}
