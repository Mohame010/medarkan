import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/l10n/generated/app_localizations.dart';
import 'package:medarkan/core/location/egypt_admin_location.dart';
import 'package:medarkan/core/location/egypt_location_fields.dart';

void main() {
  testWidgets('supports custom RTL input at 360x640 and 2x text scale', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 640);
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final customCenter = TextEditingController();
    final customArea = TextEditingController();
    final centerFocus = FocusNode();
    final areaFocus = FocusNode();
    addTearDown(() {
      customCenter.dispose();
      customArea.dispose();
      centerFocus.dispose();
      areaFocus.dispose();
    });

    String? centerCode;
    String? areaCode;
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
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: const TextScaler.linear(2),
            viewInsets: const EdgeInsets.only(bottom: 240),
          ),
          child: child!,
        ),
        home: Scaffold(
          body: SafeArea(
            child: SingleChildScrollView(
              child: StatefulBuilder(
                builder: (context, setState) => EgyptLocationFields(
                  governorateId: 2,
                  centers: const [
                    EgyptCenter(
                      code: 'giza',
                      governorateId: 2,
                      nameAr: 'الجيزة',
                      nameEn: 'Giza',
                      areas: [
                        EgyptArea(
                          code: 'dokki',
                          nameAr: 'الدقي',
                          nameEn: 'Dokki',
                        ),
                      ],
                    ),
                  ],
                  centerCode: centerCode,
                  areaCode: areaCode,
                  customCenterController: customCenter,
                  customAreaController: customArea,
                  customCenterFocusNode: centerFocus,
                  customAreaFocusNode: areaFocus,
                  onCenterChanged: (value) => setState(() {
                    centerCode = value;
                    areaCode = null;
                  }),
                  onAreaChanged: (value) => setState(() => areaCode = value),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byType(DropdownButtonFormField<String>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('مركز أو مدينة أخرى...').last);
    await tester.pumpAndSettle();

    expect(centerCode, EgyptLocationFields.customCenterCode);
    expect(find.textContaining('اسم المركز أو المدينة'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
