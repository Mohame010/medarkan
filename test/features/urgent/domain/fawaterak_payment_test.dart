import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/core/location/egypt_admin_location.dart';
import 'package:medarkan/core/location/egypt_location_repository.dart';
import 'package:medarkan/features/pharmacies/domain/entities/pharmacy.dart';
import 'package:medarkan/features/pharmacies/domain/usecases/list_my_pharmacies_use_case.dart';
import 'package:medarkan/features/urgent/data/urgent_models.dart';
import 'package:medarkan/features/urgent/domain/entities/urgent_entities.dart';
import 'package:medarkan/features/urgent/domain/usecases/urgent_service_use_case.dart';
import 'package:medarkan/features/urgent/presentation/cubit/urgent_owner_cubit.dart';
import 'package:medarkan/core/payments/fawaterak_payment_screen.dart';

class _FakeUrgentUseCase extends Fake implements UrgentServiceUseCase {
  _FakeUrgentUseCase({this.invoiceResult});
  final ApiResult<FawaterakInvoice>? invoiceResult;

  @override
  Future<ApiResult<FawaterakInvoice>> createOnlineInvoice(
    String requestId,
  ) async {
    return invoiceResult ??
        const ApiResult.failure(
          ServerFailure(message: 'error', code: 'failed'),
        );
  }

  @override
  Future<ApiResult<UrgentPaymentStatus>> checkPaymentStatus(
    String requestId,
  ) async {
    return const ApiResult.success(
      UrgentPaymentStatus(
        requestId: 'req-1',
        status: 'live',
        paymentStatus: 'paid',
        paymentMethod: 'online',
      ),
    );
  }

  @override
  Future<ApiResult<UrgentPage>> listMine({UrgentCursor? after}) async =>
      const ApiResult.success(UrgentPage([], null));
}

class _FakePharmaciesUseCase extends Fake implements ListMyPharmaciesUseCase {
  @override
  Future<ApiResult<List<Pharmacy>>> call() async => const ApiResult.success([]);
}

class _FakeLocationsRepository implements EgyptLocationRepository {
  @override
  Future<ApiResult<List<EgyptCenter>>> getCentersForGovernorates(
    Iterable<int> governorateIds,
  ) async => const ApiResult.success([]);
}

void main() {
  group('Fawaterak models and entities', () {
    test(
      'UrgentCreation requires payment only for a priced pending request',
      () {
        const paidRequest = UrgentCreation(
          requestId: 'req-paid',
          status: 'awaiting_payment',
          paymentStatus: 'awaiting',
          pricePiasters: 5000,
        );
        const freeRequest = UrgentCreation(
          requestId: 'req-free',
          status: 'live',
          paymentStatus: 'not_required',
          pricePiasters: 0,
        );

        expect(paidRequest.requiresOnlinePayment, isTrue);
        expect(paidRequest.isLive, isFalse);
        expect(freeRequest.requiresOnlinePayment, isFalse);
        expect(freeRequest.isLive, isTrue);
      },
    );

    test('pending online request remains payable when price is omitted', () {
      final request = UrgentModels.request({
        'id': 'req-pending',
        'pharmacy_name': 'Pharmacy',
        'area': 'Dokki',
        'starts_at': '2026-10-28T12:00:00Z',
        'duration_hours': 8,
        'fee_piasters': 50000,
        'status': 'awaiting_payment',
        'payment_status': 'awaiting',
        'payment_reference': null,
        'created_at': '2026-10-27T09:00:00Z',
      });

      expect(request.pricePiasters, 0);
      expect(request.requiresOnlinePayment, isTrue);
    });

    test('FawaterakInvoice correctly parses from JSON', () {
      final json = {
        'payment_url': 'https://staging.fawaterk.com/invoice/123',
        'invoice_id': 12345,
        'invoice_key': 'KEY-XYZ',
        'order_id': 'req-abc-123',
      };
      final invoice = UrgentModels.fawaterakInvoice(json);
      expect(invoice.paymentUrl, 'https://staging.fawaterk.com/invoice/123');
      expect(invoice.invoiceId, 12345);
      expect(invoice.invoiceKey, 'KEY-XYZ');
      expect(invoice.orderId, 'req-abc-123');
    });

    test('UrgentPaymentStatus reports isPaid correctly', () {
      const awaiting = UrgentPaymentStatus(
        requestId: 'req-1',
        status: 'awaiting_payment',
        paymentStatus: 'awaiting',
        paymentMethod: 'online',
      );
      expect(awaiting.isPaid, isFalse);

      const paid = UrgentPaymentStatus(
        requestId: 'req-1',
        status: 'awaiting_payment',
        paymentStatus: 'paid',
        paymentMethod: 'online',
      );
      expect(paid.isPaid, isTrue);

      const live = UrgentPaymentStatus(
        requestId: 'req-1',
        status: 'live',
        paymentStatus: 'awaiting',
        paymentMethod: 'online',
      );
      expect(live.isPaid, isTrue);
    });

    test('FawaterakPaymentResult factory constructors work as expected', () {
      final success = FawaterakPaymentResult.success('inv-123');
      expect(success.isSuccess, isTrue);
      expect(success.invoiceId, 'inv-123');
      expect(success.isCancelled, isFalse);

      final failed = FawaterakPaymentResult.failed('card declined');
      expect(failed.isSuccess, isFalse);
      expect(failed.errorMessage, 'card declined');

      final pending = FawaterakPaymentResult.pending('inv-456');
      expect(pending.isSuccess, isFalse);
      expect(pending.isPending, isTrue);
      expect(pending.invoiceId, 'inv-456');

      const cancelled = FawaterakPaymentResult.cancelled();
      expect(cancelled.isSuccess, isFalse);
      expect(cancelled.isCancelled, isTrue);
    });
  });

  group('UrgentOwnerCubit online payment', () {
    test('initiateOnlinePayment returns invoice on success', () async {
      const expectedInvoice = FawaterakInvoice(
        paymentUrl: 'https://example.com/pay',
        invoiceId: 999,
        invoiceKey: 'KEY',
        orderId: 'req-1',
      );

      final cubit = UrgentOwnerCubit(
        service: _FakeUrgentUseCase(
          invoiceResult: const ApiResult.success(expectedInvoice),
        ),
        pharmacies: _FakePharmaciesUseCase(),
        locations: _FakeLocationsRepository(),
      );

      final result = await cubit.initiateOnlinePayment('req-1');
      expect(result, equals(expectedInvoice));
      expect(cubit.state.status, equals(UrgentOwnerStatus.ready));
      expect(cubit.state.errorCode, isNull);

      await cubit.close();
    });

    test('initiateOnlinePayment sets errorCode on failure', () async {
      final cubit = UrgentOwnerCubit(
        service: _FakeUrgentUseCase(
          invoiceResult: const ApiResult.failure(
            ServerFailure(message: 'error', code: 'invoice_failed'),
          ),
        ),
        pharmacies: _FakePharmaciesUseCase(),
        locations: _FakeLocationsRepository(),
      );

      final result = await cubit.initiateOnlinePayment('req-1');
      expect(result, isNull);
      expect(cubit.state.status, equals(UrgentOwnerStatus.ready));
      expect(cubit.state.errorCode, equals('invoice_failed'));

      await cubit.close();
    });
  });
}
