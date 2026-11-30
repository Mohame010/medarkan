import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/l10n/generated/app_localizations.dart';
import 'package:medarkan/features/legal_consultations/domain/entities/legal_owner_entities.dart';
import 'package:medarkan/features/legal_consultations/domain/repositories/legal_owner_repository.dart';
import 'package:medarkan/features/legal_consultations/presentation/cubit/legal_owner_cubits.dart';
import 'package:medarkan/features/legal_consultations/presentation/screens/legal_owner_requests_screen.dart';

class _FakeLegalOwnerRepository extends Fake implements LegalOwnerRepository {
  final requestedStatuses = <String?>[];

  @override
  Future<ApiResult<List<LegalOwnerRequest>>> myRequests({
    LegalOwnerFilters filters = const LegalOwnerFilters(),
    String? afterCreatedAt,
    String? afterId,
    int limit = 20,
  }) async {
    requestedStatuses.add(filters.status);
    return const ApiResult.success(<LegalOwnerRequest>[]);
  }
}

void main() {
  late _FakeLegalOwnerRepository repository;
  late LegalOwnerRequestListCubit cubit;

  setUp(() {
    repository = _FakeLegalOwnerRepository();
    cubit = LegalOwnerRequestListCubit(repository);
  });

  tearDown(() async {
    await cubit.close();
  });

  Widget app({Locale locale = const Locale('en'), double textScale = 1}) =>
      BlocProvider.value(
        value: cubit,
        child: MaterialApp(
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(textScale)),
              child: const Scaffold(
                body: LegalOwnerRequestsView(showCreateAction: false),
              ),
            ),
          ),
        ),
      );

  testWidgets('status chips request the selected filter', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await cubit.load();
    await tester.pumpWidget(app());

    await tester.tap(find.widgetWithText(ChoiceChip, 'Cancelled'));
    await tester.pumpAndSettle();

    expect(repository.requestedStatuses, [null, 'cancelled']);
    expect(cubit.state.filters.status, 'cancelled');
    expect(tester.takeException(), isNull);
  });

  testWidgets('status chips wrap at small width with Arabic large text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await cubit.load();
    await tester.pumpWidget(app(locale: const Locale('ar'), textScale: 2));
    await tester.pumpAndSettle();

    expect(find.text('كل الاستشارات'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
