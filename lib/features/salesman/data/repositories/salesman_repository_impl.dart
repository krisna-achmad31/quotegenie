import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/salesman.dart';
import '../../domain/repositories/salesman_repository.dart';
import '../datasources/salesman_remote_datasource.dart';

class SalesmanRepositoryImpl implements SalesmanRepository {
  final SalesmanRemoteDataSource remote;
  SalesmanRepositoryImpl({required this.remote});

  @override
  Future<Either<Failure, List<Salesman>>> getSalesmen({
    required String dealershipId,
  }) async {
    try {
      final list = await remote.getSalesmen(dealershipId);
      return Right(list);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.statusCode));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Salesman>> addSalesman({
    required String dealershipId,
    required String fullName,
    required String phoneNumber,
    required String dialCode,
    required String countryCode,
    String? email,
  }) async {
    try {
      final sm = await remote.addSalesman(
        dealershipId: dealershipId,
        fullName: fullName,
        phoneNumber: phoneNumber,
        dialCode: dialCode,
        countryCode: countryCode,
        email: email,
      );
      return Right(sm);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.statusCode));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Salesman>> updateSalesman({
    required String salesmanId,
    String? fullName,
    String? email,
  }) async {
    // Phase 1: belum dipakai
    return Left(const ServerFailure(message: 'Not implemented in Phase 1'));
  }

  @override
  Future<Either<Failure, Salesman>> toggleSalesmanStatus({
    required String salesmanId,
    required bool activate,
  }) async {
    try {
      final sm = await remote.toggleStatus(salesmanId, activate);
      return Right(sm);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.statusCode));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> removeSalesman({
    required String salesmanId,
  }) async {
    try {
      await remote.removeSalesman(salesmanId);
      return const Right(unit);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.statusCode));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> resendInvitation({
    required String salesmanId,
  }) async {
    try {
      await remote.resendInvitation(salesmanId);
      return const Right(unit);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.statusCode));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }
}
