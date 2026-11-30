import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/router/admin_route_guard.dart';
import 'package:medarkan/core/widgets/app_loading_skeleton.dart';
import 'package:medarkan/core/widgets/app_state_view.dart';
import 'package:medarkan/core/widgets/secure_screen_shell.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_gate_cubit.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_gate_state.dart';

class AdminGateShell extends StatelessWidget {
  const AdminGateShell({
    required this.location,
    required this.child,
    super.key,
  });

  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SecureScreenShell(
      child: BlocBuilder<AdminGateCubit, AdminGateState>(
        builder: (context, state) {
          if (state.phase == AdminGatePhase.loading) {
            return const Scaffold(
              body: SafeArea(child: AppLoadingSkeleton(rows: 3)),
            );
          }
          if (state.phase == AdminGatePhase.error) {
            final l10n = context.l10n;
            return Scaffold(
              body: SafeArea(
                child: AppStateView(
                  icon: Icons.lock_outline_rounded,
                  title: l10n.adminGateErrorTitle,
                  body: l10n.adminGateErrorBody,
                  actionLabel: l10n.retryButton,
                  onAction: () => context.read<AdminGateCubit>().load(),
                ),
              ),
            );
          }
          final status = state.status!;
          final redirect = adminRouteRedirect(
            isAdmin: status.isAdmin,
            isAal2: status.isAal2,
            location: location,
          );
          if (redirect != null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (context.mounted) context.go(redirect);
            });
            return const Scaffold(
              body: SafeArea(child: AppLoadingSkeleton(rows: 3)),
            );
          }
          return child;
        },
      ),
    );
  }
}
