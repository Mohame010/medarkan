import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/l10n/generated/app_localizations.dart';
import 'package:medarkan/features/registration/presentation/widgets/registration_password_fields.dart';

void main() {
  Widget buildSubject({
    required TextEditingController password,
    required TextEditingController confirmPassword,
    bool invalid = false,
  }) {
    return MaterialApp(
      locale: const Locale('ar'),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: RegistrationPasswordFields(
            password: password,
            confirmPassword: confirmPassword,
            invalid: invalid,
          ),
        ),
      ),
    );
  }

  testWidgets('shows hint texts and toggles password visibility on both fields',
      (tester) async {
    final password = TextEditingController();
    final confirmPassword = TextEditingController();
    addTearDown(() {
      password.dispose();
      confirmPassword.dispose();
    });

    await tester.pumpWidget(
      buildSubject(password: password, confirmPassword: confirmPassword),
    );
    await tester.pumpAndSettle();

    expect(find.text('8 أحرف على الأقل'), findsAtLeastNWidgets(1));
    expect(find.text('أعد إدخال كلمة السر'), findsOneWidget);

    final textFieldsBefore = tester.widgetList<TextField>(find.byType(TextField)).toList();
    expect(textFieldsBefore[0].obscureText, isTrue);
    expect(textFieldsBefore[1].obscureText, isTrue);

    final eyeButtons = find.byIcon(Icons.visibility_outlined);
    expect(eyeButtons, findsNWidgets(2));

    await tester.tap(eyeButtons.first);
    await tester.pump();
    final textFieldsAfterFirst = tester.widgetList<TextField>(find.byType(TextField)).toList();
    expect(textFieldsAfterFirst[0].obscureText, isFalse);
    expect(textFieldsAfterFirst[1].obscureText, isTrue);

    await tester.tap(find.byIcon(Icons.visibility_outlined));
    await tester.pump();
    final textFieldsAfterBoth = tester.widgetList<TextField>(find.byType(TextField)).toList();
    expect(textFieldsAfterBoth[0].obscureText, isFalse);
    expect(textFieldsAfterBoth[1].obscureText, isFalse);
  });

  testWidgets('validates password and confirm password independently',
      (tester) async {
    final password = TextEditingController(text: 'ValidPass123');
    final confirmPassword = TextEditingController(text: 'Different123');
    addTearDown(() {
      password.dispose();
      confirmPassword.dispose();
    });

    await tester.pumpWidget(
      buildSubject(
        password: password,
        confirmPassword: confirmPassword,
        invalid: true,
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('كلمة السر يجب أن تكون من 8 إلى 72 حرفًا بدون رموز تحكم.'),
      findsNothing,
    );
    expect(find.text('تأكد أن كلمتي السر متطابقتان.'), findsOneWidget);
  });
}
