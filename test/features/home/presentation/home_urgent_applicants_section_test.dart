import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/di/injection_container.dart';
import 'package:medarkan/core/l10n/generated/app_localizations.dart';
import 'package:medarkan/features/home/presentation/widgets/home_urgent_applicants_section.dart';
import 'package:medarkan/features/urgent/domain/entities/urgent_entities.dart';
import 'package:medarkan/features/urgent/presentation/cubit/urgent_owner_cubit.dart';
import 'package:mocktail/mocktail.dart';

class _MockUrgentOwnerCubit extends MockCubit<UrgentOwnerState>
    implements UrgentOwnerCubit {}

void main() {
  testWidgets('shows three urgent requests before Show more', (tester) async {
    final cubit = _MockUrgentOwnerCubit();
    when(() => cubit.state).thenReturn(
      UrgentOwnerState(
        status: UrgentOwnerStatus.ready,
        requests: List.generate(
          4,
          (index) => UrgentRequest(
            id: 'request-$index',
            pharmacyName: 'Pharmacy $index',
            area: 'Cairo',
            startsAt: DateTime(2026, 12, 15),
            durationHours: 8,
            feePiasters: 50000,
            status: 'live',
            paymentStatus: 'paid',
            createdAtRaw: '2026-12-15T00:00:00Z',
          ),
        ),
      ),
    );
    when(() => cubit.load()).thenAnswer((_) async {});
    sl.registerFactory<UrgentOwnerCubit>(() => cubit);
    addTearDown(() async {
      await sl.unregister<UrgentOwnerCubit>();
    });

    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: HomeUrgentApplicantsSection()),
      ),
    );

    expect(find.text('Applicants for urgent requests'), findsOneWidget);
    expect(find.text('Pharmacy 0'), findsOneWidget);
    expect(find.text('Pharmacy 2'), findsOneWidget);
    expect(find.text('Pharmacy 3'), findsNothing);
    await tester.tap(find.text('Show more'));
    await tester.pump();
    expect(find.text('Pharmacy 3'), findsOneWidget);
    verify(() => cubit.load()).called(1);
  });
}
