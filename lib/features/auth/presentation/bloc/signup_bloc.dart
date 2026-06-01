import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/utils/validators.dart';
import '../../domain/entities/user.dart';
import '../../domain/usecases/auth_actions.dart';

part 'signup_event.dart';
part 'signup_state.dart';

/// BLoC untuk halaman "Complete Your Profile" / Quick Signup.
class SignupBloc extends Bloc<SignupEvent, SignupState> {
  final CompleteSignup completeSignup;

  SignupBloc({required this.completeSignup}) : super(const SignupState()) {
    on<SignupInitialized>(_onInitialized);
    on<SignupNameChanged>(_onNameChanged);
    on<SignupEmailChanged>(_onEmailChanged);
    on<SignupAddressChanged>(_onAddressChanged);
    on<SignupProfilePhotoChanged>(_onPhotoChanged);
    on<SignupSubmitted>(_onSubmitted);
  }

  void _onInitialized(SignupInitialized event, Emitter<SignupState> emit) {
    emit(state.copyWith(
      phoneNumber: event.phoneNumber,
      dialCode: event.dialCode,
      countryCode: event.countryCode,
      fullName: event.prefilledName ?? '',
      email: event.prefilledEmail,
    ));
  }

  void _onNameChanged(SignupNameChanged event, Emitter<SignupState> emit) {
    final error = Validators.fullName(event.name);
    emit(state.copyWith(
      fullName: event.name,
      nameError: error,
      errorMessage: null,
    ));
  }

  void _onEmailChanged(SignupEmailChanged event, Emitter<SignupState> emit) {
    final error = Validators.emailOptional(event.email);
    emit(state.copyWith(
      email: event.email,
      emailError: error,
      errorMessage: null,
    ));
  }

  void _onAddressChanged(
      SignupAddressChanged event, Emitter<SignupState> emit) {
    emit(state.copyWith(address: event.address, errorMessage: null));
  }

  void _onPhotoChanged(
      SignupProfilePhotoChanged event, Emitter<SignupState> emit) {
    emit(state.copyWith(profilePhotoPath: event.path));
  }

  Future<void> _onSubmitted(
    SignupSubmitted event,
    Emitter<SignupState> emit,
  ) async {
    final nameError = Validators.fullName(state.fullName);
    final emailError = Validators.emailOptional(state.email);
    if (nameError != null || emailError != null) {
      emit(state.copyWith(
        nameError: nameError,
        emailError: emailError,
      ));
      return;
    }

    emit(state.copyWith(status: SignupStatus.submitting));
    final result = await completeSignup(CompleteSignupParams(
      fullName: state.fullName.trim(),
      phoneNumber: state.phoneNumber,
      dialCode: state.dialCode,
      countryCode: state.countryCode,
      email: state.email?.isNotEmpty == true ? state.email : null,
      address: state.address?.isNotEmpty == true ? state.address : null,
    ));
    result.fold(
      (failure) => emit(state.copyWith(
        status: SignupStatus.error,
        errorMessage: failure.message,
      )),
      (user) => emit(state.copyWith(
        status: SignupStatus.success,
        createdUser: user,
      )),
    );
  }
}
