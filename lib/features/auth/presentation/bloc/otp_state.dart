part of 'otp_bloc.dart';

enum OtpStatus { idle, verifying, verified, resending, error }

class OtpState extends Equatable {
  final OtpStatus status;
  final String phoneNumber;
  final String dialCode;
  final AuthPurpose purpose;
  final String code;
  final String? otpError;
  final String? errorMessage;
  final int remainingSeconds;
  final AuthResult? authResult;

  const OtpState({
    this.status = OtpStatus.idle,
    this.phoneNumber = '',
    this.dialCode = '',
    this.purpose = AuthPurpose.customerLogin,
    this.code = '',
    this.otpError,
    this.errorMessage,
    this.remainingSeconds = 0,
    this.authResult,
  });

  OtpState copyWith({
    OtpStatus? status,
    String? phoneNumber,
    String? dialCode,
    AuthPurpose? purpose,
    String? code,
    String? otpError,
    String? errorMessage,
    int? remainingSeconds,
    AuthResult? authResult,
  }) {
    return OtpState(
      status: status ?? this.status,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      dialCode: dialCode ?? this.dialCode,
      purpose: purpose ?? this.purpose,
      code: code ?? this.code,
      otpError: otpError,
      errorMessage: errorMessage,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      authResult: authResult ?? this.authResult,
    );
  }

  bool get canResend => remainingSeconds == 0 && status != OtpStatus.resending;

  String get resendLabel {
    if (remainingSeconds == 0) return 'Resend OTP';
    final m = (remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (remainingSeconds % 60).toString().padLeft(2, '0');
    return 'Resend OTP ($m:$s)';
  }

  @override
  List<Object?> get props => [
        status,
        phoneNumber,
        dialCode,
        purpose,
        code,
        otpError,
        errorMessage,
        remainingSeconds,
        authResult,
      ];
}
