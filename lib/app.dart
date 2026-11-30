import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medarkan/core/di/injection_container.dart';
import 'package:medarkan/core/gates/app_gate_service.dart';
import 'package:medarkan/core/gates/force_update_gate_screen.dart';
import 'package:medarkan/core/gates/maintenance_gate_screen.dart';
import 'package:medarkan/core/gates/startup_gate_controller.dart';
import 'package:medarkan/core/l10n/cubit/locale_cubit.dart';
import 'package:medarkan/core/l10n/cubit/locale_state.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/router/app_router.dart';
import 'package:medarkan/core/router/go_router_refresh_stream.dart';
import 'package:medarkan/core/notifications/notification_bootstrap.dart';
import 'package:medarkan/core/notifications/notification_session_coordinator.dart';
import 'package:medarkan/core/notifications/notification_tap_coordinator.dart';
import 'package:medarkan/core/theme/app_theme.dart';
import 'package:medarkan/core/theme/cubit/theme_cubit.dart';
import 'package:medarkan/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:medarkan/features/auth/presentation/cubit/auth_state.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;

class MedArkanApp extends StatefulWidget {
  const MedArkanApp({this.startupGateController, super.key});

  final StartupGateController? startupGateController;

  @override
  State<MedArkanApp> createState() => _MedArkanAppState();
}

class _MedArkanAppState extends State<MedArkanApp> with WidgetsBindingObserver {
  late final AuthCubit _authCubit;
  late final GoRouterRefreshStream _refreshStream;
  late final GoRouter _router;
  late final NotificationSessionCoordinator _notificationSession;
  late final NotificationTapCoordinator _notificationTapCoordinator;
  late final StreamSubscription<AuthState> _notificationAuthSubscription;
  late final StartupGateController _startupGateController;
  late final bool _ownsStartupGateController;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ownsStartupGateController = widget.startupGateController == null;
    _startupGateController = widget.startupGateController ??
        StartupGateController(
          AppGateService(client: Supabase.instance.client),
        );
    unawaited(_startupGateController.load());
    _authCubit = sl<AuthCubit>();
    _notificationSession = sl<NotificationSessionCoordinator>();
    _notificationTapCoordinator = sl<NotificationTapCoordinator>();
    _refreshStream = GoRouterRefreshStream(_authCubit.stream);
    _router = AppRouter.createRouter(
      authCubit: _authCubit,
      refreshListenable: _refreshStream,
    );
    _notificationTapCoordinator.attachRouter(_router, navigationReady: false);
    _handleNotificationAuthState(_authCubit.state);
    _notificationAuthSubscription = _authCubit.stream.listen(
      _handleNotificationAuthState,
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_notificationSession.retryRegistration());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_notificationAuthSubscription.cancel());
    _refreshStream.dispose();
    _notificationTapCoordinator.detachRouter(_router);
    unawaited(_notificationSession.dispose());
    unawaited(NotificationBootstrap.dispose());
    _router.dispose();
    _authCubit.close();
    if (_ownsStartupGateController) _startupGateController.dispose();
    super.dispose();
  }

  static bool _canOpenAuthenticatedRoutes(AuthState state) =>
      state is Authenticated &&
      state.registrationStatus == RegistrationStatus.complete;

  void _handleNotificationAuthState(AuthState state) {
    if (state is Unauthenticated) {
      _notificationTapCoordinator.clearPending();
    }
    if (_canOpenAuthenticatedRoutes(state)) {
      unawaited(_notificationSession.retryRegistration());
    }
    _notificationTapCoordinator.setNavigationReady(
      _canOpenAuthenticatedRoutes(state),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: sl<LocaleCubit>()),
        BlocProvider.value(value: sl<ThemeCubit>()),
        BlocProvider.value(value: _authCubit),
      ],
      child: BlocBuilder<LocaleCubit, LocaleState>(
        buildWhen: (prev, curr) => prev.locale != curr.locale,
        builder: (context, state) {
          final themeMode = context.watch<ThemeCubit>().state;
          return MaterialApp.router(
            onGenerateTitle: (context) => context.l10n.appTitle,
            locale: state.locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeMode,
            routerConfig: _router,
            builder: (context, child) => AnimatedBuilder(
              animation: _startupGateController,
              builder: (context, _) {
                final config = _startupGateController.config;
                if (config.forceUpdateEnabled) {
                  return ForceUpdateGateScreen(config: config);
                }
                if (config.maintenanceEnabled) {
                  return MaintenanceGateScreen(
                    config: config,
                    onRetry: _startupGateController.retry,
                    isRetrying: _startupGateController.isRetrying,
                  );
                }
                return child ?? const SizedBox.shrink();
              },
            ),
            debugShowCheckedModeBanner: false,
          );
        },
      ),
    );
  }
}
