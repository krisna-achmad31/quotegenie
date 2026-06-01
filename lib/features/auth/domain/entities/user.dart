import 'package:equatable/equatable.dart';

import '../../../dealership/domain/entities/dealership_profile.dart';
import '../../../salesman/domain/entities/salesman_profile.dart';

/// User role enum — multi-role app butuh ini di root.
enum UserRole {
  customer,
  dealershipOwner,
  salesman,
  admin,
  unknown,
}

extension UserRoleX on UserRole {
  String get displayName {
    switch (this) {
      case UserRole.customer:
        return 'Customer';
      case UserRole.dealershipOwner:
        return 'Dealership Owner';
      case UserRole.salesman:
        return 'Salesman';
      case UserRole.admin:
        return 'Admin';
      case UserRole.unknown:
        return 'Unknown';
    }
  }

  static UserRole fromString(String? value) {
    switch (value?.toLowerCase()) {
      case 'customer':
        return UserRole.customer;
      case 'dealership_owner':
      case 'dealership':
        return UserRole.dealershipOwner;
      case 'salesman':
        return UserRole.salesman;
      case 'admin':
        return UserRole.admin;
      default:
        return UserRole.unknown;
    }
  }
}

/// Root User entity. Multi-role aware via composition:
/// - [dealershipProfile] hanya non-null kalau role == dealershipOwner
/// - [salesmanProfile] hanya non-null kalau role == salesman
/// - Customer & Admin tidak butuh profile tambahan
class User extends Equatable {
  final String id;
  final String fullName;
  final String phoneNumber;
  final String? email;
  final String? profilePhotoUrl;
  final String? address;
  final UserRole role;
  final String countryCode;
  final String dialCode;
  final bool isPhoneVerified;
  final bool isEmailVerified;
  final DateTime createdAt;

  // Role-specific profiles (composition)
  final DealershipProfile? dealershipProfile;
  final SalesmanProfile? salesmanProfile;

  const User({
    required this.id,
    required this.fullName,
    required this.phoneNumber,
    required this.role,
    required this.countryCode,
    required this.dialCode,
    required this.isPhoneVerified,
    required this.createdAt,
    this.email,
    this.profilePhotoUrl,
    this.address,
    this.isEmailVerified = false,
    this.dealershipProfile,
    this.salesmanProfile,
  });

  /// Convenience: bisa login berdasar role-specific status?
  /// - Customer & Admin: selalu bisa (asal phone verified)
  /// - Dealer: harus approved
  /// - Salesman: harus active & parent dealership approved
  bool get canAccessDashboard {
    if (!isPhoneVerified) return false;
    switch (role) {
      case UserRole.customer:
      case UserRole.admin:
        return true;
      case UserRole.dealershipOwner:
        return dealershipProfile?.canLogin ?? false;
      case UserRole.salesman:
        return salesmanProfile?.canLogin ?? false;
      case UserRole.unknown:
        return false;
    }
  }

  User copyWith({
    String? id,
    String? fullName,
    String? phoneNumber,
    String? email,
    String? profilePhotoUrl,
    String? address,
    UserRole? role,
    String? countryCode,
    String? dialCode,
    bool? isPhoneVerified,
    bool? isEmailVerified,
    DateTime? createdAt,
    DealershipProfile? dealershipProfile,
    SalesmanProfile? salesmanProfile,
  }) {
    return User(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      profilePhotoUrl: profilePhotoUrl ?? this.profilePhotoUrl,
      address: address ?? this.address,
      role: role ?? this.role,
      countryCode: countryCode ?? this.countryCode,
      dialCode: dialCode ?? this.dialCode,
      isPhoneVerified: isPhoneVerified ?? this.isPhoneVerified,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
      createdAt: createdAt ?? this.createdAt,
      dealershipProfile: dealershipProfile ?? this.dealershipProfile,
      salesmanProfile: salesmanProfile ?? this.salesmanProfile,
    );
  }

  @override
  List<Object?> get props => [
        id,
        fullName,
        phoneNumber,
        email,
        profilePhotoUrl,
        address,
        role,
        countryCode,
        dialCode,
        isPhoneVerified,
        isEmailVerified,
        createdAt,
        dealershipProfile,
        salesmanProfile,
      ];
}
