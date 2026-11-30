import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/l10n/generated/app_localizations.dart';
import 'package:medarkan/features/applications/presentation/widgets/my_applications_urgent_section.dart';
import 'package:medarkan/features/urgent/domain/entities/urgent_entities.dart';
import 'package:medarkan/features/urgent/presentation/cubit/urgent_responses_cubit.dart';
import 'package:mocktail/mocktail.dart';

class _MockUrgentResponsesCubit extends MockCubit<UrgentResponsesState>
    implements UrgentResponsesCubit {}

void main() {
  late _MockUrgentResponsesCubit cubit;

  final testResponse = UrgentMyResponse(
    id: 'res-1',
    requestId: 'req-1',
    pharmacyName: 'Al-Amal Pharmacy',
    area: 'Nasr City',
    startsAt: DateTime.utc(2026, 11, 10, 14),
    status: 'chosen',
    etaMinutes: 30,
    feePiasters: 150000,
    createdAtRaw: '2026-11-10T12:00:00Z',
  );

  setUp(() {
    cubit = _MockUrgentResponsesCubit();
    when(() => cubit.load()).thenAnswer((_) async {});
  });

  Widget buildWidget() {
    return MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: SingleChildScrollView(
          child: MyApplicationsUrgentSection(cubit: cubit),
        ),
      ),
    );
  }

  testWidgets('displays empty state with browse action when no responses', (
    tester,
  ) async {
    when(() => cubit.state).thenReturn(const UrgentResponsesState());

    await tester.pumpWidget(buildWidget());
    await tester.pump();

    expect(find.text('My Urgent Responses'), findsOneWidget);
    expect(find.text('Browse urgent requests'), findsOneWidget);
  });

  testWidgets('displays response card when user has urgent responses', (
    tester,
  ) async {
    when(
      () => cubit.state,
    ).thenReturn(UrgentResponsesState(items: [testResponse]));

    await tester.pumpWidget(buildWidget());
    await tester.pump();

    expect(find.text('My Urgent Responses'), findsOneWidget);
    expect(find.text('Al-Amal Pharmacy'), findsOneWidget);
    expect(find.text('See all'), findsOneWidget);
  });
}

