import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/l10n/generated/app_localizations.dart';
import 'package:medarkan/features/urgent/domain/entities/urgent_entities.dart';
import 'package:medarkan/features/urgent/presentation/cubit/urgent_list_cubit.dart';
import 'package:medarkan/features/urgent/presentation/screens/urgent_requests_screen.dart';
import 'package:mocktail/mocktail.dart';

class _MockUrgentListCubit extends MockCubit<UrgentListState>
    implements UrgentListCubit {}

void main() {
  testWidgets('submits an urgent response after the bottom sheet closes', (
    tester,
  ) async {
    final cubit = _MockUrgentListCubit();
    final request = UrgentRequest(
      id: '10000000-0000-4000-8000-000000000001',
      pharmacyName: 'Test Pharmacy',
      area: 'Dokki',
      startsAt: DateTime.utc(2026, 10, 27, 12),
      durationHours: 8,
      feePiasters: 150000,
      status: 'live',
      paymentStatus: 'paid',
      createdAtRaw: '2026-10-27T09:00:00Z',
    );
    when(() => cubit.state).thenReturn(
      UrgentListState(status: UrgentLoadStatus.loaded, items: [request]),
    );
    when(() => cubit.load()).thenAnswer((_) async {});
    when(
      () => cubit.respond(
        request.id,
        any(),
        any(),
        contactPhone: any(named: 'contactPhone'),
      ),
    ).thenAnswer((_) async {});
    addTearDown(cubit.close);

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider<UrgentListCubit>.value(
          value: cubit,
          child: const UrgentRequestsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('I am available'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(CheckboxListTile));
    await tester.enterText(find.byType(TextField), '01012345678');
    await tester.tap(find.text('I am available').last);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    verify(
      () => cubit.respond(
        request.id,
        30,
        true,
        contactPhone: '01012345678',
      ),
    ).called(1);
  });
}
