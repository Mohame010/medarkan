import 'package:equatable/equatable.dart';
import 'package:medarkan/features/lookups/domain/entities/governorate.dart';
import 'package:medarkan/features/pharmacies/domain/entities/pharmacy.dart';

enum PharmacyListStatus {
  initial,
  loading,
  loaded,
  refreshing,
  offline,
  failure,
}

class PharmacyListState extends Equatable {
  const PharmacyListState({
    this.status = PharmacyListStatus.initial,
    this.pharmacies = const [],
    this.governorates = const [],
    this.errorCode,
  });

  final PharmacyListStatus status;
  final List<Pharmacy> pharmacies;
  final List<Governorate> governorates;
  final String? errorCode;
  bool get limitReached => pharmacies.length >= 10;

  PharmacyListState copyWith({
    PharmacyListStatus? status,
    List<Pharmacy>? pharmacies,
    List<Governorate>? governorates,
    String? Function()? errorCode,
  }) => PharmacyListState(
    status: status ?? this.status,
    pharmacies: pharmacies ?? this.pharmacies,
    governorates: governorates ?? this.governorates,
    errorCode: errorCode == null ? this.errorCode : errorCode(),
  );

  @override
  List<Object?> get props => [status, pharmacies, governorates, errorCode];
}
