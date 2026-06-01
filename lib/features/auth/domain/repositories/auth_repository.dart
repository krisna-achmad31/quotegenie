import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/utils/geolocation_service.dart';
import '../entities/auth_purpose.dart';
import '../entities/auth_result.dart';
import '../entities/user.dart';

abstract class AuthRepository {
  Future<Either<Failure, DetectedCountry>> detectCountry();

  /// Kirim OTP. Purpose mempengaruhi business rule:
  /// - customerLogin: kirim ke nomor apapun (kalau new, akan di-signup nanti)
  /// - dealerLogin  : cek dulu apakah nomor ter-register sebagai dealer
  /// - salesmanLogin: cek apakah nomor ter-add oleh dealer
  Future<Either<Failure, Unit>> sendOtp({
    required String phoneNumber,
    required String dialCode,
    required AuthPurpose purpose,
  });

  /// Verify OTP — return AuthResult yang sudah branch berdasar purpose:
  /// - customerLogin → NewUser | ExistingUser
  /// - dealerLogin   → AccessDenied | ExistingUser
  /// - salesmanLogin → AccessDenied | ExistingUser
  /// - salesmanActivation → ExistingUser (setelah aktivasi sukses)
  Future<Either<Failure, AuthResult>> verifyOtp({
    required String phoneNumber,
    required String dialCode,
    required String otp,
    required AuthPurpose purpose,
  });

  // Customer-only social sign-in
  Future<Either<Failure, AuthResult>> signInWithGoogle();
  Future<Either<Failure, AuthResult>> signInWithApple();
  Future<Either<Failure, AuthResult>> signInWithEmail({
    required String email,
    required String password,
  });

  Future<Either<Failure, User>> completeSignup({
    required String fullName,
    required String phoneNumber,
    required String dialCode,
    required String countryCode,
    String? email,
    String? address,
  });

  Future<Either<Failure, Unit>> resendOtp({
    required String phoneNumber,
    required String dialCode,
    required AuthPurpose purpose,
  });

  Future<Either<Failure, User?>> getCurrentUser();
  Future<Either<Failure, Unit>> logout();
}
