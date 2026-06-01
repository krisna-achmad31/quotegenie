import 'package:equatable/equatable.dart';

/// Base Failure class. Domain layer NEVER throws Exception — selalu return Failure
/// melalui Either<Failure, T>. Ini supaya UI bisa handle error secara typed.
abstract class Failure extends Equatable {
  final String message;
  final int? code;

  const Failure({required this.message, this.code});

  @override
  List<Object?> get props => [message, code];
}

class ServerFailure extends Failure {
  const ServerFailure({required super.message, super.code});
}

class NetworkFailure extends Failure {
  const NetworkFailure({super.message = 'No internet connection'});
}

class CacheFailure extends Failure {
  const CacheFailure({super.message = 'Cache error occurred'});
}

class AuthFailure extends Failure {
  const AuthFailure({required super.message, super.code});
}

class OtpFailure extends Failure {
  const OtpFailure({required super.message, super.code});
}

class ValidationFailure extends Failure {
  const ValidationFailure({required super.message});
}

class LocationFailure extends Failure {
  const LocationFailure({required super.message});
}

class CountryRestrictionFailure extends Failure {
  const CountryRestrictionFailure({
    super.message = 'You can only operate within your country',
  });
}

/// Unknown / unexpected error fallback
class UnknownFailure extends Failure {
  const UnknownFailure({super.message = 'An unexpected error occurred'});
}
