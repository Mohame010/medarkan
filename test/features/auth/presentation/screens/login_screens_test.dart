import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/core/l10n/generated/app_localizations.dart';
import 'package:medarkan/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:medarkan/features/auth/presentation/cubit/auth_state.dart';
import 'package:medarkan/features/auth/presentation/cubit/email_login_cubit.dart';
import 'package:medarkan/features/auth/presentation/cubit/email_login_state.dart';
import 'package:medarkan/features/auth/presentation/cubit/phone_login_cubit.dart';
import 'package:medarkan/features/auth/presentation/cubit/phone_login_state.dart';
import 'package:medarkan/features/auth/presentation/screens/email_login_screen.dart';
import 'package:medarkan/features/auth/presentation/screens/phone_login_screen.dart';
import 'package:mocktail/mocktail.dart';

class MockPhoneLoginCubit extends MockCubit<PhoneLoginState>
    implements PhoneLoginCubit {}

class MockEmailLoginCubit extends MockCubit<EmailLoginState>
    implements EmailLoginCubit {}

class MockAuthCubit extends MockCubit<AuthState> implements AuthCubit {}

void main() {
  late MockPhoneLoginCubit phoneLoginCubit;
  late MockEmailLoginCubit emailLoginCubit;
  late MockAuthCubit authCubit;

  setUp(() {
    phoneLoginCubit = MockPhoneLoginCubit();
    emailLoginCubit = MockEmailLoginCubit();
    authCubit = MockAuthCubit();
    when(() => phoneLoginCubit.state).thenReturn(const PhoneLoginInitial());
    when(() => emailLoginCubit.state).thenReturn(const EmailLoginInitial());
    when(() => authCubit.state).thenReturn(const AuthInitial());
  });

  Widget wrapWithApp(Widget child) {
    return MaterialApp(
      locale: const Locale('ar'),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, widget) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: const TextScaler.linear(2),
        ),
        child: widget!,
      ),
      home: MultiBlocProvider(
        providers: [
          BlocProvider<AuthCubit>.value(value: authCubit),
          BlocProvider<PhoneLoginCubit>.value(value: phoneLoginCubit),
          BlocProvider<EmailLoginCubit>.value(value: emailLoginCubit),
        ],
        child: child,
      ),
    );
  }

  testWidgets('PhoneLoginScreen renders ordered fields and validates on submit',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    when(() => phoneLoginCubit.submitPhone(any(), any()))
        .thenAnswer((_) async {});

    await tester.pumpWidget(wrapWithApp(const PhoneLoginScreen()));
    await tester.pumpAndSettle();

    expect(find.text('تسجيل الدخول بالهاتف'), findsAtLeastNWidgets(1));
    expect(find.text('رقم الهاتف المحمول'), findsOneWidget);
    expect(find.text('كلمة السر'), findsOneWidget);
    expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);

    await tester.tap(find.text('تسجيل الدخول بكلمة السر'));
    await tester.pump();
    verifyNever(() => phoneLoginCubit.submitPhone(any(), any()));
    expect(
      find.text('يرجى إدخال رقم هاتف محمول مصري صحيح (مثال: 010XXXXXXXX)'),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextField).first, '01012345678');
    await tester.enterText(find.byType(TextField).last, 'ValidPass123');
    await tester.tap(find.text('تسجيل الدخول بكلمة السر'));
    await tester.pump();

    verify(() => phoneLoginCubit.submitPhone('01012345678', 'ValidPass123'))
        .called(1);
  });

  testWidgets('EmailLoginScreen validates and maps invalid_credentials failure',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    whenListen(
      emailLoginCubit,
      Stream<EmailLoginState>.fromIterable([
        const EmailLoginLoading(),
        const EmailLoginFailure(
          AuthFailure(
            message: 'Invalid credentials',
            code: 'invalid_credentials',
          ),
        ),
      ]),
      initialState: const EmailLoginInitial(),
    );

    await tester.pumpWidget(wrapWithApp(const EmailLoginScreen()));
    await tester.pumpAndSettle();

    expect(
      find.text('رقم الهاتف أو البريد الإلكتروني أو كلمة السر غير صحيحة.'),
      findsOneWidget,
    );
  });
}
