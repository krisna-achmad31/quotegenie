/// Exception di data layer. Akan di-catch oleh repository dan diubah jadi Failure.
/// Domain & presentation layer TIDAK pernah lihat Exception ini.
class ServerException implements Exception {
  final String message;
  final int? statusCode;
  ServerException({required this.message, this.statusCode});
}

class CacheException implements Exception {
  final String message;
  CacheException({this.message = 'Cache error'});
}

class NetworkException implements Exception {
  final String message;
  NetworkException({this.message = 'Network error'});
}

class InvalidOtpException implements Exception {
  final String message;
  InvalidOtpException({this.message = 'Invalid OTP code'});
}

class OtpExpiredException implements Exception {
  final String message;
  OtpExpiredException({this.message = 'OTP has expired'});
}

class PhoneNotVerifiedException implements Exception {
  final String message;
  PhoneNotVerifiedException({this.message = 'Phone number not verified'});
}

class UserNotFoundException implements Exception {
  final String message;
  UserNotFoundException({this.message = 'User not found'});
}
