part of 'social_auth_bloc.dart';

sealed class SocialAuthEvent extends Equatable {
  const SocialAuthEvent();

  @override
  List<Object?> get props => [];
}

class GoogleSignInRequested extends SocialAuthEvent {
  const GoogleSignInRequested();
}

class AppleSignInRequested extends SocialAuthEvent {
  const AppleSignInRequested();
}

class EmailSignInRequested extends SocialAuthEvent {
  final String email;
  final String password;
  const EmailSignInRequested({required this.email, required this.password});

  @override
  List<Object?> get props => [email, password];
}

class SocialAuthReset extends SocialAuthEvent {
  const SocialAuthReset();
}
