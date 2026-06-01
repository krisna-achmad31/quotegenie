import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/auth_purpose.dart';
import '../entities/user.dart';
import '../repositories/auth_repository.dart';

class CompleteSignup implements UseCase<User, CompleteSignupParams> {
  final AuthRepository repository;
  CompleteSignup(this.repository);

  @override
  Future<Either<Failure, User>> call(CompleteSignupParams params) {
    return repository.completeSignup(
      fullName: params.fullName,
      phoneNumber: params.phoneNumber,
      dialCode: params.dialCode,
      countryCode: params.countryCode,
      email: params.email,
      address: params.address,
    );
  }
}

class CompleteSignupParams extends Equatable {
  final String fullName;
  final String phoneNumber;
  final String dialCode;
  final String countryCode;
  final String? email;
  final String? address;

  const CompleteSignupParams({
    required this.fullName,
    required this.phoneNumber,
    required this.dialCode,
    required this.countryCode,
    this.email,
    this.address,
  });

  @override
  List<Object?> get props =>
      [fullName, phoneNumber, dialCode, countryCode, email, address];
}

class ResendOtp implements UseCase<Unit, ResendOtpParams> {
  final AuthRepository repository;
  ResendOtp(this.repository);

  @override
  Future<Either<Failure, Unit>> call(ResendOtpParams params) {
    return repository.resendOtp(
      phoneNumber: params.phoneNumber,
      dialCode: params.dialCode,
      purpose: params.purpose,
    );
  }
}

class ResendOtpParams extends Equatable {
  final String phoneNumber;
  final String dialCode;
  final AuthPurpose purpose;

  const ResendOtpParams({
    required this.phoneNumber,
    required this.dialCode,
    required this.purpose,
  });

  @override
  List<Object?> get props => [phoneNumber, dialCode, purpose];
}

class GetCurrentUser implements UseCase<User?, NoParams> {
  final AuthRepository repository;
  GetCurrentUser(this.repository);

  @override
  Future<Either<Failure, User?>> call(NoParams params) {
    return repository.getCurrentUser();
  }
}

class Logout implements UseCase<Unit, NoParams> {
  final AuthRepository repository;
  Logout(this.repository);

  @override
  Future<Either<Failure, Unit>> call(NoParams params) {
    return repository.logout();
  }
}
