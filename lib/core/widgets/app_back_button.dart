import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:medarkan/core/router/app_routes.dart';

/// Directional, accessible back button that integrates with GoRouter.
///
/// If [onPressed] is provided, it is invoked on tap.
/// Otherwise, if [context.canPop] is true, [context.pop] is called.
/// When pop is not possible, navigates to [fallbackLocation] if provided.
class AppBackButton extends StatelessWidget {
  const AppBackButton({
    super.key,
    this.fallbackLocation,
    this.onPressed,
  });

  final String? fallbackLocation;
  final VoidCallback? onPressed;

  static const Set<String> _rootLocations = {
    AppRoutes.home,
    AppRoutes.splash,
    AppRoutes.onboarding,
    AppRoutes.roleResolutionError,
  };

  @override
  Widget build(BuildContext context) => IconButton(
        tooltip: MaterialLocalizations.of(context).backButtonTooltip,
        icon: const BackButtonIcon(),
        onPressed: () async {
          if (onPressed != null) {
            onPressed!();
            return;
          }
          final canGoBack = _checkCanPop(context);
          if (canGoBack) {
            try {
              context.pop();
              return;
            } catch (_) {}
            try {
              final didPop = await Navigator.maybePop(context);
              if (didPop) return;
            } catch (_) {}
            try {
              final didPop =
                  await Navigator.of(context, rootNavigator: true).maybePop();
              if (didPop) return;
            } catch (_) {}
          }
          if (fallbackLocation != null && context.mounted) {
            try {
              context.go(fallbackLocation!);
            } catch (_) {}
          }
        },
      );

  static bool _checkCanPop(BuildContext context) {
    try {
      if (context.canPop()) return true;
    } catch (_) {}
    try {
      if (Navigator.of(context, rootNavigator: true).canPop()) return true;
    } catch (_) {}
    try {
      return Navigator.canPop(context);
    } catch (_) {
      return false;
    }
  }

  static bool shouldShowBackButton(BuildContext context) {
    try {
      final location = GoRouterState.of(context).matchedLocation;
      if (_rootLocations.contains(location)) {
        return false;
      }
      return true;
    } catch (_) {
      return _checkCanPop(context);
    }
  }
}

