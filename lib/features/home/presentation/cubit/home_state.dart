import 'package:equatable/equatable.dart';
import 'package:medarkan/features/home/domain/entities/user_profile.dart';
import 'package:medarkan/features/pharmacies/domain/entities/pharmacy.dart';

enum HomeStatus { initial, loading, loaded, error }

class HomeState extends Equatable {
  const HomeState({
    this.status = HomeStatus.initial,
    this.profile,
    this.errorMessage,
    this.roles = const [],
    this.pharmacies = const [],
  });

  final HomeStatus status;
  final UserProfile? profile;
  final String? errorMessage;
  final List<String> roles;
  final List<Pharmacy> pharmacies;

  bool get isPharmacyOwner => roles.contains('pharmacy_owner');
  bool get isPractitioner =>
      roles.contains('pharmacist') || roles.contains('intern');
  bool get isPharmacist => roles.contains('pharmacist');
  bool get isIntern => roles.contains('intern');
  bool get isLegalConsultant => roles.contains('legal_consultant');

  bool get isLoading => status == HomeStatus.loading;

  HomeState copyWith({
    HomeStatus? status,
    UserProfile? Function()? profile,
    String? Function()? errorMessage,
    List<String>? roles,
    List<Pharmacy>? pharmacies,
  }) {
    return HomeState(
      status: status ?? this.status,
      profile: profile != null ? profile() : this.profile,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
      roles: roles ?? this.roles,
      pharmacies: pharmacies ?? this.pharmacies,
    );
  }

  @override
  List<Object?> get props => [status, profile, errorMessage, roles, pharmacies];
}
