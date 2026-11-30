import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/di/injection_container.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_loading_skeleton.dart';
import 'package:medarkan/core/widgets/app_state_view.dart';
import 'package:medarkan/features/legal_consultations/presentation/cubit/legal_consultant_cubits.dart';
import 'package:medarkan/features/legal_consultations/presentation/screens/legal_requests_screen.dart';
import 'package:medarkan/features/legal_consultations/presentation/utils/legal_consultation_memory_holder.dart';
import 'package:medarkan/features/lookups/domain/usecases/get_governorates_use_case.dart';
import 'package:medarkan/features/lookups/domain/usecases/get_legal_specialties_use_case.dart';

class ConsultantRequestsTab extends StatefulWidget {
  const ConsultantRequestsTab({super.key});

  @override
  State<ConsultantRequestsTab> createState() => _ConsultantRequestsTabState();
}

class _ConsultantRequestsTabState extends State<ConsultantRequestsTab> {
  late final LegalConsultationMemoryHolder _holder =
      sl<LegalConsultationMemoryHolder>();
  late Future<LegalRequestLookups> _lookups = _loadLookups();

  Future<LegalRequestLookups> _loadLookups() async {
    final specialties = await sl<GetLegalSpecialtiesUseCase>()();
    final governorates = await sl<GetGovernoratesUseCase>()();
    if (specialties.isFailure || governorates.isFailure) {
      throw StateError(
        specialties.failureOrNull?.code ??
            governorates.failureOrNull?.code ??
            'lookup_load_failed',
      );
    }
    return LegalRequestLookups(
      specialties: specialties.dataOrNull ?? const [],
      governorates: governorates.dataOrNull ?? const [],
    );
  }

  @override
  void dispose() {
    _holder.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<LegalRequestLookups>(
    future: _lookups,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return AppStateView(
          icon: Icons.error_outline,
          title: context.l10n.notificationsErrorTitle,
          body: context.l10n.unexpectedError,
          actionLabel: context.l10n.retryButton,
          onAction: () => setState(() => _lookups = _loadLookups()),
        );
      }
      if (!snapshot.hasData) {
        return const Padding(
          padding: EdgeInsets.all(AppSpacing.xl),
          child: AppLoadingSkeleton(rows: 5),
        );
      }
      return RepositoryProvider.value(
        value: snapshot.data!,
        child: BlocProvider(
          create: (_) =>
              sl<LegalRequestListCubit>(param1: false, param2: _holder)..load(),
          child: LegalRequestsContent(holder: _holder),
        ),
      );
    },
  );
}
