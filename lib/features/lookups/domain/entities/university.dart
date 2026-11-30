import 'package:equatable/equatable.dart';

class University extends Equatable {
  const University({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.governorateId,
  });

  final int id;
  final String nameAr;
  final String nameEn;
  final int governorateId;

  String localizedName(String languageCode) =>
      languageCode == 'ar' ? nameAr : nameEn;

  @override
  List<Object?> get props => [id, nameAr, nameEn, governorateId];
}
