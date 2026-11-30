import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/l10n/generated/app_localizations.dart';
import 'package:medarkan/features/registration/presentation/cubit/legal_consultant_registration_cubit.dart';
import 'package:medarkan/features/registration/presentation/cubit/legal_consultant_registration_state.dart';
import 'package:medarkan/features/registration/presentation/cubit/pharmacist_registration_state.dart';
import 'package:medarkan/features/registration/presentation/screens/legal_consultant_registration_screen.dart';
import 'package:medarkan/features/registration/presentation/widgets/registration_validation_highlight.dart';
import 'package:medarkan/core/widgets/app_text_field.dart';
import 'package:mocktail/mocktail.dart';

class _Cubit extends MockCubit<LegalConsultantRegistrationState>
    implements LegalConsultantRegistrationCubit {}

void main() {
  testWidgets('scrolls to and briefly highlights the first invalid field', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final cubit = _Cubit();
    final states =
        StreamController<LegalConsultantRegistrationState>.broadcast();
    addTearDown(states.close);
    addTearDown(cubit.close);
    whenListen(
      cubit,
      states.stream,
      initialState: const LegalConsultantRegistrationState(
        status: RegistrationFormStatus.ready,
      ),
    );
    when(
      () => cubit.submit(
        fullName: any(named: 'fullName'),
        rawPhone: any(named: 'rawPhone'),
        barNumber: any(named: 'barNumber'),
        bio: any(named: 'bio'),
        hourlyRateEgp: any(named: 'hourlyRateEgp'),
      ),
    ).thenAnswer((_) async {
      states.add(
        const LegalConsultantRegistrationState(
          status: RegistrationFormStatus.ready,
          fieldErrors: {'rate': 'invalid_rate'},
        ),
      );
      return false;
    });

    await tester.pumpWidget(
      BlocProvider<LegalConsultantRegistrationCubit>.value(
        value: cubit,
        child: MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const LegalConsultantRegistrationScreen(),
        ),
      ),
    );
    await tester.pump();

    final l10n = AppLocalizations.of(
      tester.element(find.byType(LegalConsultantRegistrationScreen)),
    );
    final rateField = find.byWidgetPredicate(
      (widget) =>
          widget is RegistrationValidationHighlight &&
          widget.child is AppTextField &&
          (widget.child as AppTextField).label == l10n.legalHourlyRateLabel,
    );
    final initialRateFieldY = tester.getTopLeft(rateField).dy;
    final rateFieldScrollable = Scrollable.maybeOf(tester.element(rateField));
    expect(rateFieldScrollable, isNotNull);
    final initialScrollOffset = rateFieldScrollable!.position.pixels;
    await tester.tap(find.text(l10n.createAccountButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(tester.takeException(), isNull);
    expect(cubit.state.fieldErrors['rate'], 'invalid_rate');
    final highlightedField = find.byWidgetPredicate(
      (widget) =>
          widget is RegistrationValidationHighlight && widget.highlighted,
    );
    expect(highlightedField, findsOneWidget);
    final highlight = tester.widget<RegistrationValidationHighlight>(
      highlightedField,
    );
    expect(highlight.highlighted, isTrue);
    await tester.pump(const Duration(milliseconds: 500));
    expect(
      rateFieldScrollable.position.pixels,
      greaterThan(initialScrollOffset),
    );
    expect(tester.getTopLeft(rateField).dy, lessThan(initialRateFieldY));
    await tester.pump(const Duration(seconds: 2));
    expect(tester.takeException(), isNull);
  });

  for (final locale in const [Locale('en'), Locale('ar')]) {
    testWidgets(
      'registration remains usable at 360x640 and 2x text in ${locale.languageCode}',
      (tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final cubit = _Cubit();
        whenListen(
          cubit,
          const Stream<LegalConsultantRegistrationState>.empty(),
          initialState: const LegalConsultantRegistrationState(
            status: RegistrationFormStatus.ready,
          ),
        );

        await tester.pumpWidget(
          BlocProvider<LegalConsultantRegistrationCubit>.value(
            value: cubit,
            child: MaterialApp(
              locale: locale,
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
              home: const LegalConsultantRegistrationScreen(),
            ),
          ),
        );
        await tester.pump();

        expect(find.byType(LegalConsultantRegistrationScreen), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
