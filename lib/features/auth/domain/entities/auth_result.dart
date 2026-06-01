import 'package:equatable/equatable.dart';

import 'user.dart';

/// Hasil dari proses auth. Discriminated union untuk semua flow:
/// - Customer: bisa PhoneNotVerified / NewUser / ExistingUser
/// - Dealer  : bisa AccessDenied (pending/rejected/suspended) / ExistingUser
/// - Salesman: bisa AccessDenied (inactive/removed/not found) / ExistingUser
///
/// UI pattern-match untuk routing.
sealed class AuthResult extends Equatable {
  const AuthResult();

  @override
  List<Object?> get props => [];
}

/// User berhasil sign in via Google/Apple/Email tapi belum verifikasi phone.
/// UI harus arahkan ke phone input + OTP step.
/// HANYA terjadi di customer flow.
class AuthResultPhoneNotVerified extends AuthResult {
  final String? providerEmail;
  final String? providerDisplayName;

  const AuthResultPhoneNotVerified({
    this.providerEmail,
    this.providerDisplayName,
  });

  @override
  List<Object?> get props => [providerEmail, providerDisplayName];
}

/// User baru, perlu lengkapi signup form. HANYA terjadi di customer flow.
class AuthResultNewUser extends AuthResult {
  final String? prefilledName;
  final String? prefilledEmail;
  final String phoneNumber;
  final String countryCode;
  final String dialCode;

  const AuthResultNewUser({
    required this.phoneNumber,
    required this.countryCode,
    required this.dialCode,
    this.prefilledName,
    this.prefilledEmail,
  });

  @override
  List<Object?> get props => [
        prefilledName,
        prefilledEmail,
        phoneNumber,
        countryCode,
        dialCode,
      ];
}

/// User existing, langsung login sukses. Untuk semua role.
class AuthResultExistingUser extends AuthResult {
  final User user;
  final String authToken;

  const AuthResultExistingUser({
    required this.user,
    required this.authToken,
  });

  @override
  List<Object?> get props => [user, authToken];
}

/// Akses ditolak — untuk dealer/salesman yang status-nya tidak qualified.
/// Bawa message & reason agar UI bisa tampilkan AccessDenied screen yang tepat.
class AuthResultAccessDenied extends AuthResult {
  final AccessDeniedReason reason;
  final String message;
  final String? contactInfo;

  const AuthResultAccessDenied({
    required this.reason,
    required this.message,
    this.contactInfo,
  });

  @override
  List<Object?> get props => [reason, message, contactInfo];
}

enum AccessDeniedReason {
  // Dealer-specific
  dealerPendingApproval,
  dealerRejected,
  dealerSuspended,

  // Salesman-specific
  salesmanNotFound,
  salesmanInactive,
  salesmanRemoved,
  salesmanPendingActivation,
  salesmanDealershipNotActive,

  // Generic
  phoneNotRegistered,
  unknownRole,
}
