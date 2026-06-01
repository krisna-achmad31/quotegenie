part of 'otp_bloc.dart';

sealed class OtpEvent extends Equatable {
  const OtpEvent();

  @override
  List<Object?> get props => [];
}

class OtpInitialized extends OtpEvent {
  final String phoneNumber;
  final String dialCode;
  final AuthPurpose purpose;
  const OtpInitialized({
    required this.phoneNumber,
    required this.dialCode,
    this.purpose = AuthPurpose.customerLogin,
  });

  @override
  List<Object?> get props => [phoneNumber, dialCode, purpose];
}

class OtpChanged extends OtpEvent {
  final String code;
  const OtpChanged(this.code);

  @override
  List<Object?> get props => [code];
}

class OtpSubmitted extends OtpEvent {
  const OtpSubmitted();
}

class OtpResendRequested extends OtpEvent {
  const OtpResendRequested();
}

class OtpTimerTicked extends OtpEvent {
  final int remainingSeconds;
  const OtpTimerTicked(this.remainingSeconds);

  @override
  List<Object?> get props => [remainingSeconds];
}
