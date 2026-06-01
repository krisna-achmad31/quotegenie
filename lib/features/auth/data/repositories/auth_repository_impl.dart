import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/geolocation_service.dart';
import '../../domain/entities/auth_purpose.dart';
import '../../domain/entities/auth_result.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_datasource.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final AuthLocalDataSource localDataSource;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Either<Failure, DetectedCountry>> detectCountry() async {
    try {
      final country = await remoteDataSource.detectCountry();
      return Right(country);
    } catch (e) {
      return Left(LocationFailure(message: 'Failed to detect country: $e'));
    }
  }

  @override
  Future<Either<Failure, Unit>> sendOtp({
    required String phoneNumber,
    required String dialCode,
    required AuthPurpose purpose,
  }) async {
    try {
      await remoteDataSource.sendOtp(
        phoneNumber: phoneNumber,
        dialCode: dialCode,
        purpose: purpose,
      );
      return const Right(unit);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.statusCode));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, AuthResult>> verifyOtp({
    required String phoneNumber,
    required String dialCode,
    required String otp,
    required AuthPurpose purpose,
  }) async {
    try {
      final result = await remoteDataSource.verifyOtp(
        phoneNumber: phoneNumber,
        dialCode: dialCode,
        otp: otp,
        purpose: purpose,
      );

      // Cache HANYA kalau existing user (sukses penuh).
      // AccessDenied / NewUser / PhoneNotVerified TIDAK di-cache karena
      // belum representasi state logged-in.
      if (result is AuthResultExistingUser) {
        await localDataSource.cacheToken(result.authToken);
        await localDataSource.cacheUser(UserModel.fromEntity(result.user));
      }
      return Right(result);
    } on InvalidOtpException catch (e) {
      return Left(OtpFailure(message: e.message));
    } on OtpExpiredException catch (e) {
      return Left(OtpFailure(message: e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.statusCode));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, AuthResult>> signInWithGoogle() async {
    try {
      final result = await remoteDataSource.signInWithGoogle();
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.statusCode));
    } catch (e) {
      return Left(AuthFailure(message: 'Google sign in failed: $e'));
    }
  }

  @override
  Future<Either<Failure, AuthResult>> signInWithApple() async {
    try {
      final result = await remoteDataSource.signInWithApple();
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.statusCode));
    } catch (e) {
      return Left(AuthFailure(message: 'Apple sign in failed: $e'));
    }
  }

  @override
  Future<Either<Failure, AuthResult>> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final result = await remoteDataSource.signInWithEmail(
        email: email,
        password: password,
      );
      return Right(result);
    } on ServerException catch (e) {
      return Left(AuthFailure(message: e.message, code: e.statusCode));
    } catch (e) {
      return Left(AuthFailure(message: 'Email sign in failed: $e'));
    }
  }

  @override
  Future<Either<Failure, User>> completeSignup({
    required String fullName,
    required String phoneNumber,
    required String dialCode,
    required String countryCode,
    String? email,
    String? address,
  }) async {
    try {
      final user = await remoteDataSource.completeSignup(
        fullName: fullName,
        phoneNumber: phoneNumber,
        dialCode: dialCode,
        countryCode: countryCode,
        email: email,
        address: address,
      );
      await localDataSource.cacheUser(user);
      await localDataSource.cacheToken('dummy_token_${user.id}');
      return Right(user);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.statusCode));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> resendOtp({
    required String phoneNumber,
    required String dialCode,
    required AuthPurpose purpose,
  }) async {
    try {
      await remoteDataSource.resendOtp(
        phoneNumber: phoneNumber,
        dialCode: dialCode,
        purpose: purpose,
      );
      return const Right(unit);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.statusCode));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, User?>> getCurrentUser() async {
    try {
      final user = await localDataSource.getCachedUser();
      return Right(user);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> logout() async {
    try {
      await localDataSource.clearAll();
      return const Right(unit);
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }
}
