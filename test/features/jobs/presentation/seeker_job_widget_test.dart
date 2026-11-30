import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/l10n/generated/app_localizations.dart';
import 'package:medarkan/features/applications/domain/entities/application_entities.dart';
import 'package:medarkan/features/jobs/domain/entities/job_search_filters.dart';
import 'package:medarkan/features/jobs/presentation/cubit/seeker_job_search_cubit.dart';
import 'package:medarkan/features/jobs/presentation/cubit/seeker_job_search_state.dart';
import 'package:medarkan/features/jobs/presentation/cubit/saved_jobs_cubit.dart';
import 'package:medarkan/features/jobs/presentation/screens/job_browse_screen.dart';
import 'package:medarkan/features/jobs/presentation/widgets/job_filter_sheet.dart';
import 'package:medarkan/features/jobs/presentation/widgets/seeker_job_details_content.dart';
import 'package:medarkan/features/jobs/presentation/widgets/seeker_job_card.dart';
import 'package:medarkan/features/lookups/domain/entities/governorate.dart';
import 'package:mocktail/mocktail.dart';

import '../job_fixtures.dart';

class _MockSearchCubit extends MockCubit<SeekerJobSearchState>
    implements SeekerJobSearchCubit {}

class _MockSavedJobsCubit extends MockCubit<SavedJobsState>
    implements SavedJobsCubit {}

void main() {
  testWidgets('browse list fits 360x640 in English LTR', (tester) async {
    await _smallSurface(tester);
    final cubit = _MockSearchCubit();
    when(() => cubit.state).thenReturn(
      SeekerJobSearchState(
        status: SeekerJobSearchStatus.loaded,
        items: [seekerJobFixture()],
        governorates: const [_cairo],
      ),
    );
    when(() => cubit.load()).thenAnswer((_) async {});
    when(() => cubit.loadMore()).thenAnswer((_) async {});
    when(() => cubit.refresh()).thenAnswer((_) async {});
    final saved = _MockSavedJobsCubit();
    when(() => saved.state).thenReturn(const SavedJobsState());
    addTearDown(cubit.close);
    addTearDown(saved.close);
    await _pump(
      tester,
      locale: const Locale('en'),
      child: MultiBlocProvider(
        providers: [
          BlocProvider<SeekerJobSearchCubit>.value(value: cubit),
          BlocProvider<SavedJobsCubit>.value(value: saved),
        ],
        child: const JobBrowseScreen(),
      ),
    );
    expect(find.text('Community pharmacist'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('browse list fits Arabic RTL at 2x text scale', (tester) async {
    await _smallSurface(tester);
    final cubit = _MockSearchCubit();
    when(() => cubit.state).thenReturn(
      SeekerJobSearchState(
        status: SeekerJobSearchStatus.loaded,
        items: [seekerJobFixture()],
        governorates: const [_cairo],
      ),
    );
    when(() => cubit.load()).thenAnswer((_) async {});
    when(() => cubit.loadMore()).thenAnswer((_) async {});
    when(() => cubit.refresh()).thenAnswer((_) async {});
    final saved = _MockSavedJobsCubit();
    when(() => saved.state).thenReturn(const SavedJobsState());
    addTearDown(cubit.close);
    addTearDown(saved.close);
    await _pump(
      tester,
      locale: const Locale('ar'),
      textScale: 2,
      child: MultiBlocProvider(
        providers: [
          BlocProvider<SeekerJobSearchCubit>.value(value: cubit),
          BlocProvider<SavedJobsCubit>.value(value: saved),
        ],
        child: const JobBrowseScreen(),
      ),
    );
    expect(
      Directionality.of(tester.element(find.byType(JobBrowseScreen))),
      TextDirection.rtl,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('filter sheet remains usable with keyboard inset', (
    tester,
  ) async {
    await _smallSurface(tester);
    await _pump(
      tester,
      locale: const Locale('en'),
      textScale: 2,
      keyboardInset: 240,
      child: const JobFilterSheet(
        initialFilters: JobSearchFilters(),
        governorates: [_cairo],
      ),
    );
    expect(find.text('Apply filters'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'description markup and links render as literal selectable text',
    (tester) async {
      const description = '**bold** <b>html</b> https://example.com';
      await _pump(
        tester,
        locale: const Locale('en'),
        child: Scaffold(
          body: SingleChildScrollView(
            child: SeekerJobDetailsContent(
              job: seekerJobFixture(description: description),
            ),
          ),
        ),
      );
      final selectable = tester.widget<SelectableText>(
        find.widgetWithText(SelectableText, description),
      );
      expect(selectable.data, description);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('save control does not trigger the job card action', (
    tester,
  ) async {
    var cardTaps = 0;
    var saveTaps = 0;
    await _pump(
      tester,
      locale: const Locale('en'),
      child: Scaffold(
        body: SeekerJobCard(
          job: seekerJobFixture(),
          onTap: () => cardTaps++,
          onToggleSaved: () => saveTaps++,
        ),
      ),
    );

    await tester.tap(find.byTooltip('Save job'));
    await tester.pump();

    expect(saveTaps, 1);
    expect(cardTaps, 0);
  });

  testWidgets('an applied job card shows the applied action', (tester) async {
    await _smallSurface(tester);
    await _pump(
      tester,
      locale: const Locale('ar'),
      textScale: 2,
      child: Scaffold(
        body: ListView(
          children: [
            SeekerJobCard(
              job: seekerJobFixture(),
              application: _application,
              onTap: () {},
              onToggleSaved: () {},
            ),
          ],
        ),
      ),
    );

    expect(find.text('تم التقديم'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Future<void> _smallSurface(WidgetTester tester) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(360, 640);
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

Future<void> _pump(
  WidgetTester tester, {
  required Locale locale,
  required Widget child,
  double textScale = 1,
  double keyboardInset = 0,
}) => tester.pumpWidget(
  MaterialApp(
    locale: locale,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, appChild) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: TextScaler.linear(textScale),
        viewInsets: EdgeInsets.only(bottom: keyboardInset),
      ),
      child: appChild!,
    ),
    home: child,
  ),
);

const _cairo = Governorate(id: 1, nameAr: 'القاهرة', nameEn: 'Cairo');
final _application = MyApplication(
  id: '00000000-0000-4000-8000-000000000003',
  jobId: '00000000-0000-4000-8000-000000000002',
  status: ApplicationStatuses.submitted,
  jobTitle: 'Community pharmacist',
  pharmacyName: 'Test Pharmacy',
  governorateNameAr: 'القاهرة',
  governorateNameEn: 'Cairo',
  createdAtRaw: '2026-10-19T10:20:30.123456+00:00',
  createdAt: DateTime.utc(2026, 10, 19),
  statusChangedAt: DateTime.utc(2026, 10, 19),
  isJobAvailable: true,
);
