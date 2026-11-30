import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/l10n/generated/app_localizations.dart';
import 'package:medarkan/features/urgent/domain/entities/urgent_entities.dart';
import 'package:medarkan/features/urgent/presentation/widgets/urgent_request_card.dart';

void main() {
  final request = UrgentRequest(
    id: '10000000-0000-4000-8000-000000000001',
    pharmacyName: 'صيدلية النور والشفاء',
    area: 'الدقي',
    startsAt: DateTime.utc(2026, 10, 25, 12),
    durationHours: 8,
    feePiasters: 150000,
    status: 'live',
    paymentStatus: 'paid',
    createdAtRaw: '2026-10-25T09:00:00Z',
  );

  for (final locale in const [Locale('ar'), Locale('en')]) {
    testWidgets(
      'renders at 360 width and 2x text scale for ${locale.languageCode}',
      (tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          MaterialApp(
            locale: locale,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(2)),
              child: Scaffold(
                body: SingleChildScrollView(
                  child: UrgentRequestCard(request: request, onRespond: () {}),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text(request.pharmacyName), findsOneWidget);
      },
    );
  }

  testWidgets('fits the home card height in dark mode with clear shift labels', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ar'),
        theme: ThemeData.dark(),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SizedBox(
            height: 400,
            child: UrgentRequestCard(request: request, onRespond: () {}),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.textContaining('موعد الوردية:'), findsOneWidget);
    expect(find.text('مدة الوردية: 8 ساعات'), findsOneWidget);
  });
}
