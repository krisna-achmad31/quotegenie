import '../../../dealership/domain/entities/dealership_profile.dart';
import '../../../salesman/domain/entities/salesman_profile.dart';
import '../../domain/entities/user.dart';

/// UserModel — bridge antara User entity (domain) dan JSON (data).
/// Sekarang juga handle nested DealershipProfile & SalesmanProfile.
class UserModel extends User {
  const UserModel({
    required super.id,
    required super.fullName,
    required super.phoneNumber,
    required super.role,
    required super.countryCode,
    required super.dialCode,
    required super.isPhoneVerified,
    required super.createdAt,
    super.email,
    super.profilePhotoUrl,
    super.address,
    super.isEmailVerified,
    super.dealershipProfile,
    super.salesmanProfile,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      fullName: json['full_name'] as String? ?? '',
      phoneNumber: json['phone_number'] as String,
      email: json['email'] as String?,
      profilePhotoUrl: json['profile_photo_url'] as String?,
      address: json['address'] as String?,
      role: UserRoleX.fromString(json['role'] as String?),
      countryCode: json['country_code'] as String? ?? 'IN',
      dialCode: json['dial_code'] as String? ?? '+91',
      isPhoneVerified: json['is_phone_verified'] as bool? ?? false,
      isEmailVerified: json['is_email_verified'] as bool? ?? false,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
      dealershipProfile: json['dealership_profile'] != null
          ? _dealershipFromJson(
              json['dealership_profile'] as Map<String, dynamic>)
          : null,
      salesmanProfile: json['salesman_profile'] != null
          ? _salesmanFromJson(json['salesman_profile'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'phone_number': phoneNumber,
      'email': email,
      'profile_photo_url': profilePhotoUrl,
      'address': address,
      'role': role.name,
      'country_code': countryCode,
      'dial_code': dialCode,
      'is_phone_verified': isPhoneVerified,
      'is_email_verified': isEmailVerified,
      'created_at': createdAt.toIso8601String(),
      if (dealershipProfile != null)
        'dealership_profile': _dealershipToJson(dealershipProfile!),
      if (salesmanProfile != null)
        'salesman_profile': _salesmanToJson(salesmanProfile!),
    };
  }

  factory UserModel.fromEntity(User user) {
    return UserModel(
      id: user.id,
      fullName: user.fullName,
      phoneNumber: user.phoneNumber,
      email: user.email,
      profilePhotoUrl: user.profilePhotoUrl,
      address: user.address,
      role: user.role,
      countryCode: user.countryCode,
      dialCode: user.dialCode,
      isPhoneVerified: user.isPhoneVerified,
      isEmailVerified: user.isEmailVerified,
      createdAt: user.createdAt,
      dealershipProfile: user.dealershipProfile,
      salesmanProfile: user.salesmanProfile,
    );
  }
}

// ===== Nested JSON helpers (kept local for now; Phase 2 → freezed) =====

DealershipProfile _dealershipFromJson(Map<String, dynamic> j) {
  return DealershipProfile(
    id: j['id'] as String,
    dealershipName: j['dealership_name'] as String,
    dealershipLogoUrl: j['logo_url'] as String?,
    dealershipAddress: j['address'] as String?,
    city: j['city'] as String?,
    state: j['state'] as String?,
    status: DealershipStatusX.fromString(j['status'] as String?),
    activeSalesmenCount: j['active_salesmen_count'] as int? ?? 0,
    totalQuotesSent: j['total_quotes_sent'] as int? ?? 0,
    pendingRequestsCount: j['pending_requests_count'] as int? ?? 0,
    approvedAt: j['approved_at'] != null
        ? DateTime.parse(j['approved_at'] as String)
        : null,
  );
}

Map<String, dynamic> _dealershipToJson(DealershipProfile d) {
  return {
    'id': d.id,
    'dealership_name': d.dealershipName,
    'logo_url': d.dealershipLogoUrl,
    'address': d.dealershipAddress,
    'city': d.city,
    'state': d.state,
    'status': d.status.name,
    'active_salesmen_count': d.activeSalesmenCount,
    'total_quotes_sent': d.totalQuotesSent,
    'pending_requests_count': d.pendingRequestsCount,
    'approved_at': d.approvedAt?.toIso8601String(),
  };
}

SalesmanProfile _salesmanFromJson(Map<String, dynamic> j) {
  return SalesmanProfile(
    id: j['id'] as String,
    salesmanCode: j['salesman_code'] as String,
    parentDealershipId: j['parent_dealership_id'] as String,
    parentDealershipName: j['parent_dealership_name'] as String,
    status: SalesmanStatusX.fromString(j['status'] as String?),
    quotesSent: j['quotes_sent'] as int? ?? 0,
    responsesReceived: j['responses_received'] as int? ?? 0,
    dealsWon: j['deals_won'] as int? ?? 0,
    conversionRate: (j['conversion_rate'] as num?)?.toDouble() ?? 0.0,
    activatedAt: j['activated_at'] != null
        ? DateTime.parse(j['activated_at'] as String)
        : null,
  );
}

Map<String, dynamic> _salesmanToJson(SalesmanProfile s) {
  return {
    'id': s.id,
    'salesman_code': s.salesmanCode,
    'parent_dealership_id': s.parentDealershipId,
    'parent_dealership_name': s.parentDealershipName,
    'status': s.status.name,
    'quotes_sent': s.quotesSent,
    'responses_received': s.responsesReceived,
    'deals_won': s.dealsWon,
    'conversion_rate': s.conversionRate,
    'activated_at': s.activatedAt?.toIso8601String(),
  };
}
