import 'package:equatable/equatable.dart';

final class UrgentRequest extends Equatable {
  const UrgentRequest({
    required this.id,
    required this.pharmacyName,
    required this.area,
    required this.startsAt,
    required this.durationHours,
    required this.feePiasters,
    required this.status,
    required this.paymentStatus,
    required this.createdAtRaw,
    this.expiresAt,
    this.paymentReference,
    this.pricePiasters = 0,
    this.responseCount = 0,
    this.responded = false,
    this.distanceKm,
  });

  final String id;
  final String pharmacyName;
  final String area;
  final DateTime startsAt;
  final int durationHours;
  final int feePiasters;
  final String status;
  final String paymentStatus;
  final DateTime? expiresAt;
  final String? paymentReference;
  final int pricePiasters;
  final int responseCount;
  final bool responded;
  final double? distanceKm;
  final String createdAtRaw;

  bool get isSuccessful => status == 'matched' || status == 'completed';
  bool get isHistoryRecord => status == 'completed';

  bool get requiresOnlinePayment =>
      status == 'awaiting_payment' &&
      paymentStatus == 'awaiting' &&
      // Online Fawaterak requests intentionally have no manual payment
      // reference. Keep the resume-payment action available if an older RPC
      // response omits price_piasters and the model falls back to zero.
      (pricePiasters > 0 || paymentReference == null);

  bool canMarkOutcome(DateTime now) =>
      status == 'matched' && !startsAt.isAfter(now);

  @override
  List<Object?> get props => [
    id,
    pharmacyName,
    area,
    startsAt,
    durationHours,
    feePiasters,
    status,
    paymentStatus,
    expiresAt,
    paymentReference,
    pricePiasters,
    responseCount,
    responded,
    distanceKm,
    createdAtRaw,
  ];
}

final class UrgentCursor extends Equatable {
  const UrgentCursor(this.createdAtRaw, this.id);
  final String createdAtRaw;
  final String id;
  @override
  List<Object?> get props => [createdAtRaw, id];
}

final class UrgentPage extends Equatable {
  const UrgentPage(this.items, this.nextCursor);
  final List<UrgentRequest> items;
  final UrgentCursor? nextCursor;
  @override
  List<Object?> get props => [items, nextCursor];
}

final class UrgentEntitlements extends Equatable {
  const UrgentEntitlements({
    required this.planCode,
    required this.planNameAr,
    required this.planNameEn,
    required this.includedRemaining,
    required this.nextPricePiasters,
    required this.canRequest,
    required this.contactPhoneRequired,
    this.reason,
    this.endsAt,
  });
  final String planCode;
  final String planNameAr;
  final String planNameEn;
  final int includedRemaining;
  final int nextPricePiasters;
  final bool canRequest;
  final bool contactPhoneRequired;
  final String? reason;
  final DateTime? endsAt;
  @override
  List<Object?> get props => [
    planCode,
    planNameAr,
    planNameEn,
    includedRemaining,
    nextPricePiasters,
    canRequest,
    contactPhoneRequired,
    reason,
    endsAt,
  ];
}

final class UrgentOverview extends Equatable {
  const UrgentOverview({
    required this.nextPricePiasters,
    required this.usesCredit,
    required this.eligibleCount,
    required this.instructionsAr,
    required this.instructionsEn,
    this.averageFirstResponseMinutes,
  });
  final int nextPricePiasters;
  final bool usesCredit;
  final int eligibleCount;
  final double? averageFirstResponseMinutes;
  final String instructionsAr;
  final String instructionsEn;
  @override
  List<Object?> get props => [
    nextPricePiasters,
    usesCredit,
    eligibleCount,
    averageFirstResponseMinutes,
    instructionsAr,
    instructionsEn,
  ];
}

final class UrgentCreation extends Equatable {
  const UrgentCreation({
    required this.requestId,
    required this.status,
    required this.paymentStatus,
    required this.pricePiasters,
    this.paymentReference,
  });
  final String requestId;
  final String status;
  final String paymentStatus;
  final String? paymentReference;
  final int pricePiasters;

  bool get requiresOnlinePayment =>
      status == 'awaiting_payment' &&
      paymentStatus == 'awaiting' &&
      pricePiasters > 0;

  bool get isLive => status == 'live';

  @override
  List<Object?> get props => [
    requestId,
    status,
    paymentStatus,
    paymentReference,
    pricePiasters,
  ];
}

final class FawaterakInvoice extends Equatable {
  const FawaterakInvoice({
    required this.paymentUrl,
    required this.invoiceId,
    required this.invoiceKey,
    required this.orderId,
  });

  final String paymentUrl;
  final int invoiceId;
  final String invoiceKey;
  final String orderId;

  @override
  List<Object?> get props => [paymentUrl, invoiceId, invoiceKey, orderId];
}

final class UrgentPaymentStatus extends Equatable {
  const UrgentPaymentStatus({
    required this.requestId,
    required this.status,
    required this.paymentStatus,
    required this.paymentMethod,
    this.paymentReference,
    this.pricePiasters = 0,
    this.fawaterakInvoiceId,
  });

  final String requestId;
  final String status;
  final String paymentStatus;
  final String paymentMethod;
  final String? paymentReference;
  final int pricePiasters;
  final int? fawaterakInvoiceId;

  bool get isPaid => paymentStatus == 'paid' || status == 'live';

  @override
  List<Object?> get props => [
    requestId,
    status,
    paymentStatus,
    paymentMethod,
    paymentReference,
    pricePiasters,
    fawaterakInvoiceId,
  ];
}

final class UrgentOwnerResponse extends Equatable {
  const UrgentOwnerResponse({
    required this.id,
    required this.status,
    required this.etaMinutes,
    required this.fullName,
    required this.graduationYear,
    required this.createdAt,
  });
  final String id;
  final String status;
  final int etaMinutes;
  final String fullName;
  final int graduationYear;
  final DateTime createdAt;
  @override
  List<Object?> get props => [
    id,
    status,
    etaMinutes,
    fullName,
    graduationYear,
    createdAt,
  ];
}

final class UrgentPaymentItem extends Equatable {
  const UrgentPaymentItem({
    required this.requestId,
    required this.pharmacyName,
    required this.ownerName,
    required this.pricePiasters,
    required this.reference,
    required this.createdAt,
  });
  final String requestId;
  final String pharmacyName;
  final String ownerName;
  final int pricePiasters;
  final String reference;
  final DateTime createdAt;
  @override
  List<Object?> get props => [
    requestId,
    pharmacyName,
    ownerName,
    pricePiasters,
    reference,
    createdAt,
  ];
}

final class UrgentMyResponse extends Equatable {
  const UrgentMyResponse({
    required this.id,
    required this.requestId,
    required this.status,
    required this.etaMinutes,
    required this.pharmacyName,
    required this.area,
    required this.startsAt,
    required this.feePiasters,
    required this.createdAtRaw,
  });
  final String id;
  final String requestId;
  final String status;
  final int etaMinutes;
  final String pharmacyName;
  final String area;
  final DateTime startsAt;
  final int feePiasters;
  final String createdAtRaw;
  bool get isChosen => status == 'chosen';
  @override
  List<Object?> get props => [
    id,
    requestId,
    status,
    etaMinutes,
    pharmacyName,
    area,
    startsAt,
    feePiasters,
    createdAtRaw,
  ];
}
