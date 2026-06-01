import 'package:bloc/bloc.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/auth_result.dart';
import '../../domain/usecases/sign_in_providers.dart';

part 'social_auth_event.dart';
part 'social_auth_state.dart';

/// BLoC untuk handle login via Google / Apple / Email.
/// Setelah dapat AuthResult, UI yang akan routing:
/// - PhoneNotVerified → ke phone input page
/// - NewUser → ke signup page
/// - ExistingUser → ke dashboard
class SocialAuthBloc extends Bloc<SocialAuthEvent, SocialAuthState> {
  final SignInWithGoogle signInWithGoogle;
  final SignInWithApple signInWithApple;
  final SignInWithEmail signInWithEmail;

  SocialAuthBloc({
    required this.signInWithGoogle,
    required this.signInWithApple,
    required this.signInWithEmail,
  }) : super(const SocialAuthState()) {
    on<GoogleSignInRequested>(_onGoogle);
    on<AppleSignInRequested>(_onApple);
    on<EmailSignInRequested>(_onEmail);
    on<SocialAuthReset>(_onReset);
  }

  Future<void> _onGoogle(
    GoogleSignInRequested event,
    Emitter<SocialAuthState> emit,
  ) async {
    emit(state.copyWith(status: SocialAuthStatus.loading, method: AuthMethod.google));
    final result = await signInWithGoogle(const NoParams());
    _handleResult(result, emit);
  }

  Future<void> _onApple(
    AppleSignInRequested event,
    Emitter<SocialAuthState> emit,
  ) async {
    emit(state.copyWith(status: SocialAuthStatus.loading, method: AuthMethod.apple));
    final result = await signInWithApple(const NoParams());
    _handleResult(result, emit);
  }

  Future<void> _onEmail(
    EmailSignInRequested event,
    Emitter<SocialAuthState> emit,
  ) async {
    emit(state.copyWith(status: SocialAuthStatus.loading, method: AuthMethod.email));
    final result = await signInWithEmail(SignInWithEmailParams(
      email: event.email,
      password: event.password,
    ));
    _handleResult(result, emit);
  }

  void _handleResult(
    Either<Failure, AuthResult> result,
    Emitter<SocialAuthState> emit,
  ) {
    result.fold(
      (failure) => emit(state.copyWith(
        status: SocialAuthStatus.error,
        errorMessage: failure.message,
      )),
      (authResult) => emit(state.copyWith(
        status: SocialAuthStatus.success,
        result: authResult,
      )),
    );
  }

  void _onReset(SocialAuthReset event, Emitter<SocialAuthState> emit) {
    emit(const SocialAuthState());
  }
}
