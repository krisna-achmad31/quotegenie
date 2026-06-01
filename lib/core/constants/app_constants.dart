/// App-wide constants. Single source of truth.
/// Hindari hardcoded string scattered di codebase.
class AppConstants {
  AppConstants._();

  // App identity
  static const String appName = 'QuoteGenie';
  static const String appTagline = 'Smart Quote Requests. Better Connections. Faster Deals.';

  // OTP
  static const int otpLength = 6;
  static const int otpResendCooldownSeconds = 30;
  static const int otpExpiryMinutes = 5;

  // Phone validation (min/max digit per country bisa ditambahkan nanti)
  static const int phoneMinDigits = 7;
  static const int phoneMaxDigits = 15;

  // Network (untuk nanti)
  static const int connectionTimeoutSeconds = 30;
  static const int receiveTimeoutSeconds = 30;

  // Storage keys
  static const String keyAuthToken = 'auth_token';
  static const String keyUserId = 'user_id';
  static const String keyUserRole = 'user_role';
  static const String keyIsFirstLaunch = 'is_first_launch';
}

class ApiPaths {
  ApiPaths._();
  static const String baseUrl = 'https://api.quotegenie.com'; // dummy, ganti nanti
  static const String sendOtp = '/auth/otp/send';
  static const String verifyOtp = '/auth/otp/verify';
  static const String googleSignIn = '/auth/google';
  static const String appleSignIn = '/auth/apple';
  static const String emailLogin = '/auth/email';
  static const String signup = '/auth/signup';
}
