import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/l10n/generated/app_localizations.dart';
import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/di/injection_container.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_queue_item.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_pharmacy_queue_item.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_review_kind_descriptor.dart';
import 'package:medarkan/features/admin_review/domain/usecases/list_admin_pharmacy_queue_use_case.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_pharmacy_queue_cubit.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_queue_cubit.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_queue_state.dart';
import 'package:medarkan/features/admin_review/presentation/screens/admin_queue_screen.dart';
import 'package:mocktail/mocktail.dart';

class MockPractitionerQueueCubit extends MockCubit<AdminQueueState>
    implements AdminQueueCubit {}

class MockListPharmacyQueue extends Mock
    implements ListAdminPharmacyQueueUseCase {}

AdminPharmacyQueueItem item(int index) => AdminPharmacyQueueItem(
  requestId: '00000000-0000-4000-8000-${index.toString().padLeft(12, '0')}',
  applicantRelation: 'manager',
  applicantIdType: 'national_id',
  submittedAt: DateTime.utc(2026, 10, 16).add(Duration(minutes: index)),
  pharmacyName: 'Persistent pharmacy $index',
  claimedByMe: false,
  claimedByOther: false,
  duplicateClaimsCount: 0,
  licenseAlreadyVerified: false,
);

void main() {
  testWidgets('tab switching keeps pharmacy state and loads it only once', (
    tester,
  ) async {
    final practitioner = MockPractitionerQueueCubit();
    final listQueue = MockListPharmacyQueue();
    final firstPage = List.generate(AdminPharmacyQueueCubit.pageSize, item);
    final loadMoreResult = Completer<ApiResult<List<AdminPharmacyQueueItem>>>();
    when(
      () => listQueue(limit: AdminPharmacyQueueCubit.pageSize),
    ).thenAnswer((_) async => ApiResult.success(firstPage));
    when(
      () => listQueue(
        limit: AdminPharmacyQueueCubit.pageSize,
        afterSubmittedAt: firstPage.last.submittedAt,
        afterId: firstPage.last.requestId,
      ),
    ).thenAnswer((_) => loadMoreResult.future);
    final pharmacy = AdminPharmacyQueueCubit(listQueue: listQueue);
    addTearDown(pharmacy.close);
    whenListen(
      practitioner,
      const Stream<AdminQueueState>.empty(),
      initialState: const AdminQueueState(
        phase: AdminQueuePhase.loaded,
        hasMore: false,
      ),
    );
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<AdminQueueCubit>.value(value: practitioner),
          BlocProvider<AdminPharmacyQueueCubit>.value(value: pharmacy),
        ],
        child: MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const AdminQueueScreen(),
        ),
      ),
    );
    await tester.tap(find.text('Pharmacies'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Persistent pharmacy 0'), findsOneWidget);

    final firstLoadMore = pharmacy.loadMore();

    await tester.tap(find.text('Practitioners'));
    await tester.pump();
    await tester.tap(find.text('Pharmacies'));
    await tester.pump();
    final duplicateLoadMore = pharmacy.loadMore();
    loadMoreResult.complete(const ApiResult.success([]));
    await Future.wait([firstLoadMore, duplicateLoadMore]);

    expect(find.text('Persistent pharmacy 0'), findsOneWidget);
    verify(
      () => listQueue(
        limit: AdminPharmacyQueueCubit.pageSize,
        afterSubmittedAt: firstPage.last.submittedAt,
        afterId: firstPage.last.requestId,
      ),
    ).called(1);
  });

  testWidgets('consultants tab loads and displays consultant requests', (
    tester,
  ) async {
    final practitioner = MockPractitionerQueueCubit();
    final consultant = MockPractitionerQueueCubit();
    final listPharmacies = MockListPharmacyQueue();
    final pharmacy = AdminPharmacyQueueCubit(listQueue: listPharmacies);
    addTearDown(pharmacy.close);

    whenListen(
      practitioner,
      const Stream<AdminQueueState>.empty(),
      initialState: const AdminQueueState(
        phase: AdminQueuePhase.loaded,
        hasMore: false,
      ),
    );
    when(() => consultant.load()).thenAnswer((_) async {});
    when(() => consultant.close()).thenAnswer((_) async {});
    whenListen(
      consultant,
      const Stream<AdminQueueState>.empty(),
      initialState: AdminQueueState(
        phase: AdminQueuePhase.loaded,
        hasMore: false,
        items: [
          AdminQueueItem(
            requestId: '550e8400-e29b-41d4-a716-446655440000',
            kind: 'legal_consultant',
            documentType: 'consultant_bar',
            submittedAt: DateTime.utc(2026, 11, 17),
            submittedFullName: 'Consultant Verification Request',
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

    if (sl.isRegistered<AdminQueueCubit>()) {
      await sl.unregister<AdminQueueCubit>();
    }
    sl.registerFactoryParam<AdminQueueCubit, AdminReviewKind, void>((kind, _) {
      expect(kind, AdminReviewKind.consultant);
      return consultant;
    });
    addTearDown(() async {
      if (sl.isRegistered<AdminQueueCubit>()) {
        await sl.unregister<AdminQueueCubit>();
      }
    });

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<AdminQueueCubit>.value(value: practitioner),
          BlocProvider<AdminPharmacyQueueCubit>.value(value: pharmacy),
        ],
        child: MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const AdminQueueScreen(),
        ),
      ),
    );

    await tester.tap(find.text('Legal consultants'));
    await tester.pump();

    expect(find.text('Consultant Verification Request'), findsOneWidget);
    await tester.tap(find.text('Practitioners'));
    await tester.pump();
    await tester.tap(find.text('Legal consultants'));
    await tester.pump();
    expect(find.text('Consultant Verification Request'), findsOneWidget);
    verify(() => consultant.load()).called(1);
  });
}
