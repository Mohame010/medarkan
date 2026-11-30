import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/l10n/generated/app_localizations.dart';
import 'package:medarkan/core/location/location_types.dart';
import 'package:medarkan/features/pharmacies/domain/entities/pharmacy.dart';
import 'package:medarkan/features/pharmacies/domain/usecases/capture_pharmacy_location_use_case.dart';
import 'package:medarkan/features/pharmacies/domain/usecases/get_pharmacy_use_case.dart';
import 'package:medarkan/features/pharmacies/presentation/cubit/pharmacy_location_cubit.dart';
import 'package:medarkan/features/pharmacies/presentation/screens/pharmacy_location_screen.dart';
import 'package:mocktail/mocktail.dart';

class MockGetPharmacy extends Mock implements GetPharmacyUseCase {}

class MockCaptureLocation extends Mock
    implements CapturePharmacyLocationUseCase {}

void main() {
  late MockGetPharmacy getPharmacy;
  late MockCaptureLocation captureLocation;

  setUp(() {
    getPharmacy = MockGetPharmacy();
    captureLocation = MockCaptureLocation();
    when(
      () => getPharmacy('pharmacy-id'),
    ).thenAnswer((_) async => ApiResult.success(_pharmacy));
    when(() => captureLocation.cancel()).thenAnswer((_) async {});
  });

  testWidgets('fits a 360x640 English screen', (tester) async {
    await _setSmallSurface(tester);
    await _pumpScreen(
      tester,
      getPharmacy: getPharmacy,
      captureLocation: captureLocation,
      locale: const Locale('en'),
    );

    expect(find.text('Use your current location'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('fits Arabic RTL at 2x text with keyboard inset', (tester) async {
    await _setSmallSurface(tester);
    await _pumpScreen(
      tester,
      getPharmacy: getPharmacy,
      captureLocation: captureLocation,
      locale: const Locale('ar'),
      textScale: 2,
      keyboardInset: 240,
    );

    expect(
      Directionality.of(tester.element(find.text('متابعة'))),
      TextDirection.rtl,
    );
    expect(find.text('متابعة'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('explains that location services are off and offers settings', (
    tester,
  ) async {
    await _setSmallSurface(tester);
    when(() => captureLocation.capture()).thenAnswer(
      (_) async => const AppLocationCaptureResult(
        AppLocationCaptureStatus.servicesDisabled,
      ),
    );
    when(
      () => captureLocation.openLocationSettings(),
    ).thenAnswer((_) async => true);
    await _pumpScreen(
      tester,
      getPharmacy: getPharmacy,
      captureLocation: captureLocation,
      locale: const Locale('en'),
    );

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Location services are off'), findsOneWidget);
    expect(find.text('Open location settings'), findsOneWidget);
    expect(
      find.text('Turn on device location services, then return and try again.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Open location settings'));
    await tester.pump();
    verify(() => captureLocation.openLocationSettings()).called(1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows an explicit success state after saving the location', (
    tester,
  ) async {
    await _setSmallSurface(tester);
    when(() => captureLocation.capture()).thenAnswer(
      (_) async => const AppLocationCaptureResult(
        AppLocationCaptureStatus.ready,
        quality: AppLocationAccuracyQuality.good,
      ),
    );
    when(
      () => captureLocation.confirm('pharmacy-id'),
    ).thenAnswer((_) async => const ApiResult<void>.success(null));
    await _pumpScreen(
      tester,
      getPharmacy: getPharmacy,
      captureLocation: captureLocation,
      locale: const Locale('en'),
    );

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save location'));
    await tester.pumpAndSettle();

    expect(find.text('Pharmacy location saved.'), findsOneWidget);
    expect(find.text('Close'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Future<void> _setSmallSurface(WidgetTester tester) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(360, 640);
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

Future<void> _pumpScreen(
  WidgetTester tester, {
  required GetPharmacyUseCase getPharmacy,
  required CapturePharmacyLocationUseCase captureLocation,
  required Locale locale,
  double textScale = 1,
  double keyboardInset = 0,
}) async {
  final cubit = PharmacyLocationCubit(
    pharmacyId: 'pharmacy-id',
    getPharmacy: getPharmacy,
    captureLocation: captureLocation,
  );
  addTearDown(cubit.close);
  await tester.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
          viewInsets: EdgeInsets.only(bottom: keyboardInset),
        ),
        child: child!,
      ),
      home: BlocProvider.value(
        value: cubit,
        child: const PharmacyLocationScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

final _pharmacy = Pharmacy(
  id: 'pharmacy-id',
  name: 'Pharmacy',
  licenseHolderName: 'Owner Name',
  managerName: 'Manager Name',
  licenseNumber: '123',
  governorateId: 1,
  address: 'Address',
  status: 'unverified',
  locationSet: false,
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
);
