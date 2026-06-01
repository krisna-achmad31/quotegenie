part of 'social_auth_bloc.dart';

enum SocialAuthStatus { idle, loading, success, error }
enum AuthMethod { none, google, apple, email, phone }

class SocialAuthState extends Equatable {
  final SocialAuthStatus status;
  final AuthMethod method;
  final AuthResult? result;
  final String? errorMessage;

  const SocialAuthState({
    this.status = SocialAuthStatus.idle,
    this.method = AuthMethod.none,
    this.result,
    this.errorMessage,
  });

  SocialAuthState copyWith({
    SocialAuthStatus? status,
    AuthMethod? method,
    AuthResult? result,
    String? errorMessage,
  }) {
    return SocialAuthState(
      status: status ?? this.status,
      method: method ?? this.method,
      result: result ?? this.result,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, method, result, errorMessage];
}
