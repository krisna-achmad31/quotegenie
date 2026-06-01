import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/auth_purpose.dart';
import '../repositories/auth_repository.dart';

class SendOtp implements UseCase<Unit, SendOtpParams> {
  final AuthRepository repository;

  SendOtp(this.repository);

  @override
  Future<Either<Failure, Unit>> call(SendOtpParams params) {
    return repository.sendOtp(
      phoneNumber: params.phoneNumber,
      dialCode: params.dialCode,
      purpose: params.purpose,
    );
  }
}

class SendOtpParams extends Equatable {
  final String phoneNumber;
  final String dialCode;
  final AuthPurpose purpose;

  const SendOtpParams({
    required this.phoneNumber,
    required this.dialCode,
    required this.purpose,
  });

  @override
  List<Object?> get props => [phoneNumber, dialCode, purpose];
}
