import 'package:equatable/equatable.dart';

import 'salesman_profile.dart';

/// Salesman entity — representasi salesman yang dimanage oleh dealer.
/// Lebih lightweight dari User (salesman lihat dari sisi dealer).
class Salesman extends Equatable {
  final String id;
  final String salesmanCode;          // SM1001
  final String fullName;
  final String phoneNumber;           // full +dial+number
  final String dialCode;
  final String countryCode;
  final String? email;
  final String? profilePhotoUrl;
  final SalesmanStatus status;
  final int quotesSent;
  final int responsesReceived;
  final int dealsWon;
  final DateTime addedAt;
  final DateTime? activatedAt;

  const Salesman({
    required this.id,
    required this.salesmanCode,
    required this.fullName,
    required this.phoneNumber,
    required this.dialCode,
    required this.countryCode,
    required this.status,
    required this.addedAt,
    this.email,
    this.profilePhotoUrl,
    this.quotesSent = 0,
    this.responsesReceived = 0,
    this.dealsWon = 0,
    this.activatedAt,
  });

  bool get isActive => status == SalesmanStatus.active;

  @override
  List<Object?> get props => [
        id,
        salesmanCode,
        fullName,
        phoneNumber,
        dialCode,
        countryCode,
        email,
        profilePhotoUrl,
        status,
        quotesSent,
        responsesReceived,
        dealsWon,
        addedAt,
        activatedAt,
      ];
}
