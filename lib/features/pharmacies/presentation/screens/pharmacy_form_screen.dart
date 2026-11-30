import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/router/app_routes.dart';
import 'package:medarkan/core/widgets/app_button.dart';
import 'package:medarkan/core/widgets/app_loading_skeleton.dart';
import 'package:medarkan/core/widgets/app_snack_bar.dart';
import 'package:medarkan/core/widgets/app_state_view.dart';
import 'package:medarkan/core/widgets/screen_wrapper.dart';
import 'package:medarkan/features/pharmacies/presentation/cubit/pharmacy_form_cubit.dart';
import 'package:medarkan/features/pharmacies/presentation/cubit/pharmacy_form_state.dart';
import 'package:medarkan/features/pharmacies/presentation/utils/pharmacy_l10n.dart';
import 'package:medarkan/features/pharmacies/presentation/widgets/pharmacy_form.dart';

class PharmacyFormScreen extends StatefulWidget {
  const PharmacyFormScreen({super.key});

  @override
  State<PharmacyFormScreen> createState() => _PharmacyFormScreenState();
}

class _PharmacyFormScreenState extends State<PharmacyFormScreen> {
  final _name = TextEditingController();
  final _holder = TextEditingController();
  final _manager = TextEditingController();
  final _license = TextEditingController();
  final _address = TextEditingController();
  late final Map<String, FocusNode> _focusNodes;
  bool _populated = false;

  @override
  void initState() {
    super.initState();
    _focusNodes = {
      'name': FocusNode(),
      'licenseHolderName': FocusNode(),
      'managerName': FocusNode(),
      'licenseNumber': FocusNode(),
      'address': FocusNode(),
    };
    final values = {
      'name': _name,
      'licenseHolderName': _holder,
      'managerName': _manager,
      'licenseNumber': _license,
      'address': _address,
    };
    for (final entry in _focusNodes.entries) {
      entry.value.addListener(() {
        if (!entry.value.hasFocus && mounted) {
          context.read<PharmacyFormCubit>().validateField(
            entry.key,
            values[entry.key]!.text,
          );
        }
      });
    }
    context.read<PharmacyFormCubit>().load();
  }

  void _populate(PharmacyFormState state) {
    final pharmacy = state.pharmacy;
    if (_populated || pharmacy == null) return;
    _populated = true;
    _name.text = pharmacy.name;
    _holder.text = pharmacy.licenseHolderName;
    _manager.text = pharmacy.managerName;
    _license.text = pharmacy.licenseNumber;
    _address.text = pharmacy.address;
  }

  @override
  void dispose() {
    _name.dispose();
    _holder.dispose();
    _manager.dispose();
    _license.dispose();
    _address.dispose();
    for (final node in _focusNodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<PharmacyFormCubit>();
    return BlocConsumer<PharmacyFormCubit, PharmacyFormState>(
      listener: (context, state) {
        _populate(state);
        if (state.status == PharmacyFormStatus.success) {
          AppSnackBar.success(
            context,
            cubit.isEdit
                ? l10n.pharmacyUpdatedSuccess
                : l10n.pharmacyAddedSuccess,
          );
          context.go(AppRoutes.pharmacyDetailsLocation(state.savedPharmacyId!));
        } else if (state.status == PharmacyFormStatus.failure &&
            state.pharmacy != null) {
          AppSnackBar.error(
            context,
            pharmacyErrorMessage(l10n, state.errorCode),
          );
        }
      },
      builder: (context, state) {
        _populate(state);
        return ScreenWrapper(
          appBar: AppBar(
            title: Text(
              cubit.isEdit ? l10n.pharmacyEditTitle : l10n.pharmacyAddTitle,
            ),
          ),
          bottomNavigationBar:
              state.status == PharmacyFormStatus.ready ||
                  state.status == PharmacyFormStatus.submitting
              ? AppButton(
                  text: l10n.pharmacySaveAction,
                  isLoading: state.status == PharmacyFormStatus.submitting,
                  onPressed: () => cubit.submit(
                    name: _name.text,
                    licenseHolderName: _holder.text,
                    managerName: _manager.text,
                    licenseNumber: _license.text,
                    address: _address.text,
                  ),
                )
              : null,
          child: _body(context, state),
        );
      },
    );
  }

  Widget _body(BuildContext context, PharmacyFormState state) {
    final l10n = context.l10n;
    final cubit = context.read<PharmacyFormCubit>();
    if (state.status == PharmacyFormStatus.loading ||
        state.status == PharmacyFormStatus.initial) {
      return const AppLoadingSkeleton(rows: 3);
    }
    if (state.status == PharmacyFormStatus.locked) {
      final verified = state.pharmacy?.status == 'verified';
      return AppStateView(
        icon: Icons.lock_outline,
        title: l10n.pharmacyLockedTitle,
        body: verified
            ? l10n.pharmacyLockedVerifiedBody
            : l10n.pharmacyLockedPendingBody,
        actionLabel: l10n.pharmacySubmissionDoneAction,
        onAction: () =>
            context.go(AppRoutes.pharmacyDetailsLocation(state.pharmacy!.id)),
      );
    }
    if (state.status == PharmacyFormStatus.offline ||
        (state.status == PharmacyFormStatus.failure &&
            state.pharmacy == null)) {
      return AppStateView(
        icon: state.status == PharmacyFormStatus.offline
            ? Icons.cloud_off_outlined
            : Icons.error_outline,
        title: state.status == PharmacyFormStatus.offline
            ? l10n.pharmacyOfflineTitle
            : l10n.pharmacyLoadErrorTitle,
        body: pharmacyErrorMessage(l10n, state.errorCode),
        actionLabel: l10n.retryButton,
        onAction: cubit.load,
      );
    }
    return PharmacyForm(
      nameController: _name,
      holderController: _holder,
      managerController: _manager,
      licenseController: _license,
      addressController: _address,
      focusNodes: _focusNodes,
      governorates: state.governorates,
      selectedGovernorateId: state.selectedGovernorateId,
      errors: state.fieldErrors,
      onGovernorateChanged: cubit.selectGovernorate,
      onBlur: cubit.validateField,
    );
  }
}
