import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medarkan/core/l10n/generated/app_localizations.dart';
import 'package:medarkan/core/router/app_routes.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_queue_item.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_queue_cubit.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_queue_state.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_review_cubit.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_review_state.dart';
import 'package:medarkan/features/admin_review/presentation/screens/admin_queue_screen.dart';
import 'package:medarkan/features/admin_review/presentation/screens/admin_review_screen.dart';
import 'package:medarkan/features/admin_review/presentation/widgets/admin_practitioner_queue_view.dart';
import 'package:mocktail/mocktail.dart';

class MockAdminQueueCubit extends MockCubit<AdminQueueState>
    implements AdminQueueCubit {}

class MockAdminReviewCubit extends MockCubit<AdminReviewState>
    implements AdminReviewCubit {}

const requestId = '550e8400-e29b-41d4-a716-446655440000';

Widget testApp(
  GoRouter router, {
  Locale locale = const Locale('en'),
  TextScaler textScaler = TextScaler.noScaling,
}) => MaterialApp.router(
  routerConfig: router,
  locale: locale,
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(textScaler: textScaler),
    child: child!,
  ),
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
);

void main() {
  testWidgets('tapping a queue row opens the review route', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final cubit = MockAdminQueueCubit();
    final state = AdminQueueState(
      phase: AdminQueuePhase.loaded,
      hasMore: false,
      items: [
        AdminQueueItem(
          requestId: requestId,
          kind: 'pharmacist',
          documentType: 'syndicate_card',
          submittedAt: DateTime.now(),
          submittedFullName: 'Test Reviewer Target',
          registrationNumber: '12345',
          branchNameAr: 'القاهرة',
          branchNameEn: 'Cairo',
          claimedExpiryDate: DateTime(2027),
          claimedByMe: false,
          claimedByOther: false,
          duplicateClaimsCount: 0,
          numberAlreadyVerified: false,
        ),
      ],
    );
    whenListen(
      cubit,
      const Stream<AdminQueueState>.empty(),
      initialState: state,
    );
    final router = GoRouter(
      initialLocation: AppRoutes.adminQueue,
      routes: [
        GoRoute(
          path: AppRoutes.adminQueue,
          builder: (_, __) => BlocProvider<AdminQueueCubit>.value(
            value: cubit,
            child: const AdminQueueScreen(),
          ),
        ),
        GoRoute(
          path: AppRoutes.adminReview,
          builder: (_, __) => const Scaffold(body: Text('review target')),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      testApp(
        router,
        locale: const Locale('ar'),
        textScaler: const TextScaler.linear(2),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Test Reviewer Target'));
    await tester.pumpAndSettle();

    expect(find.text('review target'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('failed claim shows a localized message and returns to queue', (
    tester,
  ) async {
    final cubit = MockAdminReviewCubit();
    whenListen(
      cubit,
      Stream<AdminReviewState>.fromIterable(const [
        AdminReviewState(
          phase: AdminReviewPhase.conflict,
          errorCode: 'already_claimed',
        ),
      ]),
      initialState: const AdminReviewState(),
    );
    when(() => cubit.release()).thenAnswer((_) async {});
    final router = GoRouter(
      initialLocation: AppRoutes.adminReviewLocation(requestId),
      routes: [
        GoRoute(
          path: AppRoutes.adminQueue,
          builder: (_, __) => const Scaffold(body: Text('queue target')),
        ),
        GoRoute(
          path: AppRoutes.adminReview,
          builder: (_, __) => BlocProvider<AdminReviewCubit>.value(
            value: cubit,
            child: const AdminReviewScreen(),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(testApp(router));
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.text('queue target'), findsOneWidget);
    expect(
      find.text('This request is being reviewed by another admin.'),
      findsOneWidget,
    );
  });

  testWidgets('consultant queue row opens the consultant review route', (
    tester,
  ) async {
    final cubit = MockAdminQueueCubit();
    whenListen(
      cubit,
      const Stream<AdminQueueState>.empty(),
      initialState: AdminQueueState(
        phase: AdminQueuePhase.loaded,
        hasMore: false,
        items: [
          AdminQueueItem(
            requestId: requestId,
            kind: 'legal_consultant',
            documentType: 'consultant_bar',
            submittedAt: DateTime.utc(2026, 11, 17),
            submittedFullName: 'Legal Consultant Request',
            registrationNumber: 'BAR-123',
            branchNameAr: 'القاهرة',
            branchNameEn: 'Cairo',
            claimedExpiryDate: DateTime.utc(2026, 12, 31),
            claimedByMe: false,
            claimedByOther: false,
            duplicateClaimsCount: 0,
            numberAlreadyVerified: false,
          ),
        ],
      ),
    );
    final router = GoRouter(
      initialLocation: AppRoutes.adminQueue,
      routes: [
        GoRoute(
          path: AppRoutes.adminQueue,
          builder: (_, __) => AdminPractitionerQueueView(cubit: cubit),
        ),
        GoRoute(
          path: AppRoutes.adminConsultantReview,
          builder: (_, __) =>
              const Scaffold(body: Text('consultant review target')),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(testApp(router));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Legal Consultant Request'));
    await tester.pumpAndSettle();

    expect(find.text('consultant review target'), findsOneWidget);
  });
}
