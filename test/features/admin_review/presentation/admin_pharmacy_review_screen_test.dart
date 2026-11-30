import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medarkan/core/l10n/generated/app_localizations.dart';
import 'package:medarkan/core/router/app_routes.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_pharmacy_claim.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_pharmacy_queue_item.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_pharmacy_queue_cubit.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_pharmacy_queue_state.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_pharmacy_review_cubit.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_pharmacy_review_state.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_review_state.dart';
import 'package:medarkan/features/admin_review/presentation/screens/admin_pharmacy_review_screen.dart';
import 'package:medarkan/features/admin_review/presentation/utils/admin_evidence_holder.dart';
import 'package:medarkan/features/admin_review/presentation/widgets/admin_pharmacy_ready_review.dart';
import 'package:mocktail/mocktail.dart';

class MockPharmacyReviewCubit extends MockCubit<AdminPharmacyReviewState>
    implements AdminPharmacyReviewCubit {}

class MockPharmacyQueueCubit extends MockCubit<AdminPharmacyQueueState>
    implements AdminPharmacyQueueCubit {}

const requestId = '550e8400-e29b-41d4-a716-446655440000';
final claim = AdminPharmacyClaim(
  requestId: requestId,
  userId: '650e8400-e29b-41d4-a716-446655440000',
  applicantRelation: 'manager',
  applicantIdType: 'national_id',
  submittedAt: DateTime.utc(2026, 10, 16),
  pharmacyName: 'Test pharmacy',
  licenseHolderName: 'Test holder',
  managerName: 'Test manager',
  licenseNumber: '12345',
  governorateId: 1,
  governorateNameAr: null,
  governorateNameEn: null,
  address: 'Test pharmacy address',
  applicantFullName: 'Test applicant',
  challengeCode: 'ABC123',
  uploadBatchId: '750e8400-e29b-41d4-a716-446655440000',
);

Widget localizedApp(
  Widget child, {
  Locale locale = const Locale('en'),
  TextScaler scaler = TextScaler.noScaling,
  EdgeInsets viewInsets = EdgeInsets.zero,
}) => MaterialApp(
  locale: locale,
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  builder: (context, widget) => MediaQuery(
    data: MediaQuery.of(
      context,
    ).copyWith(textScaler: scaler, viewInsets: viewInsets),
    child: widget!,
  ),
  home: child,
);

void main() {
  late MockPharmacyReviewCubit review;
  late MockPharmacyQueueCubit queue;
  late AdminPharmacyReviewState ready;

  setUp(() {
    review = MockPharmacyReviewCubit();
    queue = MockPharmacyQueueCubit();
    ready = AdminPharmacyReviewState(
      phase: AdminReviewPhase.ready,
      claim: claim,
      remaining: const Duration(minutes: 10),
      checks: const [true, true, true, true, true],
    );
    whenListen(
      review,
      const Stream<AdminPharmacyReviewState>.empty(),
      initialState: ready,
    );
    when(() => review.evidence).thenReturn(AdminEvidenceHolder());
    when(() => review.requestId).thenReturn(requestId);
    when(() => review.release()).thenAnswer((_) async {});
    when(() => queue.refresh()).thenAnswer((_) async {});
    when(() => queue.loadIfNeeded()).thenAnswer((_) async {});
    when(() => queue.findItem(any())).thenAnswer(
      (invocation) async =>
          queue.state.itemById(invocation.positionalArguments.single as String),
    );
  });

  testWidgets('ready layout survives required phone configurations', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final locale in const [Locale('en'), Locale('ar')]) {
      await tester.pumpWidget(
        BlocProvider<AdminPharmacyReviewCubit>.value(
          value: review,
          child: localizedApp(
            AdminPharmacyReadyReview(
              state: ready,
              onLeave: () {},
              onDecision: (_) {},
            ),
            locale: locale,
            scaler: const TextScaler.linear(2),
            viewInsets: const EdgeInsets.only(bottom: 240),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
    }

    tester.view.physicalSize = const Size(1000, 800);
    await tester.pumpWidget(
      BlocProvider<AdminPharmacyReviewCubit>.value(
        value: review,
        child: localizedApp(
          AdminPharmacyReadyReview(
            state: ready,
            onLeave: () {},
            onDecision: (_) {},
          ),
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('leaving without a decision releases and refreshes silently', (
    tester,
  ) async {
    final router = GoRouter(
      initialLocation: AppRoutes.adminPharmacyReviewLocation(requestId),
      routes: [
        GoRoute(
          path: AppRoutes.adminQueue,
          builder: (_, __) => const Scaffold(body: Text('queue target')),
        ),
        GoRoute(
          path: AppRoutes.adminPharmacyReview,
          builder: (_, __) => MultiBlocProvider(
            providers: [
              BlocProvider<AdminPharmacyQueueCubit>.value(value: queue),
              BlocProvider<AdminPharmacyReviewCubit>.value(value: review),
            ],
            child: const AdminPharmacyReviewScreen(),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: router,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButtonIcon));
    await tester.pumpAndSettle();

    verify(() => review.release()).called(1);
    verify(() => queue.refresh()).called(1);
    expect(find.text('queue target'), findsOneWidget);
  });

  testWidgets('duplicate indicators add a warning before approval', (
    tester,
  ) async {
    final queueState = AdminPharmacyQueueState(
      phase: AdminPharmacyQueuePhase.loaded,
      items: [
        AdminPharmacyQueueItem(
          requestId: requestId,
          applicantRelation: 'manager',
          applicantIdType: 'national_id',
          submittedAt: DateTime.utc(2026, 10, 16),
          pharmacyName: 'Test pharmacy',
          claimedByMe: true,
          claimedByOther: false,
          duplicateClaimsCount: 2,
          licenseAlreadyVerified: true,
        ),
      ],
    );
    whenListen(
      queue,
      const Stream<AdminPharmacyQueueState>.empty(),
      initialState: queueState,
    );
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<AdminPharmacyQueueCubit>.value(value: queue),
          BlocProvider<AdminPharmacyReviewCubit>.value(value: review),
        ],
        child: localizedApp(const AdminPharmacyReviewScreen()),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('Approve'));
    await tester.pumpAndSettle();

    expect(find.text('Review duplicate-license warning'), findsOneWidget);
    expect(find.textContaining('already has this license'), findsOneWidget);
  });
}
