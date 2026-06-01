import '../../../../core/utils/geolocation_service.dart';
import '../../domain/entities/auth_purpose.dart';
import '../../domain/entities/auth_result.dart';
import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<DetectedCountry> detectCountry();

  Future<void> sendOtp({
    required String phoneNumber,
    required String dialCode,
    required AuthPurpose purpose,
  });

  Future<AuthResult> verifyOtp({
    required String phoneNumber,
    required String dialCode,
    required String otp,
    required AuthPurpose purpose,
  });

  Future<AuthResult> signInWithGoogle();
  Future<AuthResult> signInWithApple();
  Future<AuthResult> signInWithEmail({
    required String email,
    required String password,
  });

  Future<UserModel> completeSignup({
    required String fullName,
    required String phoneNumber,
    required String dialCode,
    required String countryCode,
    String? email,
    String? address,
  });

  Future<void> resendOtp({
    required String phoneNumber,
    required String dialCode,
    required AuthPurpose purpose,
  });
}
