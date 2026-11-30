import 'dart:async';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/features/auth/domain/entities/auth_user.dart';
import 'package:medarkan/features/auth/domain/usecases/get_my_roles_use_case.dart';
import 'package:medarkan/features/auth/domain/usecases/observe_auth_state_use_case.dart';
import 'package:medarkan/features/auth/domain/usecases/sign_out_use_case.dart';
import 'package:medarkan/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:medarkan/features/auth/presentation/cubit/auth_state.dart';
import 'package:medarkan/features/registration/domain/stores/registration_draft_store.dart';
import 'package:mocktail/mocktail.dart';

class MockObserveAuthStateUseCase extends Mock
    implements ObserveAuthStateUseCase {}

class MockSignOutUseCase extends Mock implements SignOutUseCase {}

class MockGetMyRolesUseCase extends Mock implements GetMyRolesUseCase {}

class MockRegistrationDraftStore extends Mock
    implements RegistrationDraftStore {}

void main() {
  late MockObserveAuthStateUseCase mockObserveAuthState;
  late MockSignOutUseCase mockSignOut;
  late MockGetMyRolesUseCase mockGetMyRoles;
  late MockRegistrationDraftStore mockDraftStore;
  late StreamController<AuthUser?> authStreamController;

  const testUser = AuthUser(id: 'u1', phone: '+201012345678');

  setUp(() {
    mockObserveAuthState = MockObserveAuthStateUseCase();
    mockSignOut = MockSignOutUseCase();
    mockGetMyRoles = MockGetMyRolesUseCase();
    mockDraftStore = MockRegistrationDraftStore();
    authStreamController = StreamController<AuthUser?>.broadcast();

    when(
      () => mockObserveAuthState(),
    ).thenAnswer((_) => authStreamController.stream);
    when(() => mockDraftStore.hasDraft).thenReturn(false);
  });

  tearDown(() {
    authStreamController.close();
  });

  group('AuthCubit', () {
    test('initial state is Unauthenticated when currentUser is null', () {
      when(() => mockObserveAuthState.currentUser).thenReturn(null);

      final cubit = AuthCubit(
        observeAuthStateUseCase: mockObserveAuthState,
        signOutUseCase: mockSignOut,
        getMyRolesUseCase: mockGetMyRoles,
        registrationDraftStore: mockDraftStore,
      );

      expect(cubit.state, isA<Unauthenticated>());
      cubit.close();
    });

    test(
      'initial state resolves roles to complete when currentUser has roles',
      () async {
        when(() => mockObserveAuthState.currentUser).thenReturn(testUser);
        when(
          () => mockGetMyRoles(),
        ).thenAnswer((_) async => const ApiResult.success(['pharmacist']));

        final cubit = AuthCubit(
          observeAuthStateUseCase: mockObserveAuthState,
          signOutUseCase: mockSignOut,
          getMyRolesUseCase: mockGetMyRoles,
          registrationDraftStore: mockDraftStore,
        );

        expect(cubit.state, isA<Authenticated>());
        await Future<void>.delayed(const Duration(milliseconds: 10));
        expect(
          cubit.state,
          const Authenticated(
            user: testUser,
            registrationStatus: RegistrationStatus.complete,
            roles: ['pharmacist'],
          ),
        );
        cubit.close();
      },
    );

    test('refreshRoles reports completion when the user has a role', () async {
      when(() => mockObserveAuthState.currentUser).thenReturn(testUser);
      when(
        () => mockGetMyRoles(),
      ).thenAnswer((_) async => const ApiResult.success(['pharmacist']));

      final cubit = AuthCubit(
        observeAuthStateUseCase: mockObserveAuthState,
        signOutUseCase: mockSignOut,
        getMyRolesUseCase: mockGetMyRoles,
        registrationDraftStore: mockDraftStore,
      );

      final isRegistrationComplete = await cubit.refreshRoles();

      expect(isRegistrationComplete, isTrue);
      expect(cubit.state, isA<Authenticated>());
      expect(
        (cubit.state as Authenticated).registrationStatus,
        RegistrationStatus.complete,
      );
      await cubit.close();
    });

    blocTest<AuthCubit, AuthState>(
      'transitions from Unauthenticated to Authenticated on stream emission and fetches roles',
      setUp: () {
        when(() => mockObserveAuthState.currentUser).thenReturn(null);
        when(
          () => mockGetMyRoles(),
        ).thenAnswer((_) async => const ApiResult.success(['pharmacist']));
      },
      build: () => AuthCubit(
        observeAuthStateUseCase: mockObserveAuthState,
        signOutUseCase: mockSignOut,
        getMyRolesUseCase: mockGetMyRoles,
        registrationDraftStore: mockDraftStore,
      ),
      act: (cubit) {
        authStreamController.add(testUser);
      },
      wait: const Duration(milliseconds: 50),
      expect: () => [
        const Authenticated(
          user: testUser,
          registrationStatus: RegistrationStatus.resolving,
        ),
        const Authenticated(
          user: testUser,
          registrationStatus: RegistrationStatus.complete,
          roles: ['pharmacist'],
        ),
      ],
      verify: (_) {
        verify(() => mockGetMyRoles()).called(1);
      },
    );

    blocTest<AuthCubit, AuthState>(
      'emits RegistrationStatus.error when fetch roles fails',
      setUp: () {
        when(() => mockObserveAuthState.currentUser).thenReturn(null);
        when(() => mockGetMyRoles()).thenAnswer(
          (_) async =>
              const ApiResult.failure(ServerFailure(message: 'DB error')),
        );
      },
      build: () => AuthCubit(
        observeAuthStateUseCase: mockObserveAuthState,
        signOutUseCase: mockSignOut,
        getMyRolesUseCase: mockGetMyRoles,
        registrationDraftStore: mockDraftStore,
      ),
      act: (cubit) {
        authStreamController.add(testUser);
      },
      wait: const Duration(milliseconds: 50),
      expect: () => [
        const Authenticated(
          user: testUser,
          registrationStatus: RegistrationStatus.resolving,
        ),
        const Authenticated(
          user: testUser,
          registrationStatus: RegistrationStatus.error,
          roleErrorMessage: 'DB error',
        ),
      ],
    );

    blocTest<AuthCubit, AuthState>(
      'calls SignOutUseCase on signOut()',
      setUp: () {
        when(() => mockObserveAuthState.currentUser).thenReturn(testUser);
        when(
          () => mockGetMyRoles(),
        ).thenAnswer((_) async => const ApiResult.success(['pharmacist']));
        when(
          () => mockSignOut(),
        ).thenAnswer((_) async => const ApiResult.success(null));
      },
      build: () => AuthCubit(
        observeAuthStateUseCase: mockObserveAuthState,
        signOutUseCase: mockSignOut,
        getMyRolesUseCase: mockGetMyRoles,
        registrationDraftStore: mockDraftStore,
      ),
      act: (cubit) => cubit.signOut(),
      verify: (_) {
        verify(() => mockSignOut()).called(1);
      },
    );

    blocTest<AuthCubit, AuthState>(
      'does not emit premature state on stream emission when registration draft is in flight',
      setUp: () {
        when(() => mockObserveAuthState.currentUser).thenReturn(null);
        when(() => mockDraftStore.hasDraft).thenReturn(true);
      },
      build: () => AuthCubit(
        observeAuthStateUseCase: mockObserveAuthState,
        signOutUseCase: mockSignOut,
        getMyRolesUseCase: mockGetMyRoles,
        registrationDraftStore: mockDraftStore,
      ),
      act: (cubit) {
        authStreamController.add(testUser);
      },
      wait: const Duration(milliseconds: 50),
      expect: () => [],
      verify: (_) {
        verifyNever(() => mockGetMyRoles());
      },
    );
  });
}
