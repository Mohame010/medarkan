import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:medarkan/core/l10n/generated/app_localizations.dart';
import 'package:medarkan/core/di/injection_container.dart';
import 'package:medarkan/core/router/app_routes.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_entry_cubit.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_entry_state.dart';
import 'package:medarkan/features/auth/domain/entities/auth_user.dart';
import 'package:medarkan/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:medarkan/features/auth/presentation/cubit/auth_state.dart';
import 'package:medarkan/features/applications/presentation/cubit/my_applications_cubit.dart';
import 'package:medarkan/features/home/domain/entities/user_profile.dart';
import 'package:medarkan/features/legal_consultations/presentation/cubit/legal_owner_cubits.dart';
import 'package:medarkan/features/home/presentation/cubit/home_cubit.dart';
import 'package:medarkan/features/home/presentation/cubit/home_state.dart';
import 'package:medarkan/features/home/presentation/screens/home_screen.dart';
import 'package:medarkan/features/jobs/presentation/cubit/seeker_job_search_cubit.dart';
import 'package:medarkan/features/jobs/presentation/cubit/seeker_job_search_state.dart';
import 'package:medarkan/features/jobs/presentation/cubit/job_list_cubit.dart';
import 'package:medarkan/features/jobs/presentation/cubit/job_list_state.dart';
import 'package:medarkan/features/jobs/presentation/cubit/saved_jobs_cubit.dart';
import 'package:medarkan/features/notifications/presentation/cubit/unread_notifications_cubit.dart';
import 'package:medarkan/features/plans/presentation/cubit/plans_cubit.dart';
import 'package:medarkan/features/urgent/presentation/cubit/urgent_list_cubit.dart';
import 'package:medarkan/features/urgent/presentation/cubit/urgent_responses_cubit.dart';
import 'package:medarkan/features/verification/presentation/cubit/verification_status_cubit.dart';
import 'package:mocktail/mocktail.dart';
import '../../jobs/job_fixtures.dart';

class _MockHomeCubit extends MockCubit<HomeState> implements HomeCubit {}

class _MockVerificationCubit extends MockCubit<VerificationStatusState>
    implements VerificationStatusCubit {}

class _MockAdminCubit extends MockCubit<AdminEntryState>
    implements AdminEntryCubit {}

class _MockSeekerJobsCubit extends MockCubit<SeekerJobSearchState>
    implements SeekerJobSearchCubit {}

class _MockSavedJobsCubit extends MockCubit<SavedJobsState>
    implements SavedJobsCubit {}

class _MockUnreadNotificationsCubit extends MockCubit<int>
    implements UnreadNotificationsCubit {}

class _MockUrgentListCubit extends MockCubit<UrgentListState>
    implements UrgentListCubit {}

class _MockUrgentResponsesCubit extends MockCubit<UrgentResponsesState>
    implements UrgentResponsesCubit {}

class _MockMyApplicationsCubit extends MockCubit<MyApplicationsState>
    implements MyApplicationsCubit {}

class _MockLegalOwnerEntitlementsCubit
    extends MockCubit<LegalOwnerEntitlementsState>
    implements LegalOwnerEntitlementsCubit {}

class _MockAuthCubit extends MockCubit<AuthState> implements AuthCubit {}

class _MockPlansCubit extends MockCubit<PlansState> implements PlansCubit {}

class _MockJobListCubit extends MockCubit<JobListState>
    implements JobListCubit {}

