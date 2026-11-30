import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/features/plans/data/models/plan_models.dart';

void main() {
  test('maps plan and active subscription quota snapshots', () {
    final plan = PlanModels.option(const {
      'code': 'pro_month',
      'audience': 'practitioner',
      'name_ar': 'الباقة الاحترافية',
      'name_en': 'Pro plan',
      'applications_included': 50,
      'urgent_included': 0,
      'proposals_included': 0,
      'duration_days': 30,
      'price_piasters': 12900,
    });
    final subscription = PlanModels.subscription(const {
      'subscription_id': '10000000-0000-4000-8000-000000000001',
      'plan_code': 'pro_month',
      'audience': 'practitioner',
      'name_ar': 'الباقة الاحترافية',
      'name_en': 'Pro plan',
      'applications_limit': 50,
      'applications_used': 12,
      'urgent_limit': 0,
      'urgent_used': 0,
      'proposals_limit': 0,
      'proposals_used': 0,
      'starts_at': '2026-11-10T00:00:00Z',
      'ends_at': '2026-12-10T00:00:00Z',
    });

    expect(plan.pricePiasters, 12900);
    expect(subscription.applicationsRemaining, 38);
    expect(subscription.endsAt, DateTime.utc(2026, 12, 10));
  });
}
