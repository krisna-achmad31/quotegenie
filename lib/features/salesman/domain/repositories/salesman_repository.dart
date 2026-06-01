import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/salesman.dart';

/// Repository untuk Dealer mengelola Salesmen di bawahnya.
abstract class SalesmanRepository {
  /// Get all salesmen di bawah dealer ini.
  Future<Either<Failure, List<Salesman>>> getSalesmen({
    required String dealershipId,
  });

  /// Add new salesman. Mengirim invitation OTP juga di flow ini.
  Future<Either<Failure, Salesman>> addSalesman({
    required String dealershipId,
    required String fullName,
    required String phoneNumber,
    required String dialCode,
    required String countryCode,
    String? email,
  });

  /// Update salesman (edit name/email).
  Future<Either<Failure, Salesman>> updateSalesman({
    required String salesmanId,
    String? fullName,
    String? email,
  });

  /// Toggle active/inactive.
  Future<Either<Failure, Salesman>> toggleSalesmanStatus({
    required String salesmanId,
    required bool activate,
  });

  /// Remove salesman dari dealership.
  Future<Either<Failure, Unit>> removeSalesman({
    required String salesmanId,
  });

  /// Resend invitation OTP (kalau salesman belum activate).
  Future<Either<Failure, Unit>> resendInvitation({
    required String salesmanId,
  });
}
