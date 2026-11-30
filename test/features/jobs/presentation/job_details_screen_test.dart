import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/l10n/generated/app_localizations.dart';
import 'package:medarkan/features/jobs/presentation/cubit/job_details_cubit.dart';
import 'package:medarkan/features/jobs/presentation/cubit/job_details_state.dart';
import 'package:medarkan/features/jobs/presentation/screens/job_details_screen.dart';
import 'package:mocktail/mocktail.dart';

import '../job_fixtures.dart';

class _MockJobDetailsCubit extends MockCubit<JobDetailsState>
    implements JobDetailsCubit {}

void main() {
  testWidgets(
    'shows edit in app bar and close above the filled applicants action',
    (tester) async {
      final cubit = _MockJobDetailsCubit();
      final job = jobFixture(
        expiresAt: DateTime.now().add(const Duration(days: 7)),
      );
      when(
        () => cubit.state,
      ).thenReturn(JobDetailsState(status: JobDetailsStatus.loaded, job: job));
      when(() => cubit.load()).thenAnswer((_) async {});
      addTearDown(cubit.close);

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('ar'),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: BlocProvider<JobDetailsCubit>.value(
            value: cubit,
            child: const JobDetailsScreen(),
          ),
        ),
      );
      await tester.pump();

      expect(find.widgetWithIcon(IconButton, Icons.edit_outlined), findsOne);
      expect(find.text('تعديل الوظيفة'), findsNothing);

      final close = find.widgetWithText(OutlinedButton, 'إغلاق الوظيفة');
      final applicants = find.widgetWithText(ElevatedButton, 'عرض المتقدمين');
      expect(close, findsOne);
      expect(applicants, findsOne);
      expect(
        tester.getTopLeft(close).dy,
        lessThan(tester.getTopLeft(applicants).dy),
      );
      expect(tester.takeException(), isNull);
    },
  );
}
