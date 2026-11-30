import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/l10n/generated/app_localizations.dart';
import 'package:medarkan/core/widgets/app_loading_skeleton.dart';
import 'package:medarkan/core/widgets/app_state_view.dart';
import 'package:medarkan/features/urgent/domain/entities/urgent_entities.dart';
import 'package:medarkan/features/urgent/presentation/cubit/urgent_responses_cubit.dart';
import 'package:medarkan/features/urgent/presentation/screens/urgent_responses_screen.dart';
import 'package:medarkan/features/urgent/presentation/widgets/urgent_response_card.dart';
import 'package:medarkan/features/urgent/presentation/widgets/urgent_responses_filter_bar.dart';
import 'package:mocktail/mocktail.dart';

class _MockUrgentResponsesCubit extends MockCubit<UrgentResponsesState>
    implements UrgentResponsesCubit {}

void main() {
  late _MockUrgentResponsesCubit cubit;

  final testResponse1 = UrgentMyResponse(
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

  final testResponse2 = UrgentMyResponse(
    id: 'res-2',
    requestId: 'req-2',
    pharmacyName: 'Al-Shifa Pharmacy',
    area: 'Maadi',
    startsAt: DateTime.utc(2026, 11, 11, 10),
    status: 'submitted',
    etaMinutes: 45,
    feePiasters: 120000,
    createdAtRaw: '2026-11-10T13:00:00Z',
  );

  setUp(() {
    cubit = _MockUrgentResponsesCubit();
    when(() => cubit.load()).thenAnswer((_) async {});
  });

  Widget buildScreen() {
    return MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: BlocProvider<UrgentResponsesCubit>.value(
        value: cubit,
        child: const UrgentResponsesScreen(),
      ),
    );
  }

  testWidgets('shows loading skeleton when initial loading is true', (
    tester,
  ) async {
    when(() => cubit.state).thenReturn(
      const UrgentResponsesState(loading: true, items: []),
    );

    await tester.pumpWidget(buildScreen());

    expect(find.byType(AppLoadingSkeleton), findsOneWidget);
  });

  testWidgets('shows error state with retry when loading fails with empty items',
      (tester) async {
    when(() => cubit.state).thenReturn(
      const UrgentResponsesState(loading: false, items: [], errorCode: 'network'),
    );

    await tester.pumpWidget(buildScreen());

    expect(find.byType(AppStateView), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    verify(() => cubit.load()).called(2); // initState + tap
  });

  testWidgets('shows empty state when responses list is empty', (tester) async {
    when(() => cubit.state).thenReturn(
      const UrgentResponsesState(loading: false, items: []),
    );

    await tester.pumpWidget(buildScreen());

    expect(find.byType(AppStateView), findsOneWidget);
    expect(find.text('No responses yet'), findsOneWidget);
  });

  testWidgets('renders filter chips and items correctly', (tester) async {
    when(() => cubit.state).thenReturn(
      UrgentResponsesState(
        loading: false,
        items: [testResponse1, testResponse2],
      ),
    );

    await tester.pumpWidget(buildScreen());

    expect(find.byType(UrgentResponsesFilterBar), findsOneWidget);
    expect(find.byType(UrgentResponseCard), findsNWidgets(2));
    expect(find.text('Al-Amal Pharmacy'), findsOneWidget);
    expect(find.text('Al-Shifa Pharmacy'), findsOneWidget);
  });

  testWidgets('filters items when tapping filter chips', (tester) async {
    when(() => cubit.state).thenReturn(
      UrgentResponsesState(
        loading: false,
        items: [testResponse1, testResponse2],
      ),
    );

    await tester.pumpWidget(buildScreen());

    // Switch to "Selected" filter
    await tester.tap(find.text('Selected'));
    await tester.pumpAndSettle();

    expect(find.byType(UrgentResponseCard), findsOneWidget);
    expect(find.text('Al-Amal Pharmacy'), findsOneWidget);
    expect(find.text('Al-Shifa Pharmacy'), findsNothing);

    // Switch to "Pending" filter
    await tester.tap(find.text('Pending'));
    await tester.pumpAndSettle();

    expect(find.byType(UrgentResponseCard), findsOneWidget);
    expect(find.text('Al-Shifa Pharmacy'), findsOneWidget);
    expect(find.text('Al-Amal Pharmacy'), findsNothing);
  });

  testWidgets('withdraw button opens confirmation dialog before proceeding', (
    tester,
  ) async {
    when(() => cubit.state).thenReturn(
      UrgentResponsesState(
        loading: false,
        items: [testResponse2],
      ),
    );
    when(() => cubit.withdraw(any())).thenAnswer((_) async {});

    await tester.pumpWidget(buildScreen());

    // Tap Withdraw on the pending card
    await tester.tap(find.text('Withdraw response'));
    await tester.pumpAndSettle();

    // Dialog should be visible
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('Withdraw response?'), findsOneWidget);

    // Cancel first
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    verifyNever(() => cubit.withdraw(any()));

    // Tap Withdraw again and confirm
    await tester.tap(find.text('Withdraw response'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Withdraw response'));
    await tester.pumpAndSettle();

    verify(() => cubit.withdraw('res-2')).called(1);
  });
}
