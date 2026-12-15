import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/location/egypt_location_fields.dart';
import 'package:medarkan/core/payments/online_payments_availability.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/utils/app_logger.dart';
import 'package:medarkan/core/widgets/app_button.dart';
import 'package:medarkan/core/widgets/app_snack_bar.dart';
import 'package:medarkan/core/widgets/screen_wrapper.dart';
import 'package:medarkan/features/urgent/presentation/cubit/urgent_owner_cubit.dart';
import 'package:medarkan/features/urgent/presentation/urgent_l10n.dart';
import 'package:medarkan/features/urgent/presentation/widgets/urgent_owner_body.dart';
import 'package:medarkan/features/urgent/presentation/widgets/urgent_owner_payment_helper.dart';

class UrgentOwnerScreen extends StatefulWidget {
  const UrgentOwnerScreen({super.key});
  @override
  State<UrgentOwnerScreen> createState() => _UrgentOwnerScreenState();
}

class _UrgentOwnerScreenState extends State<UrgentOwnerScreen> {
  final _area = TextEditingController();
  final _fee = TextEditingController(text: '500');
  final _contactPhone = TextEditingController();
  final _timeController = TextEditingController();
  final _customCenterController = TextEditingController();
  final _customAreaController = TextEditingController();
  final _customCenterFocusNode = FocusNode();
  final _customAreaFocusNode = FocusNode();
  DateTime? _startsAt;
  int _duration = 8;
  String _positionType = 'pharmacist';
  String? _centerCode;
  String? _areaCode;
  String? _openingPaymentRequestId;
  String? _autoOpenedPaymentRequestId;
  bool _onlinePaymentsEnabled = false;

  static const double _minFee = 200.0;
  static const double _maxFee = 2000.0;
  static const int _feeStep = 50;
  static const int _feeDivisions = 36;

  double get _currentFeeSliderValue {
    final parsed = double.tryParse(_fee.text);
    if (parsed == null) return _minFee;
    final clamped = parsed.clamp(_minFee, _maxFee);
    return (((clamped - _minFee) / _feeStep).round() * _feeStep + _minFee)
        .clamp(_minFee, _maxFee);
  }

