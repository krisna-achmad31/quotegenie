import '../../domain/entities/salesman.dart';
import '../../domain/entities/salesman_profile.dart';

class SalesmanModel extends Salesman {
  const SalesmanModel({
    required super.id,
    required super.salesmanCode,
    required super.fullName,
    required super.phoneNumber,
    required super.dialCode,
    required super.countryCode,
    required super.status,
    required super.addedAt,
    super.email,
    super.profilePhotoUrl,
    super.quotesSent,
    super.responsesReceived,
    super.dealsWon,
    super.activatedAt,
  });

  factory SalesmanModel.fromJson(Map<String, dynamic> j) {
    return SalesmanModel(
      id: j['id'] as String,
      salesmanCode: j['salesman_code'] as String,
      fullName: j['full_name'] as String,
      phoneNumber: j['phone_number'] as String,
      dialCode: j['dial_code'] as String,
      countryCode: j['country_code'] as String,
      email: j['email'] as String?,
      profilePhotoUrl: j['profile_photo_url'] as String?,
      status: SalesmanStatusX.fromString(j['status'] as String?),
      quotesSent: j['quotes_sent'] as int? ?? 0,
      responsesReceived: j['responses_received'] as int? ?? 0,
      dealsWon: j['deals_won'] as int? ?? 0,
      addedAt: DateTime.parse(j['added_at'] as String),
      activatedAt: j['activated_at'] != null
          ? DateTime.parse(j['activated_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'salesman_code': salesmanCode,
        'full_name': fullName,
        'phone_number': phoneNumber,
        'dial_code': dialCode,
        'country_code': countryCode,
        'email': email,
        'profile_photo_url': profilePhotoUrl,
        'status': status.name,
        'quotes_sent': quotesSent,
        'responses_received': responsesReceived,
        'deals_won': dealsWon,
        'added_at': addedAt.toIso8601String(),
        'activated_at': activatedAt?.toIso8601String(),
      };
}
