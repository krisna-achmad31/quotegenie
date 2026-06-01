part of 'phone_input_bloc.dart';

enum PhoneInputStatus {
  initial,
  detectingCountry,
  ready,
  submitting,
  otpSent,
  error,
}

class PhoneInputState extends Equatable {
  final PhoneInputStatus status;
  final AuthPurpose purpose;
  final DetectedCountry? country;
  final String phoneNumber;
  final String? phoneError;
  final String? errorMessage;

  const PhoneInputState({
    this.status = PhoneInputStatus.initial,
    this.purpose = AuthPurpose.customerLogin,
    this.country,
    this.phoneNumber = '',
    this.phoneError,
    this.errorMessage,
  });

  PhoneInputState copyWith({
    PhoneInputStatus? status,
    AuthPurpose? purpose,
    DetectedCountry? country,
    String? phoneNumber,
    String? phoneError,
    String? errorMessage,
  }) {
    return PhoneInputState(
      status: status ?? this.status,
      purpose: purpose ?? this.purpose,
      country: country ?? this.country,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      phoneError: phoneError,
      errorMessage: errorMessage,
    );
  }

  bool get isValid =>
      phoneError == null && phoneNumber.isNotEmpty && country != null;

  bool get isLoading =>
      status == PhoneInputStatus.detectingCountry ||
      status == PhoneInputStatus.submitting;

  @override
  List<Object?> get props =>
      [status, purpose, country, phoneNumber, phoneError, errorMessage];
}
