/// Centralized validators. Dipakai di form / BLoC / use case.
class Validators {
  Validators._();

  static final RegExp _emailRegex = RegExp(
    r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
  );

  /// Returns null if valid, otherwise error message.
  static String? email(String? value) {
    if (value == null || value.isEmpty) return 'Email is required';
    if (!_emailRegex.hasMatch(value)) return 'Invalid email format';
    return null;
  }

  static String? emailOptional(String? value) {
    if (value == null || value.isEmpty) return null;
    if (!_emailRegex.hasMatch(value)) return 'Invalid email format';
    return null;
  }

  static String? phone(String? value, {int minDigits = 7, int maxDigits = 15}) {
    if (value == null || value.isEmpty) return 'Phone number is required';
    final digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.length < minDigits) return 'Phone number too short';
    if (digits.length > maxDigits) return 'Phone number too long';
    return null;
  }

  static String? otp(String? value, {int length = 6}) {
    if (value == null || value.isEmpty) return 'OTP is required';
    if (value.length != length) return 'OTP must be $length digits';
    if (!RegExp(r'^\d+$').hasMatch(value)) return 'OTP must be numeric';
    return null;
  }

  static String? fullName(String? value) {
    if (value == null || value.trim().isEmpty) return 'Full name is required';
    if (value.trim().length < 2) return 'Name too short';
    return null;
  }

  static String? required(String? value, {String field = 'This field'}) {
    if (value == null || value.trim().isEmpty) return '$field is required';
    return null;
  }
}
