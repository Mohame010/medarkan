import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/features/plans/domain/entities/plan_entities.dart';
import 'package:medarkan/features/plans/domain/usecases/plans_use_case.dart';
import 'package:medarkan/features/plans/presentation/cubit/plans_cubit.dart';
import 'package:mocktail/mocktail.dart';

class _MockPlans extends Mock implements PlansUseCase {}

void main() {
  late _MockPlans plans;

  setUp(() => plans = _MockPlans());

  test('loads the role-aware plan overview', () async {
    when(() => plans.overview()).thenAnswer(
      (_) async =>
          const ApiResult.success(PlanOverview(available: [_plan], active: [])),
    );
    final cubit = PlansCubit(plans);

    await cubit.load();

    expect(cubit.state.status, PlansStatus.ready);
    expect(cubit.state.overview?.available, const [_plan]);
    await cubit.close();
  });

  test('clears purchase progress and exposes a safe failure code', () async {
    when(() => plans.createPayment(_plan.code)).thenAnswer(
      (_) async => const ApiResult.failure(
        ServerFailure(message: 'failed', code: 'payment_failed'),
      ),
    );
    final cubit = PlansCubit(plans);

    final invoice = await cubit.startPayment(_plan.code);

    expect(invoice, isNull);
    expect(cubit.state.purchasingPlanCode, isNull);
    expect(cubit.state.errorCode, 'payment_failed');
    await cubit.close();
  });
}

const _plan = PlanOption(
  code: 'pro_month',
  audience: 'practitioner',
  nameAr: 'الباقة الاحترافية',
  nameEn: 'Pro plan',
  applicationsIncluded: 50,
  urgentIncluded: 0,
  proposalsIncluded: 0,
  durationDays: 30,
  pricePiasters: 12900,
);
