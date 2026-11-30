import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/core/l10n/generated/app_localizations.dart';
import 'package:medarkan/features/auth/domain/entities/otp_target.dart';
import 'package:medarkan/features/auth/presentation/cubit/otp_verification_cubit.dart';
import 'package:medarkan/features/auth/presentation/cubit/otp_verification_state.dart';
import 'package:medarkan/features/auth/presentation/screens/otp_verification_screen.dart';
import 'package:mocktail/mocktail.dart';

class MockOtpVerificationCubit extends MockCubit<OtpVerificationState>
    implements OtpVerificationCubit {}

void main() {
  testWidgets('does not show the same failure again on countdown updates', (
    tester,
  ) async {
    final states = StreamController<OtpVerificationState>();
    final cubit = MockOtpVerificationCubit();
    const initialState = OtpVerificationState();
    const failure = InvalidOrExpiredOtpFailure();

    when(() => cubit.target).thenReturn(const PhoneTarget('+201000000000'));
    whenListen(cubit, states.stream, initialState: initialState);
    addTearDown(states.close);
    addTearDown(cubit.close);

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider<OtpVerificationCubit>.value(
          value: cubit,
          child: const OtpVerificationScreen(),
        ),
      ),
    );

    states.add(
      const OtpVerificationState(
        status: OtpVerificationStatus.failure,
        resendCountdownSeconds: 59,
        failure: failure,
      ),
    );
    await tester.pump();
    expect(find.text('Invalid or expired verification code'), findsOne);

    await tester.pump(const Duration(seconds: 1));
    states.add(
      const OtpVerificationState(
        status: OtpVerificationStatus.failure,
        resendCountdownSeconds: 58,
        failure: failure,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    expect(find.text('Invalid or expired verification code'), findsNothing);
  });
}
