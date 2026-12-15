import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/l10n/generated/app_localizations.dart';
import 'package:medarkan/features/applications/domain/entities/application_entities.dart';
import 'package:medarkan/features/applications/presentation/widgets/owner_application_card.dart';
import 'package:medarkan/features/jobs/domain/entities/job_question.dart';

void main() {
  testWidgets(
    'owner application card renders applicant name and details without overflow at 2x text scale',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final now = DateTime(2026, 11, 11, 12);
      final application = OwnerApplication(
        id: 'app-1',
        jobId: 'job-1',
        jobTitle: 'صيدلي مسؤول',
        status: ApplicationStatuses.submitted,
        createdAtRaw: now.toIso8601String(),
        createdAt: now,
        statusChangedAt: now,
        applicantFullName: 'أحمد محمد عبد الرحمن الشافعي',
        applicantKind: 'pharmacist',
        governorateNameAr: 'القاهرة',
        governorateNameEn: 'Cairo',
        universityNameAr: 'جامعة القاهرة - كلية الصيدلة',
        universityNameEn: 'Cairo University',
        graduationYear: 2021,
        contactPhone: '01012345678',
        answers: const [
          JobQuestionAnswer(
            questionId: 'q-1',
            question: 'هل لديك خبرة في العمل بنظام الورديات المسائية؟',
            answer: 'نعم، لدي خبرة ثلاث سنوات في صيدلية كبرى.',
          ),
        ],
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
              child: OwnerApplicationCard(
                application: application,
                acting: false,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('أحمد محمد عبد الرحمن الشافعي'), findsOneWidget);
      expect(find.text('القاهرة'), findsOneWidget);
      expect(find.text('جامعة القاهرة - كلية الصيدلة'), findsOneWidget);
      expect(find.text('2021'), findsOneWidget);
      expect(find.text('01012345678'), findsOneWidget);
      expect(
        find.text('هل لديك خبرة في العمل بنظام الورديات المسائية؟'),
        findsOneWidget,
      );
      expect(
        find.text('نعم، لدي خبرة ثلاث سنوات في صيدلية كبرى.'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );
}
