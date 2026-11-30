import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/l10n/generated/app_localizations.dart';
import 'package:medarkan/features/urgent/domain/entities/urgent_entities.dart';
import 'package:medarkan/features/urgent/presentation/widgets/urgent_owner_request_section.dart';

void main() {
  final request = UrgentRequest(
    id: '10000000-0000-4000-8000-000000000001',
    pharmacyName: 'صيدلية النور',
    area: 'الدقي',
    startsAt: DateTime.utc(2026, 10, 28, 12),
    durationHours: 8,
    feePiasters: 50000,
    status: 'awaiting_payment',
    paymentStatus: 'awaiting',
    pricePiasters: 15000,
    createdAtRaw: '2026-10-27T09:00:00Z',
  );

  for (final locale in const [Locale('ar'), Locale('en')]) {
    testWidgets(
      'shows complete payment at 360 width and 2x text scale for ${locale.languageCode}',
      (tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        String? openedRequestId;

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
                  child: UrgentOwnerRequestSection(
                    title: 'Requests',
                    requests: [request],
                    responses: const [],
                    responsesRequestId: null,
                    choosingResponseId: null,
                    openingPaymentRequestId: null,
                    onlinePaymentsEnabled: true,
                    onOpenPayment: (id) => openedRequestId = id,
                    onCancel: (_) {},
                    onChooseApplicant: (_, _) {},
                    onShowContact: (_) {},
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final l10n = await AppLocalizations.delegate.load(locale);
        expect(tester.takeException(), isNull);
        expect(find.text(l10n.fawaterakCompletePayment), findsOneWidget);

        await tester.tap(find.text(l10n.fawaterakCompletePayment));
        expect(openedRequestId, request.id);
      },
    );
  }
}
