import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/l10n/generated/app_localizations.dart';
import 'package:medarkan/features/verification/presentation/widgets/verification_challenge_card.dart';

void main() {
  testWidgets('shows the code and white-paper instruction', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ar'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [Locale('ar'), Locale('en')],
        home: Scaffold(
          body: VerificationChallengeCard(
            code: 'ABC123',
            expiresAt: DateTime.now().add(const Duration(minutes: 5)),
          ),
        ),
      ),
    );

    expect(find.text('ABC123'), findsOneWidget);
    expect(find.textContaining('ورقة بيضاء'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
