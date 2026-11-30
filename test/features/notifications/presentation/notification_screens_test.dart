import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/l10n/generated/app_localizations.dart';
import 'package:medarkan/features/notifications/domain/entities/notification_entities.dart';
import 'package:medarkan/features/notifications/presentation/cubit/notification_inbox_cubit.dart';
import 'package:medarkan/features/notifications/presentation/cubit/notification_inbox_state.dart';
import 'package:medarkan/features/notifications/presentation/cubit/notification_preferences_cubit.dart';
import 'package:medarkan/features/notifications/presentation/cubit/notification_preferences_state.dart';
import 'package:medarkan/features/notifications/presentation/screens/notification_inbox_screen.dart';
import 'package:medarkan/features/notifications/presentation/screens/notification_preferences_screen.dart';
import 'package:mocktail/mocktail.dart';

class _MockInboxCubit extends MockCubit<NotificationInboxState>
    implements NotificationInboxCubit {}

class _MockPreferencesCubit extends MockCubit<NotificationPreferencesState>
    implements NotificationPreferencesCubit {}

void main() {
  testWidgets('empty inbox fits Arabic RTL at 360x640 and 2x text', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final cubit = _MockInboxCubit();
    when(() => cubit.state).thenReturn(
      const NotificationInboxState(status: NotificationInboxStatus.loaded),
    );
    when(() => cubit.refresh()).thenAnswer((_) async {});
    when(() => cubit.markAllRead()).thenAnswer((_) async {});
    addTearDown(cubit.close);

    await tester.pumpWidget(
      BlocProvider<NotificationInboxCubit>.value(
        value: cubit,
        child: _localizedApp(
          locale: const Locale('ar'),
          textScaler: const TextScaler.linear(2),
          child: const NotificationInboxScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('لا توجد إشعارات بعد'), findsOneWidget);
    expect(tester.takeException(), isNull);
    expect(
      Directionality.of(tester.element(find.byType(NotificationInboxScreen))),
      TextDirection.rtl,
    );
  });

  testWidgets('preferences fit English LTR at 360x640', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final cubit = _MockPreferencesCubit();
    when(() => cubit.state).thenReturn(
      const NotificationPreferencesState(
        status: NotificationPreferencesStatus.loaded,
        preferences: NotificationPreferences.enabled(),
        permission: NotificationPermissionState.allowed,
        isInitialized: true,
      ),
    );
    addTearDown(cubit.close);

    await tester.pumpWidget(
      BlocProvider<NotificationPreferencesCubit>.value(
        value: cubit,
        child: _localizedApp(
          locale: const Locale('en'),
          child: const NotificationPreferencesScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Push notifications'), findsOneWidget);
    expect(find.byType(SwitchListTile), findsNWidgets(5));
    expect(tester.takeException(), isNull);
  });

  testWidgets('tapping an inbox item marks it read without duplicate push', (
    tester,
  ) async {
    final cubit = _MockInboxCubit();
    final item = AppNotification(
      id: '11111111-1111-4111-8111-111111111111',
      eventType: 'application_status_changed',
      entityId: '22222222-2222-4222-8222-222222222222',
      data: const {
        'job_id': '33333333-3333-4333-8333-333333333333',
        'status': 'hired',
      },
      createdAtRaw: DateTime.now().toIso8601String(),
      createdAt: DateTime.now(),
    );
    when(() => cubit.state).thenReturn(
      NotificationInboxState(
        status: NotificationInboxStatus.loaded,
        items: [item],
      ),
    );
    when(() => cubit.markRead(any())).thenAnswer((_) async {});
    addTearDown(cubit.close);

    await tester.pumpWidget(
      BlocProvider<NotificationInboxCubit>.value(
        value: cubit,
        child: _localizedApp(
          locale: const Locale('ar'),
          child: const NotificationInboxScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(ValueKey(item.id)));
    await tester.pumpAndSettle();

    verify(() => cubit.markRead(item.id)).called(1);
    expect(tester.takeException(), isNull);
  });
}

Widget _localizedApp({
  required Locale locale,
  required Widget child,
  TextScaler textScaler = TextScaler.noScaling,
}) => MaterialApp(
  locale: locale,
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  builder: (context, content) => MediaQuery(
    data: MediaQuery.of(context).copyWith(textScaler: textScaler),
    child: content!,
  ),
  home: child,
);
