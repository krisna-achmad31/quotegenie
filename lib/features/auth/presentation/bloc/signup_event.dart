part of 'signup_bloc.dart';

sealed class SignupEvent extends Equatable {
  const SignupEvent();

  @override
  List<Object?> get props => [];
}

class SignupInitialized extends SignupEvent {
  final String phoneNumber;
  final String dialCode;
  final String countryCode;
  final String? prefilledName;
  final String? prefilledEmail;

  const SignupInitialized({
    required this.phoneNumber,
    required this.dialCode,
    required this.countryCode,
    this.prefilledName,
    this.prefilledEmail,
  });

  @override
  List<Object?> get props =>
      [phoneNumber, dialCode, countryCode, prefilledName, prefilledEmail];
}

class SignupNameChanged extends SignupEvent {
  final String name;
  const SignupNameChanged(this.name);

  @override
  List<Object?> get props => [name];
}

class SignupEmailChanged extends SignupEvent {
  final String email;
  const SignupEmailChanged(this.email);

  @override
  List<Object?> get props => [email];
}

class SignupAddressChanged extends SignupEvent {
  final String address;
  const SignupAddressChanged(this.address);

  @override
  List<Object?> get props => [address];
}

class SignupProfilePhotoChanged extends SignupEvent {
  final String? path;
  const SignupProfilePhotoChanged(this.path);

  @override
  List<Object?> get props => [path];
}

class SignupSubmitted extends SignupEvent {
  const SignupSubmitted();
}
