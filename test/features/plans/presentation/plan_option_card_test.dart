import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/l10n/generated/app_localizations.dart';
import 'package:medarkan/features/plans/domain/entities/plan_entities.dart';
import 'package:medarkan/features/plans/presentation/widgets/plan_option_card.dart';

void main() {
  testWidgets('fits a narrow Arabic screen at large text scale', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ar'),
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
              padding: const EdgeInsets.all(20),
              child: PlanOptionCard(
                plan: _plan,
                isLoading: false,
                onSelect: () {},
              ),
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('الباقة الاحترافية الشهرية'), findsOneWidget);
  });
}

const _plan = PlanOption(
  code: 'pro_month',
  audience: 'practitioner',
  nameAr: 'الباقة الاحترافية الشهرية',
  nameEn: 'Professional monthly plan',
  applicationsIncluded: 50,
  urgentIncluded: 0,
  proposalsIncluded: 0,
  durationDays: 30,
  pricePiasters: 12900,
);