void main() {
  testWidgets('practitioner can open saved jobs and owner can open My jobs', (
    tester,
  ) async {
    final home = _MockHomeCubit();
    final verification = _MockVerificationCubit();
    final admin = _MockAdminCubit();
    final seekerJobs = _MockSeekerJobsCubit();
    final savedJobs = _MockSavedJobsCubit();
    final unreadNotifications = _MockUnreadNotificationsCubit();
    final urgent = _MockUrgentListCubit();
    final urgentResponses = _MockUrgentResponsesCubit();
    final applications = _MockMyApplicationsCubit();
    final legalEntitlements = _MockLegalOwnerEntitlementsCubit();
    final auth = _MockAuthCubit();
    final plans = _MockPlansCubit();
    final jobList = _MockJobListCubit();
    when(() => jobList.state).thenReturn(
      JobListState(
        status: JobListStatus.loaded,
        items: [jobFixture(title: 'Owner Pharmacy Job')],
      ),
    );
    when(() => jobList.load()).thenAnswer((_) async {});
    when(() => jobList.load(refresh: true)).thenAnswer((_) async {});
    when(() => auth.state).thenReturn(
      const Authenticated(
        user: AuthUser(id: 'user', phone: '+201000000000'),
        roles: ['pharmacy_owner', 'pharmacist'],
        registrationStatus: RegistrationStatus.complete,
      ),
    );
    when(() => home.state).thenReturn(
      const HomeState(
        status: HomeStatus.loaded,
        profile: UserProfile(
          id: 'user',
          fullName: 'Owner',
          verificationStatus: 'verified',
        ),
        roles: ['pharmacy_owner', 'pharmacist'],
      ),
    );
    when(() => verification.state).thenReturn(VerificationStatusLoaded(null));
    when(() => admin.state).thenReturn(const AdminEntryState());
    when(() => seekerJobs.state).thenReturn(const SeekerJobSearchState());
    when(() => seekerJobs.load()).thenAnswer((_) async {});
    when(() => savedJobs.state).thenReturn(const SavedJobsState());
    when(() => unreadNotifications.state).thenReturn(0);
    when(() => urgent.state).thenReturn(const UrgentListState());
    when(() => urgent.load()).thenAnswer((_) async {});
    when(() => urgentResponses.state).thenReturn(const UrgentResponsesState());
    when(() => urgentResponses.load()).thenAnswer((_) async {});
    when(() => applications.state).thenReturn(const MyApplicationsState());
    when(() => applications.load()).thenAnswer((_) async {});
    when(() => applications.refreshEntitlements()).thenAnswer((_) async {});
    when(
      () => legalEntitlements.state,
    ).thenReturn(const LegalOwnerEntitlementsState());
    when(() => legalEntitlements.load()).thenAnswer((_) async {});
    when(() => plans.state).thenReturn(const PlansState());
    addTearDown(home.close);
    addTearDown(verification.close);
    addTearDown(admin.close);
    addTearDown(seekerJobs.close);
    addTearDown(savedJobs.close);
    addTearDown(unreadNotifications.close);
    addTearDown(urgent.close);
    sl.registerFactory<UrgentResponsesCubit>(() => urgentResponses);
    addTearDown(() async {
      if (sl.isRegistered<UrgentResponsesCubit>()) {
        await sl.unregister<UrgentResponsesCubit>();
      }
      await urgentResponses.close();
    });
    addTearDown(applications.close);
    addTearDown(legalEntitlements.close);
    addTearDown(auth.close);
    addTearDown(plans.close);
    addTearDown(jobList.close);

    final router = GoRouter(
      initialLocation: AppRoutes.home,
      routes: [
        GoRoute(
          path: AppRoutes.home,
          builder: (_, __) => MultiBlocProvider(
            providers: [
              BlocProvider<AuthCubit>.value(value: auth),
              BlocProvider<HomeCubit>.value(value: home),
              BlocProvider<VerificationStatusCubit>.value(value: verification),
              BlocProvider<AdminEntryCubit>.value(value: admin),
              BlocProvider<SeekerJobSearchCubit>.value(value: seekerJobs),
              BlocProvider<SavedJobsCubit>.value(value: savedJobs),
              BlocProvider<UnreadNotificationsCubit>.value(
                value: unreadNotifications,
              ),
              BlocProvider<UrgentListCubit>.value(value: urgent),
              BlocProvider<MyApplicationsCubit>.value(value: applications),
              BlocProvider<LegalOwnerEntitlementsCubit>.value(
                value: legalEntitlements,
              ),
              BlocProvider<PlansCubit>.value(value: plans),
              BlocProvider<JobListCubit>.value(value: jobList),
            ],
            child: const HomeScreen(),
          ),
        ),
        GoRoute(
          path: AppRoutes.jobs,
          builder: (_, __) => const Scaffold(body: Text('jobs destination')),
        ),
        GoRoute(
          path: AppRoutes.jobCreate,
          builder: (_, __) => const Scaffold(body: Text('create job destination')),
        ),
        GoRoute(
          path: AppRoutes.jobDetails,
          builder: (_, __) => const Scaffold(body: Text('job details destination')),
        ),
        GoRoute(
          path: AppRoutes.seekerJobs,
          builder: (_, __) => const Scaffold(body: Text('browse destination')),
        ),
        GoRoute(
          path: AppRoutes.savedJobs,
          builder: (_, __) =>
              const Scaffold(body: Text('saved jobs destination')),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: router,
        locale: const Locale('en'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('My jobs'), findsOneWidget);
    expect(find.text('Latest pharmacy jobs'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Saved jobs'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Saved jobs'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('saved jobs destination'), findsOneWidget);
    router.pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.scrollUntilVisible(
      find.text('My jobs'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('My jobs'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Create a job posting'), findsOneWidget);
    expect(find.text('Owner Pharmacy Job'), findsOneWidget);
    await tester.tap(find.text('Owner Pharmacy Job'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('job details destination'), findsOneWidget);
  });

  test('non-owner state does not enable the jobs entry point', () {
    const state = HomeState(roles: ['pharmacist']);
    expect(state.isPharmacyOwner, isFalse);
    expect(state.isPractitioner, isTrue);
  });

  test('owner-only state is not promoted to browse jobs', () {
    const state = HomeState(roles: ['pharmacy_owner']);
    expect(state.isPharmacyOwner, isTrue);
    expect(state.isPractitioner, isFalse);
  });
}
