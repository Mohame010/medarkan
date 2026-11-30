import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/features/auth/domain/entities/auth_user.dart';
import 'package:medarkan/features/auth/domain/usecases/get_my_roles_use_case.dart';
import 'package:medarkan/features/auth/domain/usecases/observe_auth_state_use_case.dart';
import 'package:medarkan/features/auth/domain/usecases/sign_out_use_case.dart';
import 'package:medarkan/features/auth/presentation/cubit/auth_state.dart';
import 'package:medarkan/features/registration/domain/stores/registration_draft_store.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit({
    required ObserveAuthStateUseCase observeAuthStateUseCase,
    required SignOutUseCase signOutUseCase,
    required GetMyRolesUseCase getMyRolesUseCase,
    required RegistrationDraftStore registrationDraftStore,
  }) : _observeAuthStateUseCase = observeAuthStateUseCase,
       _signOutUseCase = signOutUseCase,
       _getMyRolesUseCase = getMyRolesUseCase,
       _registrationDraftStore = registrationDraftStore,
       super(_resolveInitialState(observeAuthStateUseCase.currentUser)) {
    _initAuthListener();
    if (state is Authenticated) {
      refreshRoles();
    }
  }

  final ObserveAuthStateUseCase _observeAuthStateUseCase;
  final SignOutUseCase _signOutUseCase;
  final GetMyRolesUseCase _getMyRolesUseCase;
  final RegistrationDraftStore _registrationDraftStore;
  StreamSubscription<AuthUser?>? _authSubscription;

  static AuthState _resolveInitialState(AuthUser? user) {
    if (user != null) {
      return Authenticated(user: user);
    }
    return const Unauthenticated();
  }

  void _initAuthListener() {
    _authSubscription = _observeAuthStateUseCase().listen((user) async {
      if (isClosed) return;
      if (user != null) {
        // If a registration draft is currently in flight, OtpVerificationCubit will submit
        // the draft and explicitly trigger refreshRoles upon completion.
        if (_registrationDraftStore.hasDraft) {
          return;
        }
        emit(
          Authenticated(
            user: user,
            registrationStatus: RegistrationStatus.resolving,
          ),
        );
        await refreshRoles();
      } else {
        emit(const Unauthenticated());
      }
    });
  }

  Future<bool>? _refreshRolesFuture;

  Future<bool> refreshRoles() {
    final inFlight = _refreshRolesFuture;
    if (inFlight != null) return inFlight;

    final future = _performRefreshRoles();
    _refreshRolesFuture = future;
    return future.whenComplete(() {
      if (identical(_refreshRolesFuture, future)) {
        _refreshRolesFuture = null;
      }
    });
  }

  Future<bool> _performRefreshRoles() async {
    final currentUser = state is Authenticated
        ? (state as Authenticated).user
        : _observeAuthStateUseCase.currentUser;

    if (currentUser == null) return false;

    final existingRoles = state is Authenticated
        ? (state as Authenticated).roles
        : const <String>[];

    final current = Authenticated(
      user: currentUser,
      registrationStatus: RegistrationStatus.resolving,
      roles: existingRoles,
    );
    emit(current);

    final result = await _getMyRolesUseCase();
    if (isClosed) return false;

    if (result.isSuccess) {
      final roles = result.dataOrNull ?? const [];
      if (roles.isNotEmpty) {
        emit(
          current.copyWith(
            registrationStatus: RegistrationStatus.complete,
            roles: roles,
            roleErrorMessage: () => null,
          ),
        );
        return true;
      } else {
        emit(
          current.copyWith(
            registrationStatus: RegistrationStatus.incomplete,
            roles: const [],
            roleErrorMessage: () => null,
          ),
        );
        return false;
      }
    } else {
      emit(
        current.copyWith(
          registrationStatus: RegistrationStatus.error,
          roleErrorMessage: () =>
              result.failureOrNull?.message ?? 'Failed to load roles',
        ),
      );
      return false;
    }
  }

  Future<void> signOut() async {
    await _signOutUseCase();
  }

  @override
  Future<void> close() {
    _authSubscription?.cancel();
    return super.close();
  }
}
