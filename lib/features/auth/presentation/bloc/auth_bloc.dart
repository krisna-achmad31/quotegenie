import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/user.dart';
import '../../domain/usecases/auth_actions.dart';

part 'auth_event.dart';
part 'auth_state.dart';

/// Root AuthBloc. Provider di MaterialApp level (di main.dart).
/// Listen ke ini di root supaya bisa redirect ke Login / Dashboard sesuai status.
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final GetCurrentUser getCurrentUser;
  final Logout logoutUseCase;

  AuthBloc({
    required this.getCurrentUser,
    required this.logoutUseCase,
  }) : super(const AuthInitial()) {
    on<AuthCheckRequested>(_onCheckRequested);
    on<AuthUserAuthenticated>(_onUserAuthenticated);
    on<AuthLogoutRequested>(_onLogoutRequested);
  }

  Future<void> _onCheckRequested(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    final result = await getCurrentUser(const NoParams());
    result.fold(
      (failure) => emit(const AuthUnauthenticated()),
      (user) {
        if (user == null) {
          emit(const AuthUnauthenticated());
        } else {
          emit(AuthAuthenticated(user: user));
        }
      },
    );
  }

  void _onUserAuthenticated(
    AuthUserAuthenticated event,
    Emitter<AuthState> emit,
  ) {
    emit(AuthAuthenticated(user: event.user));
  }

  Future<void> _onLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    await logoutUseCase(const NoParams());
    emit(const AuthUnauthenticated());
  }
}
