import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/auth_purpose.dart';
import '../entities/auth_result.dart';
import '../repositories/auth_repository.dart';

class VerifyOtp implements UseCase<AuthResult, VerifyOtpParams> {
  final AuthRepository repository;

  VerifyOtp(this.repository);

  @override
  Future<Either<Failure, AuthResult>> call(VerifyOtpParams params) {
    return repository.verifyOtp(
      phoneNumber: params.phoneNumber,
      dialCode: params.dialCode,
      otp: params.otp,
      purpose: params.purpose,
    );
  }
}

class VerifyOtpParams extends Equatable {
  final String phoneNumber;
  final String dialCode;
  final String otp;
  final AuthPurpose purpose;

  const VerifyOtpParams({
    required this.phoneNumber,
    required this.dialCode,
    required this.otp,
    required this.purpose,
  });

  @override
  List<Object?> get props => [phoneNumber, dialCode, otp, purpose];
}
