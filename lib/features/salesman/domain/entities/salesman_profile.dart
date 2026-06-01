import 'package:equatable/equatable.dart';

/// Status salesman. Berbeda dari DealershipStatus karena tergantung ke 2 hal:
/// 1. Status salesman sendiri (active/inactive)
/// 2. Status dealership induknya (harus approved)
///
/// Business rule: salesman bisa login HANYA jika
/// - salesman.isActive == true
/// - parent dealership.status == approved
enum SalesmanStatus {
  pendingActivation,   // Sudah ditambah dealer, OTP belum verified
  active,              // Bisa login
  inactive,            // Di-disable oleh dealer
  removed,             // Dihapus dari dealership
  unknown,
}

extension SalesmanStatusX on SalesmanStatus {
  bool get canLogin => this == SalesmanStatus.active;

  String get displayName {
    switch (this) {
      case SalesmanStatus.pendingActivation:
        return 'Pending Activation';
      case SalesmanStatus.active:
        return 'Active';
      case SalesmanStatus.inactive:
        return 'Inactive';
      case SalesmanStatus.removed:
        return 'Removed';
      case SalesmanStatus.unknown:
        return 'Unknown';
    }
  }

  String get accessDeniedMessage {
    switch (this) {
      case SalesmanStatus.pendingActivation:
        return 'Your account is not yet activated.\nPlease verify the OTP sent by your dealership.';
      case SalesmanStatus.inactive:
        return 'Your account has been deactivated.\nPlease contact your dealership owner.';
      case SalesmanStatus.removed:
        return 'You are no longer associated with any dealership.';
      case SalesmanStatus.active:
        return '';
      case SalesmanStatus.unknown:
        return 'You are not associated with any\nactive dealership or your account is inactive.';
    }
  }

  static SalesmanStatus fromString(String? value) {
    switch (value?.toLowerCase()) {
      case 'pending_activation':
      case 'pending':
        return SalesmanStatus.pendingActivation;
      case 'active':
        return SalesmanStatus.active;
      case 'inactive':
        return SalesmanStatus.inactive;
      case 'removed':
        return SalesmanStatus.removed;
      default:
        return SalesmanStatus.unknown;
    }
  }
}

/// SalesmanProfile — data spesifik untuk role Salesman.
class SalesmanProfile extends Equatable {
  final String id;
  final String salesmanCode;             // contoh "SM1001"
  final String parentDealershipId;
  final String parentDealershipName;     // denormalized untuk display cepat
  final SalesmanStatus status;
  final int quotesSent;
  final int responsesReceived;
  final int dealsWon;
  final double conversionRate;
  final DateTime? activatedAt;

  const SalesmanProfile({
    required this.id,
    required this.salesmanCode,
    required this.parentDealershipId,
    required this.parentDealershipName,
    required this.status,
    this.quotesSent = 0,
    this.responsesReceived = 0,
    this.dealsWon = 0,
    this.conversionRate = 0.0,
    this.activatedAt,
  });

  bool get canLogin => status.canLogin;

  @override
  List<Object?> get props => [
        id,
        salesmanCode,
        parentDealershipId,
        parentDealershipName,
        status,
        quotesSent,
        responsesReceived,
        dealsWon,
        conversionRate,
        activatedAt,
      ];
}
