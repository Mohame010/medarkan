import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/router/app_routes.dart';
import 'package:medarkan/core/widgets/screen_wrapper.dart';
import 'package:medarkan/features/legal_consultations/domain/repositories/legal_owner_repository.dart';

class LegalDirectoryConsultantScreen extends StatelessWidget {
  const LegalDirectoryConsultantScreen({required this.consultantId, super.key});
  final String consultantId;
  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: context.read<LegalOwnerRepository>().consultant(consultantId),
    builder: (context, snapshot) {
      if (!snapshot.hasData)
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      final result = snapshot.data!;
      if (result.isFailure)
        return Scaffold(
          body: Center(
            child: Text(
              result.failureOrNull?.code ?? context.l10n.unexpectedError,
            ),
          ),
        );
      final c = result.dataOrNull!;
      return ScreenWrapper(
        appBar: AppBar(title: Text(c.fullName)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(c.bio),
            Text(
              '${c.years} ${context.l10n.legalOwnerYears} · ${c.ratingAvg.toStringAsFixed(1)} ★',
            ),
            Text('${c.ratePiasters ~/ 100} EGP/hour'),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => context.push(
                '${AppRoutes.legalOwnerCreate}?consultantId=${Uri.encodeComponent(c.id)}',
              ),
              child: Text(context.l10n.legalOwnerSendInquiry),
            ),
          ],
        ),
      );
    },
  );
}