  @override
  void initState() {
    super.initState();
    OnlinePaymentsAvailability.isEnabled().then((enabled) {
      if (mounted) setState(() => _onlinePaymentsEnabled = enabled);
    });
    final cubit = context.read<UrgentOwnerCubit>();
    final initialId = cubit.state.selectedPharmacyId;
    if (initialId != null) {
      final pharmacy = cubit.state.pharmacies
          .where((p) => p.id == initialId)
          .firstOrNull;
      if (pharmacy != null && pharmacy.address.isNotEmpty) {
        _area.text = pharmacy.address;
      }
    }
    cubit.load();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_startsAt != null) {
      _timeController.text = DateFormat.yMMMd(
        context.l10n.localeName,
      ).add_jm().format(_startsAt!);
    }
  }

  @override
  void dispose() {
    _area.dispose();
    _fee.dispose();
    _contactPhone.dispose();
    _timeController.dispose();
    _customCenterController.dispose();
    _customAreaController.dispose();
    _customCenterFocusNode.dispose();
    _customAreaFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocConsumer<UrgentOwnerCubit, UrgentOwnerState>(
    listenWhen: (a, b) =>
        a.errorCode != b.errorCode ||
        a.creation != b.creation ||
        a.selectedPharmacyId != b.selectedPharmacyId ||
        (a.pharmacies.isEmpty && b.pharmacies.isNotEmpty),
    listener: (context, state) {
      if (state.errorCode != null) {
        final baseMessage = urgentErrorMessage(context.l10n, state.errorCode);
        final debugDetail = state.debugErrorMessage ?? state.errorCode;
        AppLogger.error(
          'UrgentOwnerScreen error: code=${state.errorCode} '
          'detail=${state.debugErrorMessage}',
          tag: 'UrgentOwnerScreen',
        );
        AppSnackBar.error(
          context,
          kDebugMode ? '$baseMessage\n[DEBUG] $debugDetail' : baseMessage,
        );
      }
      final creation = state.creation;
      if (creation != null) {
        if (_onlinePaymentsEnabled &&
            creation.requiresOnlinePayment &&
            _autoOpenedPaymentRequestId != creation.requestId) {
          _autoOpenedPaymentRequestId = creation.requestId;
          _openOnlinePayment(creation.requestId);
        } else if (creation.isLive) {
          AppSnackBar.success(context, context.l10n.urgentLiveLabel);
        }
      }
      final selectedId = state.selectedPharmacyId;
      if (selectedId != null && _area.text.trim().isEmpty) {
        final pharmacy = state.pharmacies
            .where((p) => p.id == selectedId)
            .firstOrNull;
        if (pharmacy != null && pharmacy.address.isNotEmpty) {
          _area.text = pharmacy.address;
        }
      }
      if (selectedId != null && _centerCode == null) {
        _applyPharmacyLocation(state, selectedId);
      }
    },
    builder: (context, state) {
      final isBusy =
          state.status == UrgentOwnerStatus.submitting ||
          _openingPaymentRequestId != null;
      return Stack(
        children: [
          ScreenWrapper(
            appBar: AppBar(title: Text(context.l10n.urgentOwnerTitle)),
            bottomNavigationBar: state.selectedPharmacyId == null
                ? null
                : AppButton(
                    text: context.l10n.urgentReviewSubmit,
                    onPressed: isBusy ? null : _submit,
                  ),
            child: UrgentOwnerBody(
              state: state,
              areaController: _area,
              feeController: _fee,
              contactPhoneController: _contactPhone,
              timeController: _timeController,
              customCenterController: _customCenterController,
              customAreaController: _customAreaController,
              customCenterFocusNode: _customCenterFocusNode,
              customAreaFocusNode: _customAreaFocusNode,
              centerCode: _centerCode,
              areaCode: _areaCode,
              positionType: _positionType,
              duration: _duration,
              startsAt: _startsAt,
              feeSliderValue: _currentFeeSliderValue,
              minFee: _minFee,
              maxFee: _maxFee,
              feeDivisions: _feeDivisions,
              onlinePaymentsEnabled: _onlinePaymentsEnabled,
              isOpeningPayment: _openingPaymentRequestId != null,
              onPharmacySelected: (value) {
                context.read<UrgentOwnerCubit>().selectPharmacy(value);
                setState(() => _applyPharmacyLocation(state, value));
                final p = state.pharmacies
                    .where((item) => item.id == value)
                    .firstOrNull;
                if (p != null && p.address.isNotEmpty) _area.text = p.address;
              },
              onCenterChanged: (v) => setState(() {
                _centerCode = v;
                _areaCode = null;
                _customAreaController.clear();
              }),
              onAreaChanged: (v) => setState(() => _areaCode = v),
              onPickDateTime: _pickDateTime,
              onPositionTypeChanged: (v) => setState(() => _positionType = v),
              onDurationChanged: (h) => setState(() => _duration = h),
              onFeeTextChanged: (_) => setState(() {}),
              onFeeSliderChanged: (v) {
                final snapped =
                    ((v - _minFee) / _feeStep).round() * _feeStep + 200;
                setState(() => _fee.text = snapped.toString());
              },
              onOpenOnlinePayment: _openOnlinePayment,
            ),
          ),
          if (isBusy)
            Positioned.fill(
              child: ColoredBox(
                key: const ValueKey('urgent_owner_fullscreen_loading'),
                color: Colors.black45,
                child: Center(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsetsDirectional.all(AppSpacing.xxl),
                      child: CircularProgressIndicator(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );

  Future<void> _pickDateTime() async {
    final picked = await UrgentOwnerPaymentHelper.pickDateTime(
      context,
      _startsAt,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _startsAt = picked;
      _timeController.text = DateFormat.yMMMd(
        context.l10n.localeName,
      ).add_jm().format(picked);
    });
  }

  void _submit() {
    final startsAt = _startsAt;
    final fee = int.tryParse(_fee.text);
    final customCenter = _customCenterController.text.trim();
    final customArea = _customAreaController.text.trim();
    final validationReasons = <String>[
      if (_centerCode == null) 'centerCode is null',
      if (_areaCode == null) 'areaCode is null',
      if (_centerCode == EgyptLocationFields.customCenterCode &&
          (customCenter.length < 2 || customCenter.length > 38))
        'customCenter length=${customCenter.length} (expected 2..38)',
      if (_areaCode == EgyptLocationFields.customAreaCode &&
          (customArea.length < 2 || customArea.length > 38))
        'customArea length=${customArea.length} (expected 2..38)',
      if (_area.text.trim().length < 2)
        'area length=${_area.text.trim().length} (expected >= 2)',
      if (startsAt == null) 'startsAt is null',
      if (startsAt != null &&
          startsAt.isBefore(DateTime.now().add(const Duration(minutes: 30))))
        'startsAt=$startsAt is earlier than now+30m',
      if (fee == null || fee < 200 || fee > 2000)
        'fee=${_fee.text} (expected 200..2000)',
    ];
    if (validationReasons.isNotEmpty) {
      final reasonText = validationReasons.join('; ');
      AppLogger.warning(
        'Urgent submit form validation failed: $reasonText',
        tag: 'UrgentOwnerScreen',
      );
      AppSnackBar.error(
        context,
        kDebugMode
            ? '${context.l10n.urgentInvalidFormError}\n[DEBUG] $reasonText'
            : context.l10n.urgentInvalidFormError,
      );
      return;
    }
    if (startsAt == null || fee == null) return;
    final areaText =
        (_centerCode != EgyptLocationFields.customCenterCode &&
            _areaCode != EgyptLocationFields.customAreaCode)
        ? _area.text.trim()
        : [customCenter, customArea].where((v) => v.isNotEmpty).join(' - ');
    context.read<UrgentOwnerCubit>().submit(
      area: areaText,
      centerCode: _centerCode!,
      areaCode: _areaCode!,
      startsAt: startsAt,
      durationHours: _duration,
      feePiasters: fee * 100,
      positionType: _positionType,
      contactPhone: _contactPhone.text.trim().isEmpty
          ? null
          : _contactPhone.text.trim(),
    );
  }

  void _applyPharmacyLocation(UrgentOwnerState state, String pharmacyId) {
    final (center, area) = UrgentOwnerPaymentHelper.resolvePharmacyLocation(
      state,
      pharmacyId,
    );
    _centerCode = center;
    _areaCode = area;
    _customCenterController.clear();
    _customAreaController.clear();
  }

  Future<void> _openOnlinePayment(String requestId) async {
    if (_openingPaymentRequestId != null) return;
    setState(() => _openingPaymentRequestId = requestId);
    try {
      await UrgentOwnerPaymentHelper.openOnlinePayment(context, requestId);
    } finally {
      if (mounted) setState(() => _openingPaymentRequestId = null);
    }
  }
}
