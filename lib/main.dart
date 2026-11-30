import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_jailbreak_detection_plus/flutter_jailbreak_detection_plus.dart';
import 'package:medarkan/app.dart';
import 'package:medarkan/core/config/app_config.dart';
import 'package:medarkan/core/di/injection_container.dart';
import 'package:medarkan/core/l10n/cubit/locale_cubit.dart';
import 'package:medarkan/core/l10n/generated/app_localizations.dart';
import 'package:medarkan/core/theme/cubit/theme_cubit.dart';
import 'package:medarkan/core/notifications/notification_bootstrap.dart';
import 'package:medarkan/core/notifications/notification_session_coordinator.dart';
import 'package:medarkan/core/storage/supabase_secure_storage.dart';
import 'package:medarkan/core/utils/app_logger.dart';
import 'package:medarkan/features/verification/domain/repositories/verification_media_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final compromisedDevice =
      await FlutterJailbreakDetectionPlus.jailbroken;
  if (compromisedDevice) {
    runApp(const _CompromisedDeviceApp());
    return;
  }

  if (!AppConfig.hasSupabaseConfig) {
    throw StateError(
      'Missing Supabase configuration. Run the app with: '
      'flutter run --dart-define-from-file=env.json',
    );
  }

  await Supabase.initialize(
    url: AppConfig.supabaseUrl,
    publishableKey: AppConfig.supabaseAnonKey,
    authOptions: FlutterAuthClientOptions(
      localStorage: SupabaseSecureStorage(
        persistSessionKey: 'medarkan_supabase_session',
      ),
    ),
  );

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  await initializeDependencies();
  await sl<VerificationMediaRepository>().cleanupAtStartup();
  await sl<LocaleCubit>().loadSavedLocale();
  await sl<ThemeCubit>().load();
  final locale = sl<LocaleCubit>().state.locale;
  final l10n = lookupAppLocalizations(locale);

  runApp(const MedArkanApp());

  unawaited(
    _initializeNotifications(
      languageCode: locale.languageCode,
      jobChannelName: l10n.notificationJobChannelName,
      jobChannelDescription: l10n.notificationJobChannelDescription,
      accountChannelName: l10n.notificationAccountChannelName,
      accountChannelDescription: l10n.notificationAccountChannelDescription,
    ),
  );
}

Future<void> _initializeNotifications({
  required String languageCode,
  required String jobChannelName,
  required String jobChannelDescription,
  required String accountChannelName,
  required String accountChannelDescription,
}) async {
  try {
    await NotificationBootstrap.initialize(
      languageCode: languageCode,
      jobChannelName: jobChannelName,
      jobChannelDescription: jobChannelDescription,
      accountChannelName: accountChannelName,
      accountChannelDescription: accountChannelDescription,
    ).timeout(const Duration(seconds: 4));
    await sl<NotificationSessionCoordinator>()
        .start()
        .timeout(const Duration(seconds: 4));
  } catch (error, stackTrace) {
    AppLogger.warning(
      'Notification initialization failed',
      error: error,
      stackTrace: stackTrace,
    );
  }
}

class _CompromisedDeviceApp extends StatelessWidget {
  const _CompromisedDeviceApp();

  @override
  Widget build(BuildContext context) => const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              '\u0644\u0627 \u064a\u0645\u0643\u0646 \u062a\u0634\u063a\u064a\u0644 \u0627\u0644\u062a\u0637\u0628\u064a\u0642 \u0639\u0644\u0649 \u062c\u0647\u0627\u0632 \u0645\u0641\u0639\u0651\u0644 \u0639\u0644\u064a\u0647 Root \u0623\u0648 Jailbreak.\n\n'
              'This app cannot run on a rooted or jailbroken device.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    ),
  );
}
