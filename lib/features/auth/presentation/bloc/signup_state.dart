part of 'signup_bloc.dart';

enum SignupStatus { idle, submitting, success, error }

class SignupState extends Equatable {
  final SignupStatus status;
  final String phoneNumber;
  final String dialCode;
  final String countryCode;
  final String fullName;
  final String? email;
  final String? address;
  final String? profilePhotoPath;
  final String? nameError;
  final String? emailError;
  final String? errorMessage;
  final User? createdUser;

  const SignupState({
    this.status = SignupStatus.idle,
    this.phoneNumber = '',
    this.dialCode = '',
    this.countryCode = '',
    this.fullName = '',
    this.email,
    this.address,
    this.profilePhotoPath,
    this.nameError,
    this.emailError,
    this.errorMessage,
    this.createdUser,
  });

  SignupState copyWith({
    SignupStatus? status,
    String? phoneNumber,
    String? dialCode,
    String? countryCode,
    String? fullName,
    String? email,
    String? address,
    String? profilePhotoPath,
    String? nameError,
    String? emailError,
    String? errorMessage,
    User? createdUser,
  }) {
    return SignupState(
      status: status ?? this.status,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      dialCode: dialCode ?? this.dialCode,
      countryCode: countryCode ?? this.countryCode,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      address: address ?? this.address,
      profilePhotoPath: profilePhotoPath ?? this.profilePhotoPath,
      nameError: nameError,
      emailError: emailError,
      errorMessage: errorMessage,
      createdUser: createdUser ?? this.createdUser,
    );
  }

  bool get isValid =>
      fullName.trim().length >= 2 &&
      nameError == null &&
      emailError == null;

  bool get isSubmitting => status == SignupStatus.submitting;

  @override
  List<Object?> get props => [
        status,
        phoneNumber,
        dialCode,
        countryCode,
        fullName,
        email,
        address,
        profilePhotoPath,
        nameError,
        emailError,
        errorMessage,
        createdUser,
      ];
}
