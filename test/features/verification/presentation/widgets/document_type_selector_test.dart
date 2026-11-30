import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/l10n/generated/app_localizations.dart';
import 'package:medarkan/features/verification/domain/entities/verification_document_type.dart';
import 'package:medarkan/features/verification/presentation/widgets/document_type_selector.dart';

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
    home: Scaffold(body: child),
  );
}

void main() {
  testWidgets('DocumentTypeSelector selects document types', (tester) async {
    VerificationDocumentType selected = VerificationDocumentType.syndicateCard;

    await tester.pumpWidget(
      buildTestWidget(
        child: StatefulBuilder(
          builder: (context, setState) {
            return DocumentTypeSelector(
              selectedType: selected,
              allowedTypes: VerificationDocumentType.values,
              onChanged: (newType) {
                setState(() => selected = newType);
              },
            );
          },
        ),
      ),
    );

    expect(find.text('كارنيه نقابة الصيادلة'), findsOneWidget);
    expect(find.text('كارنيه طالب امتياز'), findsNothing);
    expect(find.text('شهادة قيد وتدريب'), findsOneWidget);

    await tester.tap(find.text('شهادة قيد وتدريب'));
    await tester.pumpAndSettle();

    expect(selected, VerificationDocumentType.enrollmentCertificate);
  });

  testWidgets('DocumentTypeSelector ignores disabled document types', (
    tester,
  ) async {
    var selected = VerificationDocumentType.syndicateCard;

    await tester.pumpWidget(
      buildTestWidget(
        child: DocumentTypeSelector(
          selectedType: selected,
          allowedTypes: const [VerificationDocumentType.syndicateCard],
          onChanged: (newType) => selected = newType,
        ),
      ),
    );

    expect(find.text('كارنيه طالب امتياز'), findsNothing);
    expect(selected, VerificationDocumentType.syndicateCard);
  });
}
