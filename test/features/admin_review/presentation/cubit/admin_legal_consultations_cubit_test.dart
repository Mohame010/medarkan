import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_legal_consultation.dart';
import 'package:medarkan/features/admin_review/domain/repositories/admin_legal_consultations_repository.dart';
import 'package:medarkan/features/admin_review/domain/usecases/admin_legal_consultations_use_case.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_legal_consultations_cubit.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_legal_consultations_state.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepo extends Mock implements AdminLegalConsultationsRepository {}

void main() {
  late _MockRepo repo;
  late AdminLegalConsultationsUseCase useCase;

  final sample = AdminLegalConsultation(
    id: '11111111-1111-4111-8111-111111111111',
    category: 'other',
    urgency: 'normal',
    title: 'استشارة قانونية',
    description: 'تفاصيل الاستشارة القانونية المطلوبة',
    status: 'open',
    ownerFullName: 'أحمد محمد',
    ownerContactPhone: '01012345678',
    governorateNameAr: 'القاهرة',
    governorateNameEn: 'Cairo',
    proposalsCount: 1,
    createdAtRaw: '2026-12-14T12:00:00Z',
    createdAt: DateTime.utc(2026, 12, 14, 12),
  );

  setUp(() {
    repo = _MockRepo();
    useCase = AdminLegalConsultationsUseCase(repo);
  });

  blocTest<AdminLegalConsultationsCubit, AdminLegalConsultationsState>(
    'load emits loading then loaded with items',
    build: () {
      when(
        () => repo.listRequests(
          status: any(named: 'status'),
          limit: any(named: 'limit'),
          afterCreatedAt: any(named: 'afterCreatedAt'),
          afterId: any(named: 'afterId'),
        ),
      ).thenAnswer((_) async => ApiResult.success([sample]));
      return AdminLegalConsultationsCubit(useCase);
    },
    act: (cubit) => cubit.load(),
    expect: () => [
      const AdminLegalConsultationsState(status: AdminLegalLoad.loading),
      AdminLegalConsultationsState(
        status: AdminLegalLoad.loaded,
        items: [sample],
      ),
    ],
  );

  blocTest<AdminLegalConsultationsCubit, AdminLegalConsultationsState>(
    'accept emits accepted action and reloads',
    build: () {
      when(
        () => repo.acceptRequest(sample.id),
      ).thenAnswer((_) async => const ApiResult.success(null));
      when(
        () => repo.listRequests(
          status: any(named: 'status'),
          limit: any(named: 'limit'),
          afterCreatedAt: any(named: 'afterCreatedAt'),
          afterId: any(named: 'afterId'),
        ),
      ).thenAnswer((_) async => ApiResult.success([sample]));
      return AdminLegalConsultationsCubit(useCase);
    },
    act: (cubit) => cubit.accept(sample.id),
    expect: () => [
      AdminLegalConsultationsState(actingId: sample.id),
      const AdminLegalConsultationsState(action: 'accepted'),
      const AdminLegalConsultationsState(status: AdminLegalLoad.loading),
      AdminLegalConsultationsState(
        status: AdminLegalLoad.loaded,
        items: [sample],
      ),
    ],
  );

  blocTest<AdminLegalConsultationsCubit, AdminLegalConsultationsState>(
    'complete emits errorCode when repository fails',
    build: () {
      when(() => repo.completeRequest(sample.id)).thenAnswer(
        (_) async => const ApiResult.failure(
          ServerFailure(code: 'invalid_state', message: 'invalid_state'),
        ),
      );
      return AdminLegalConsultationsCubit(useCase);
    },
    act: (cubit) => cubit.complete(sample.id),
    expect: () => [
      AdminLegalConsultationsState(actingId: sample.id),
      const AdminLegalConsultationsState(errorCode: 'invalid_state'),
    ],
  );
}
