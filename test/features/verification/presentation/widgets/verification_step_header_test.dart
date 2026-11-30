import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/l10n/generated/app_localizations.dart';
import 'package:medarkan/features/verification/presentation/widgets/verification_step_header.dart';

Widget buildTestWidget({required Widget child}) {
  return MaterialApp(
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: const [Locale('ar'), Locale('en')],
    locale: const Locale('ar'),
    home: Scaffold(
      body: Padding(padding: const EdgeInsets.all(16.0), child: child),
    ),
  );
}

void main() {
  testWidgets(
    'VerificationStepHeader renders step indicator and verified badge',
    (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          child: const VerificationStepHeader(
            currentStep: 2,
            totalSteps: 4,
            stepTitle: 'بيانات الهوية والترخيص',
          ),
        ),
      );

      expect(find.textContaining('الخطوة 2 من 4'), findsOneWidget);
      expect(find.text('توثيق معتمد'), findsOneWidget);
      expect(find.byType(VerificationStepHeader), findsOneWidget);
    },
  );
}
