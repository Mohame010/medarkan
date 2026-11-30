import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/theme/app_theme.dart';
import 'package:medarkan/core/widgets/app_text_field.dart';

void main() {
  Widget buildTestableWidget({
    required Widget child,
    TextDirection textDirection = TextDirection.rtl,
  }) {
    return MaterialApp(
      theme: AppTheme.lightTheme,
      home: Directionality(
        textDirection: textDirection,
        child: Scaffold(
          body: Padding(padding: const EdgeInsets.all(16.0), child: child),
        ),
      ),
    );
  }

  testWidgets('renders label and sublabel', (tester) async {
    await tester.pumpWidget(
      buildTestableWidget(
        child: const AppTextField(
          label: 'اسم الصيدلية',
          sublabel: 'كما هو في الترخيص',
        ),
      ),
    );

    expect(find.textContaining('اسم الصيدلية'), findsOneWidget);
    expect(find.text('كما هو في الترخيص'), findsOneWidget);
  });

  testWidgets('renders red asterisk when isRequired is true', (tester) async {
    await tester.pumpWidget(
      buildTestableWidget(
        child: const AppTextField(label: 'الاسم الكامل', isRequired: true),
      ),
    );

    expect(find.textContaining('*'), findsOneWidget);
  });

  testWidgets('updates controller on text entry', (tester) async {
    final controller = TextEditingController();

    await tester.pumpWidget(
      buildTestableWidget(
        child: AppTextField(controller: controller, hintText: 'ادخل الاسم'),
      ),
    );

    await tester.enterText(find.byType(TextField), 'د. طارق');
    await tester.pump();

    expect(controller.text, 'د. طارق');
  });

  testWidgets('displays errorText when provided', (tester) async {
    await tester.pumpWidget(
      buildTestableWidget(
        child: const AppTextField(
          label: 'رقم الهاتف',
          errorText: 'رقم الهاتف غير صحيح',
        ),
      ),
    );

    expect(find.text('رقم الهاتف غير صحيح'), findsOneWidget);
  });

  testWidgets('renders prefix and suffix icons', (tester) async {
    await tester.pumpWidget(
      buildTestableWidget(
        child: const AppTextField(
          prefixIcon: Icon(Icons.person_outline),
          suffixIcon: Icon(Icons.check),
        ),
      ),
    );

    expect(find.byIcon(Icons.person_outline), findsOneWidget);
    expect(find.byIcon(Icons.check), findsOneWidget);
  });
}
