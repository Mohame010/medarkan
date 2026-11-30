import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/l10n/generated/app_localizations.dart';
import 'package:medarkan/features/applications/domain/entities/application_entities.dart';
import 'package:medarkan/features/applications/presentation/widgets/my_application_card.dart';

void main() {
  testWidgets('application progress fits a small screen with large text', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final now = DateTime(2026, 11, 11, 12);
    final application = MyApplication(
      id: 'application-id',
      jobId: 'job-id',
      status: ApplicationStatuses.shortlisted,
      jobTitle: 'صيدلي مسؤول عن الوردية المسائية',
      pharmacyName: 'صيدلية الشفاء الجديدة',
      governorateNameAr: 'القاهرة',
      governorateNameEn: 'Cairo',
      createdAtRaw: now.toIso8601String(),
      createdAt: now,
      statusChangedAt: now.add(const Duration(days: 1)),
      isJobAvailable: true,
    );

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
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: const TextScaler.linear(2)),
          child: child!,
        ),
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: MyApplicationCard(
              application: application,
              acting: false,
              onWithdraw: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('مسار الطلب'), findsOneWidget);
    expect(find.text('القائمة المختصرة'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
