import 'package:equatable/equatable.dart';

class LegalSpecialty extends Equatable {
  const LegalSpecialty({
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
