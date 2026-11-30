import 'package:medarkan/features/urgent/domain/entities/urgent_entities.dart';

abstract final class UrgentModels {
  static Map<String, dynamic> requestToJson(UrgentRequest value) => {
    'id': value.id,
    'pharmacy_name': value.pharmacyName,
    'area': value.area,
    'starts_at': value.startsAt.toIso8601String(),
    'duration_hours': value.durationHours,
    'fee_piasters': value.feePiasters,
    'status': value.status,
    'payment_status': value.paymentStatus,
    'expires_at': value.expiresAt?.toIso8601String(),
    'payment_reference': value.paymentReference,
    'price_piasters': value.pricePiasters,
    'response_count': value.responseCount,
    'i_responded': value.responded,
    'distance_km': value.distanceKm,
    'created_at': value.createdAtRaw,
  };

  static UrgentRequest request(Map<String, dynamic> row) {
    final created = (row['created_at'] ?? row['starts_at']) as String;
    return UrgentRequest(
      id: (row['request_id'] ?? row['id']) as String,
      pharmacyName: (row['pharmacy_name'] ?? '') as String,
      area: row['area'] as String,
      startsAt: DateTime.parse(row['starts_at'] as String),
      durationHours: (row['duration_hours'] as num).toInt(),
      feePiasters: (row['fee_piasters'] as num).toInt(),
      status: (row['status'] ?? 'live') as String,
      paymentStatus: (row['payment_status'] ?? 'not_required') as String,
      expiresAt: _date(row['expires_at']),
      paymentReference: row['payment_reference'] as String?,
      pricePiasters: (row['price_piasters'] as num?)?.toInt() ?? 0,
      responseCount: (row['response_count'] as num?)?.toInt() ?? 0,
      responded: row['i_responded'] as bool? ?? false,
      distanceKm: (row['distance_km'] as num?)?.toDouble(),
      createdAtRaw: created,
    );
  }

  static UrgentEntitlements entitlements(Map<String, dynamic> row) =>
      UrgentEntitlements(
        planCode: row['plan_code'] as String,
        planNameAr: row['plan_name_ar'] as String,
        planNameEn: row['plan_name_en'] as String,
        includedRemaining: (row['included_remaining'] as num).toInt(),
        nextPricePiasters: (row['next_price_piasters'] as num).toInt(),
        canRequest: row['can_request'] as bool,
        contactPhoneRequired: row['contact_phone_required'] as bool? ?? false,
        reason: row['reason'] as String?,
        endsAt: _date(row['subscription_ends_at']),
      );

  static UrgentOverview overview(Map<String, dynamic> row) => UrgentOverview(
    nextPricePiasters: (row['next_price_piasters'] as num).toInt(),
    usesCredit: row['uses_credit'] as bool,
    eligibleCount: (row['eligible_pharmacists_count'] as num).toInt(),
    averageFirstResponseMinutes: (row['avg_first_response_minutes'] as num?)
        ?.toDouble(),
    instructionsAr: row['manual_payment_instructions_ar'] as String,
    instructionsEn: row['manual_payment_instructions_en'] as String,
  );

  static UrgentCreation creation(Map<String, dynamic> row) => UrgentCreation(
    requestId: row['request_id'] as String,
    status: row['status'] as String,
    paymentStatus: row['payment_status'] as String,
    paymentReference: row['payment_reference'] as String?,
    pricePiasters: (row['price_piasters'] as num).toInt(),
  );

  static UrgentOwnerResponse response(Map<String, dynamic> row) =>
      UrgentOwnerResponse(
        id: row['response_id'] as String,
        status: row['status'] as String,
        etaMinutes: (row['eta_minutes'] as num).toInt(),
        fullName: row['full_name'] as String,
        graduationYear: (row['graduation_year'] as num).toInt(),
        createdAt: DateTime.parse(row['created_at'] as String),
      );

  static UrgentPaymentItem payment(Map<String, dynamic> row) =>
      UrgentPaymentItem(
        requestId: row['request_id'] as String,
        pharmacyName: row['pharmacy_name'] as String,
        ownerName: row['owner_full_name'] as String,
        pricePiasters: (row['price_piasters'] as num).toInt(),
        reference: row['payment_reference'] as String? ?? '',
        createdAt: DateTime.parse(row['created_at'] as String),
      );

  static UrgentMyResponse myResponse(Map<String, dynamic> row) =>
      UrgentMyResponse(
        id: row['response_id'] as String,
        requestId: row['request_id'] as String,
        status: row['status'] as String,
        etaMinutes: (row['eta_minutes'] as num).toInt(),
        pharmacyName: row['pharmacy_name'] as String,
        area: row['area'] as String,
        startsAt: DateTime.parse(row['starts_at'] as String),
        feePiasters: (row['fee_piasters'] as num).toInt(),
        createdAtRaw: row['created_at'] as String,
      );

  static FawaterakInvoice fawaterakInvoice(Map<String, dynamic> json) =>
      FawaterakInvoice(
        paymentUrl: json['payment_url'] as String,
        invoiceId: (json['invoice_id'] as num).toInt(),
        invoiceKey: json['invoice_key']?.toString() ?? '',
        orderId: (json['order_id'] ?? json['request_id'] ?? '') as String,
      );

  static UrgentPaymentStatus paymentStatus(Map<String, dynamic> row) =>
      UrgentPaymentStatus(
        requestId: (row['request_id'] ?? row['id']) as String,
        status: (row['status'] ?? 'awaiting_payment') as String,
        paymentStatus: (row['payment_status'] ?? 'awaiting') as String,
        paymentMethod: (row['payment_method'] ?? 'online') as String,
        paymentReference: row['payment_reference'] as String?,
        pricePiasters: (row['price_piasters'] as num?)?.toInt() ?? 0,
        fawaterakInvoiceId: (row['fawaterak_invoice_id'] as num?)?.toInt(),
      );

  static DateTime? _date(Object? value) =>
      value is String ? DateTime.tryParse(value) : null;
}
