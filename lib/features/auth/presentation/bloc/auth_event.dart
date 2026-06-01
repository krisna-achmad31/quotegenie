part of 'auth_bloc.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

/// Check status saat app launch (apakah ada cached user/token).
class AuthCheckRequested extends AuthEvent {
  const AuthCheckRequested();
}

/// Dipanggil ketika user berhasil login / signup di flow lain.
class AuthUserAuthenticated extends AuthEvent {
  final User user;
  const AuthUserAuthenticated({required this.user});

  @override
  List<Object?> get props => [user];
}

class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}
