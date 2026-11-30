import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/location/egypt_location_matcher.dart';
import 'package:medarkan/core/payments/fawaterak_payment_screen.dart';
import 'package:medarkan/core/widgets/app_snack_bar.dart';
import 'package:medarkan/features/urgent/presentation/cubit/urgent_owner_cubit.dart';

abstract final class UrgentOwnerPaymentHelper {
  static (String?, String?) resolvePharmacyLocation(
    UrgentOwnerState state,
    String pharmacyId,
  ) {
    final pharmacy = state.pharmacies
        .where((item) => item.id == pharmacyId)
        .firstOrNull;
    if (pharmacy == null) return (null, null);
    final centers = state.centers
        .where((item) => item.governorateId == pharmacy.governorateId)
        .toList(growable: false);
    final center = EgyptLocationMatcher.center(
      centers,
      pharmacy.centerCode,
      pharmacy.address,
    );
    final area = EgyptLocationMatcher.area(
      center?.areas ?? const [],
      pharmacy.areaCode,
      pharmacy.address,
    );
    return (center?.code, area?.code);
  }

  static Future<DateTime?> pickDateTime(
    BuildContext context,
    DateTime? current,
  ) async {
    final now = DateTime.now();
    final initialDate = current ?? now;
    final date = await showDatePicker(
      context: context,
      firstDate: now,
      lastDate: now.add(const Duration(days: 2)),
      initialDate: initialDate.isBefore(now) ? now : initialDate,
    );
    if (date == null || !context.mounted) return null;
    final initialTime = current != null
        ? TimeOfDay.fromDateTime(current)
        : TimeOfDay.fromDateTime(now.add(const Duration(hours: 1)));
    final time = await showTimePicker(context: context, initialTime: initialTime);
    if (time == null || !context.mounted) return null;
    final picked = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    if (picked.isBefore(DateTime.now().add(const Duration(minutes: 30)))) {
      AppSnackBar.error(context, context.l10n.urgentStartTimeMinError);
      return null;
    }
    return picked;
  }

  static Future<void> openOnlinePayment(
    BuildContext context,
    String requestId,
  ) async {
    final cubit = context.read<UrgentOwnerCubit>();
    final invoice = await cubit.initiateOnlinePayment(requestId);
    if (!context.mounted || invoice == null) return;

    final result = await Navigator.of(context).push<FawaterakPaymentResult>(
      MaterialPageRoute(
        builder: (_) => FawaterakPaymentScreen(
          paymentUrl: invoice.paymentUrl,
          orderId: invoice.orderId,
          invoiceId: invoice.invoiceId.toString(),
          checkPaymentStatus: () => cubit.isPaymentConfirmed(requestId),
        ),
      ),
    );

    if (!context.mounted || result == null) return;

    if (result.isSuccess) {
      cubit.paymentCompleted(requestId);
      AppSnackBar.success(context, context.l10n.fawaterakPaymentSuccess);
      await cubit.load();
    } else if (result.isPending) {
      AppSnackBar.custom(
        context,
        content: Text(context.l10n.fawaterakPaymentPendingConfirmation),
      );
      await cubit.load();
    } else if (result.isCancelled) {
      AppSnackBar.custom(
        context,
        content: Text(context.l10n.fawaterakPaymentCancelled),
      );
    } else if (result.errorMessage != null) {
      AppSnackBar.error(context, result.errorMessage!);
    }
  }
}
