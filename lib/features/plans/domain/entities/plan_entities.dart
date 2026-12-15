import 'package:equatable/equatable.dart';

final class PlanOption extends Equatable {
  const PlanOption({
    required this.code,
    required this.audience,
    required this.nameAr,
    required this.nameEn,
    required this.applicationsIncluded,
    required this.urgentIncluded,
    required this.proposalsIncluded,
    this.legalConsultationsIncluded = 0,
    required this.durationDays,
    required this.pricePiasters,
  });

  final String code;
  final String audience;
  final String nameAr;
  final String nameEn;
  final int applicationsIncluded;
  final int urgentIncluded;
  final int proposalsIncluded;
  final int legalConsultationsIncluded;
  final int durationDays;
  final int pricePiasters;

  @override
  List<Object?> get props => [
    code,
    audience,
    nameAr,
    nameEn,
    applicationsIncluded,
    urgentIncluded,
    proposalsIncluded,
    legalConsultationsIncluded,
    durationDays,
    pricePiasters,
  ];
}

final class ActivePlanSubscription extends Equatable {
  const ActivePlanSubscription({
    required this.id,
    required this.planCode,
    required this.audience,
    required this.nameAr,
    required this.nameEn,
    required this.applicationsLimit,
    required this.applicationsUsed,
    required this.urgentLimit,
    required this.urgentUsed,
    required this.proposalsLimit,
    required this.proposalsUsed,
    this.legalConsultationsLimit = 0,
    this.legalConsultationsUsed = 0,
    required this.startsAt,
    required this.endsAt,
  });

  final String id;
  final String planCode;
  final String audience;
  final String nameAr;
  final String nameEn;
  final int applicationsLimit;
  final int applicationsUsed;
  final int urgentLimit;
  final int urgentUsed;
  final int proposalsLimit;
  final int proposalsUsed;
  final int legalConsultationsLimit;
  final int legalConsultationsUsed;
  final DateTime startsAt;
  final DateTime endsAt;

  int get applicationsRemaining => applicationsLimit - applicationsUsed;
  int get urgentRemaining => urgentLimit - urgentUsed;
  int get proposalsRemaining => proposalsLimit - proposalsUsed;
  int get legalConsultationsRemaining =>
      legalConsultationsLimit - legalConsultationsUsed;

  @override
  List<Object?> get props => [
    id,
    planCode,
    audience,
    nameAr,
    nameEn,
    applicationsLimit,
    applicationsUsed,
    urgentLimit,
    urgentUsed,
    proposalsLimit,
    proposalsUsed,
    legalConsultationsLimit,
    legalConsultationsUsed,
    startsAt,
    endsAt,
  ];
}

final class PlanOverview extends Equatable {
  const PlanOverview({required this.available, required this.active});

  final List<PlanOption> available;
  final List<ActivePlanSubscription> active;

  @override
  List<Object?> get props => [available, active];
}

final class PlanPaymentInvoice extends Equatable {
  const PlanPaymentInvoice({
    required this.paymentUrl,
    required this.invoiceId,
    required this.orderId,
  });

  final String paymentUrl;
  final int invoiceId;
  final String orderId;

  @override
  List<Object?> get props => [paymentUrl, invoiceId, orderId];
}
