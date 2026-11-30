import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/di/injection_container.dart';
import 'package:medarkan/features/legal_consultations/presentation/cubit/legal_consultant_cubits.dart';
import 'package:medarkan/features/legal_consultations/presentation/screens/legal_proposals_screen.dart';
import 'package:medarkan/features/applications/presentation/screens/my_applications_screen.dart';
import 'package:medarkan/features/legal_consultations/presentation/screens/legal_owner_requests_screen.dart';

class HomeApplicationsTabView extends StatelessWidget {
  const HomeApplicationsTabView({
    required this.isPharmacyOwner,
    required this.isLegalConsultant,
    super.key,
  });

  final bool isPharmacyOwner;
  final bool isLegalConsultant;

  @override
  Widget build(BuildContext context) {
    if (isLegalConsultant) {
      return BlocProvider(
        create: (_) => sl<LegalProposalListCubit>()..load(),
        child: const LegalProposalsContent(),
      );
    }
    return isPharmacyOwner
        ? const LegalOwnerRequestsView()
        : const MyApplicationsView();
  }
}
