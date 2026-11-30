import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/app.dart';
import 'package:medarkan/core/di/injection_container.dart';
import 'package:medarkan/features/auth/domain/entities/auth_user.dart';
import 'package:medarkan/features/auth/domain/repositories/auth_repository.dart';
import 'package:medarkan/features/notifications/domain/repositories/notification_repository.dart';

class _FakeAuthRepository extends Fake implements AuthRepository {
  @override
  Stream<AuthUser?> observeAuthState() => const Stream.empty();

  @override
  AuthUser? get currentUser => null;
}

class _FakeNotificationRepository extends Fake
    implements NotificationRepository {}

void main() {
  setUp(() async {
    await sl.reset();
    await initializeDependencies();
    // Override with fake repository for widget test without live Supabase
    sl.unregister<AuthRepository>();
    sl.registerLazySingleton<AuthRepository>(() => _FakeAuthRepository());
    sl.unregister<NotificationRepository>();
    sl.registerLazySingleton<NotificationRepository>(
      () => _FakeNotificationRepository(),
    );
  });

  tearDown(() async {
    await sl.reset();
  });

  testWidgets('MedArkanApp smoke test pumps onboarding screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MedArkanApp());
    await tester.pumpAndSettle();

    expect(find.byType(MedArkanApp), findsOneWidget);
    expect(find.text('حدد صفتك للبدء'), findsOneWidget);
    expect(find.text('أنا صيدلي مرخص'), findsOneWidget);
    expect(find.text('أنا صاحب صيدلية'), findsOneWidget);
    expect(find.text('أنا صيدلي متدرب'), findsOneWidget);
  });
}
