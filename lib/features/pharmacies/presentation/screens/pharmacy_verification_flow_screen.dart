import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/router/app_routes.dart';
import 'package:medarkan/core/widgets/app_loading_skeleton.dart';
import 'package:medarkan/core/widgets/app_state_view.dart';
import 'package:medarkan/core/widgets/screen_wrapper.dart';
import 'package:medarkan/features/pharmacies/presentation/cubit/pharmacy_verification_cubit.dart';
import 'package:medarkan/features/pharmacies/presentation/cubit/pharmacy_verification_state.dart';
import 'package:medarkan/features/pharmacies/presentation/screens/pharmacy_verification_capture_screen.dart';
import 'package:medarkan/features/pharmacies/presentation/screens/pharmacy_verification_details_screen.dart';
import 'package:medarkan/features/pharmacies/presentation/screens/pharmacy_verification_intro_screen.dart';
import 'package:medarkan/features/pharmacies/presentation/screens/pharmacy_verification_success_screen.dart';
import 'package:medarkan/features/pharmacies/presentation/utils/pharmacy_l10n.dart';

class PharmacyVerificationFlowScreen extends StatefulWidget {
  const PharmacyVerificationFlowScreen({super.key});

  @override
  State<PharmacyVerificationFlowScreen> createState() =>
      _PharmacyVerificationFlowScreenState();
}

class _PharmacyVerificationFlowScreenState
    extends State<PharmacyVerificationFlowScreen> {
  late final PageController _pages;
  int _page = 0;

  @override
  void initState() {
    super.initState();
    _pages = PageController();
    context.read<PharmacyVerificationCubit>().load();
  }

  Future<void> _go(int page) async {
    if (!_pages.hasClients) return;
    await _pages.animateToPage(
      page,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<PharmacyVerificationCubit, PharmacyVerificationState>(
        buildWhen: (previous, current) =>
            previous.pharmacy != current.pharmacy ||
            previous.status != current.status ||
            previous.errorCode != current.errorCode,
        builder: (context, state) {
          if (state.pharmacy == null &&
              (state.status == PharmacyVerificationStatus.initial ||
                  state.status == PharmacyVerificationStatus.loading)) {
            return const ScreenWrapper(child: AppLoadingSkeleton(rows: 3));
          }
          if (state.pharmacy == null) {
            return ScreenWrapper(
              child: AppStateView(
                icon: Icons.error_outline,
                title: context.l10n.pharmacyLoadErrorTitle,
                body: pharmacyErrorMessage(context.l10n, state.errorCode),
                actionLabel: context.l10n.retryButton,
                onAction: context.read<PharmacyVerificationCubit>().load,
              ),
            );
          }
          return PopScope(
            canPop: _page == 0 || _page == 3,
            onPopInvokedWithResult: (didPop, result) {
              if (!didPop && _page > 0) _go(_page - 1);
            },
            child: PageView(
              controller: _pages,
              physics: const NeverScrollableScrollPhysics(),
              onPageChanged: (value) => setState(() => _page = value),
              children: [
                PharmacyVerificationIntroScreen(onNext: () => _go(1)),
                PharmacyVerificationDetailsScreen(onStarted: () => _go(2)),
                PharmacyVerificationCaptureScreen(
                  onSubmitted: () => _go(3),
                  onRenewed: () => _go(2),
                ),
                PharmacyVerificationSuccessScreen(
                  onDone: () => context.go(
                    AppRoutes.pharmacyDetailsLocation(state.pharmacy!.id),
                  ),
                ),
              ],
            ),
          );
        },
      );
}
