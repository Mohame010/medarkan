import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/router/app_routes.dart';
import 'package:medarkan/core/widgets/app_state_view.dart';
import 'package:medarkan/core/widgets/screen_wrapper.dart';
import 'package:medarkan/features/pharmacies/presentation/cubit/pharmacy_owner_gate_cubit.dart';

class PharmacyOwnerGateShell extends StatelessWidget {
  const PharmacyOwnerGateShell({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<PharmacyOwnerGateCubit, PharmacyOwnerGateState>(
        builder: (context, state) => switch (state) {
          PharmacyOwnerGateState.loading => const ScreenWrapper(
            child: Center(child: CircularProgressIndicator()),
          ),
          PharmacyOwnerGateState.allowed => child,
          PharmacyOwnerGateState.denied => ScreenWrapper(
            child: AppStateView(
              icon: Icons.lock_outline,
              title: context.l10n.pharmacyErrorWrongRole,
              body: context.l10n.pharmacyErrorWrongRole,
              actionLabel: context.l10n.verificationBackToHome,
              onAction: () => context.go(AppRoutes.home),
            ),
          ),
          PharmacyOwnerGateState.failure => ScreenWrapper(
            child: AppStateView(
              icon: Icons.error_outline,
              title: context.l10n.pharmacyLoadErrorTitle,
              body: context.l10n.pharmacyErrorUnknown,
              actionLabel: context.l10n.retryButton,
              onAction: context.read<PharmacyOwnerGateCubit>().load,
            ),
          ),
        },
      );
}
