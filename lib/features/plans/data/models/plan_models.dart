import 'package:medarkan/features/plans/domain/entities/plan_entities.dart';

abstract final class PlanModels {
  static PlanOption option(Map<String, dynamic> row) => PlanOption(
    code: row['code'] as String,
    audience: row['audience'] as String,
    nameAr: row['name_ar'] as String,
    nameEn: row['name_en'] as String,
    applicationsIncluded: (row['applications_included'] as num).toInt(),
    urgentIncluded: (row['urgent_included'] as num).toInt(),
    proposalsIncluded: (row['proposals_included'] as num).toInt(),
    legalConsultationsIncluded:
        (row['legal_consultations_included'] as num?)?.toInt() ?? 0,
    durationDays: (row['duration_days'] as num).toInt(),
    pricePiasters: (row['price_piasters'] as num).toInt(),
  );

  static ActivePlanSubscription subscription(Map<String, dynamic> row) =>
      ActivePlanSubscription(
        id: row['subscription_id'] as String,
        planCode: row['plan_code'] as String,
        audience: row['audience'] as String,
        nameAr: row['name_ar'] as String,
        nameEn: row['name_en'] as String,
        applicationsLimit: (row['applications_limit'] as num).toInt(),
        applicationsUsed: (row['applications_used'] as num).toInt(),
        urgentLimit: (row['urgent_limit'] as num).toInt(),
        urgentUsed: (row['urgent_used'] as num).toInt(),
        proposalsLimit: (row['proposals_limit'] as num).toInt(),
        proposalsUsed: (row['proposals_used'] as num).toInt(),
        legalConsultationsLimit:
            (row['legal_consultations_limit'] as num?)?.toInt() ?? 0,
        legalConsultationsUsed:
            (row['legal_consultations_used'] as num?)?.toInt() ?? 0,
        startsAt: DateTime.parse(row['starts_at'] as String),
        endsAt: DateTime.parse(row['ends_at'] as String),
      );

  static PlanPaymentInvoice invoice(Map<String, dynamic> row) =>
      PlanPaymentInvoice(
        paymentUrl: row['payment_url'] as String,
        invoiceId: (row['invoice_id'] as num).toInt(),
        orderId: row['order_id'] as String,
      );
}
