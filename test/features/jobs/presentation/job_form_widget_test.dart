import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/l10n/generated/app_localizations.dart';
import 'package:medarkan/features/jobs/presentation/widgets/job_form.dart';

import '../job_fixtures.dart';

void main() {
  testWidgets('fits 360x640 LTR and shows both pharmacy gating reasons', (
    tester,
  ) async {
    await _setSmallSurface(tester);
    await _pump(
      tester,
      locale: const Locale('en'),
      pharmacies: [
        pharmacyFixture(status: 'unverified'),
        pharmacyFixture(status: 'verified', locationSet: false),
      ],
    );
    expect(
      find.text('Verification is required before this pharmacy can post jobs.'),
      findsOneWidget,
    );
    expect(
      find.text('Set the pharmacy location before posting a job.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('fits Arabic RTL at 2x text scale with keyboard open', (
    tester,
  ) async {
    await _setSmallSurface(tester);
    await _pump(
      tester,
      locale: const Locale('ar'),
      textScale: 2,
      keyboardInset: 240,
      pharmacies: [pharmacyFixture()],
    );
    expect(
      Directionality.of(tester.element(find.byType(JobForm))),
      TextDirection.rtl,
    );
    expect(find.text('الراتب (اختياري)'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('text fields reject digits and salary fields reject letters', (
    tester,
  ) async {
    await _setSmallSurface(tester);
    final controllers = await _pump(
      tester,
      locale: const Locale('en'),
      pharmacies: [pharmacyFixture()],
    );
    final fields = find.byType(TextField);

    await tester.enterText(fields.at(0), 'Pharmacist 123');
    await tester.enterText(fields.at(3), '50abc٠٠');

    expect(controllers['title']!.text, 'Pharmacist ');
    expect(controllers['salaryMin']!.text, '50٠٠');
  });

  testWidgets('job fields enforce their configured maximum lengths', (
    tester,
  ) async {
    await _setSmallSurface(tester);
    final controllers = await _pump(
      tester,
      locale: const Locale('en'),
      pharmacies: [pharmacyFixture()],
    );
    final fields = find.byType(TextField);

    await tester.enterText(fields.at(0), 'a' * 110);
    await tester.enterText(fields.at(2), 'b' * 90);
    await tester.enterText(fields.at(3), '12345678');

    expect(controllers['title']!.text.length, 100);
    expect(controllers['area']!.text.length, 80);
    expect(controllers['salaryMin']!.text, '1234567');
  });

  testWidgets('salary period appears before the single salary field', (
    tester,
  ) async {
    await _setSmallSurface(tester);
    await _pump(
      tester,
      locale: const Locale('en'),
      pharmacies: [pharmacyFixture()],
    );

    final periodY = tester.getTopLeft(find.text('Salary period')).dy;
    final salaryY = tester.getTopLeft(find.text('Salary in EGP')).dy;

    expect(periodY, lessThan(salaryY));
  });
}

Future<void> _setSmallSurface(WidgetTester tester) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(360, 640);
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

Future<Map<String, TextEditingController>> _pump(
  WidgetTester tester, {
  required Locale locale,
  required List<dynamic> pharmacies,
  double textScale = 1,
  double keyboardInset = 0,
}) async {
  final controllers = {
    for (final key in [
      'title',
      'description',
      'area',
      'salaryMin',
      'salaryMax',
    ])
      key: TextEditingController(),
  };
  final focusNodes = {for (final key in controllers.keys) key: FocusNode()};
  final customCenterController = TextEditingController();
  final customAreaController = TextEditingController();
  final customCenterFocusNode = FocusNode();
  final customAreaFocusNode = FocusNode();
  addTearDown(() {
    for (final controller in controllers.values) {
      controller.dispose();
    }
    for (final node in focusNodes.values) {
      node.dispose();
    }
    customCenterController.dispose();
    customAreaController.dispose();
    customCenterFocusNode.dispose();
    customAreaFocusNode.dispose();
  });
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
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
          viewInsets: EdgeInsets.only(bottom: keyboardInset),
        ),
        child: child!,
      ),
      home: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            child: JobForm(
              controllers: controllers,
              focusNodes: focusNodes,
              errors: const {},
              pharmacies: pharmacies.cast(),
              selectedPharmacyId: null,
              targetRole: 'pharmacist',
              employmentType: 'full_time',
              salaryPeriod: null,
              housingProvided: false,
              transportAllowance: false,
              durationDays: 14,
              customCenterController: customCenterController,
              customAreaController: customAreaController,
              customCenterFocusNode: customCenterFocusNode,
              customAreaFocusNode: customAreaFocusNode,
              isEditing: false,
              onPharmacyChanged: (_) {},
              onTargetRoleChanged: (_) {},
              onEmploymentTypeChanged: (_) {},
              onSalaryPeriodChanged: (_) {},
              onHousingChanged: (_) {},
              onTransportChanged: (_) {},
              onDurationChanged: (_) {},
              onPharmaciesChanged: () async {},
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return controllers;
}
