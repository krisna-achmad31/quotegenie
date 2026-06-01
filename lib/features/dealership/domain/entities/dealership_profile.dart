import 'package:equatable/equatable.dart';

/// Status approval dealership. Diset oleh admin di admin panel.
/// Login flow akan cek status ini sebagai GATE setelah OTP verified.
enum DealershipStatus {
  pending,      // Baru daftar, nunggu admin approve
  approved,     // Bisa login & operasi normal
  rejected,     // Ditolak admin
  suspended,    // Dibekukan sementara
  unknown,
}

extension DealershipStatusX on DealershipStatus {
  bool get canLogin => this == DealershipStatus.approved;

  String get displayName {
    switch (this) {
      case DealershipStatus.pending:
        return 'Pending Approval';
      case DealershipStatus.approved:
        return 'Approved & Active';
      case DealershipStatus.rejected:
        return 'Rejected';
      case DealershipStatus.suspended:
        return 'Suspended';
      case DealershipStatus.unknown:
        return 'Unknown';
    }
  }

  String get accessDeniedMessage {
    switch (this) {
      case DealershipStatus.pending:
        return 'Your dealership is pending approval.\nPlease contact admin.';
      case DealershipStatus.rejected:
        return 'Your dealership application was rejected.\nPlease contact admin for details.';
      case DealershipStatus.suspended:
        return 'Your dealership account is suspended.\nPlease contact admin.';
      case DealershipStatus.approved:
        return ''; // Tidak akan ditampilkan kalau approved
      case DealershipStatus.unknown:
        return 'Account status unknown. Please contact admin.';
    }
  }

  static DealershipStatus fromString(String? value) {
    switch (value?.toLowerCase()) {
      case 'pending':
        return DealershipStatus.pending;
      case 'approved':
      case 'active':
        return DealershipStatus.approved;
      case 'rejected':
        return DealershipStatus.rejected;
      case 'suspended':
        return DealershipStatus.suspended;
      default:
        return DealershipStatus.unknown;
    }
  }
}

/// DealershipProfile — data spesifik untuk role Dealership Owner.
/// Attached ke User entity sebagai komposisi (optional).
class DealershipProfile extends Equatable {
  final String id;
  final String dealershipName;         // contoh: "Sunshine Motors"
  final String? dealershipLogoUrl;
  final String? dealershipAddress;
  final String? city;
  final String? state;
  final DealershipStatus status;
  final int activeSalesmenCount;
  final int totalQuotesSent;
  final int pendingRequestsCount;
  final DateTime? approvedAt;

  const DealershipProfile({
    required this.id,
    required this.dealershipName,
    required this.status,
    this.dealershipLogoUrl,
    this.dealershipAddress,
    this.city,
    this.state,
    this.activeSalesmenCount = 0,
    this.totalQuotesSent = 0,
    this.pendingRequestsCount = 0,
    this.approvedAt,
  });

  bool get canLogin => status.canLogin;

  @override
  List<Object?> get props => [
        id,
        dealershipName,
        dealershipLogoUrl,
        dealershipAddress,
        city,
        state,
        status,
        activeSalesmenCount,
        totalQuotesSent,
        pendingRequestsCount,
        approvedAt,
      ];
}
