import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../error/failures.dart';

/// Base UseCase. Setiap use case di domain layer extend ini.
/// Type:
///   - [Type]    : return type kalau sukses
///   - [Params]  : input parameter (pakai NoParams kalau tidak butuh input)
///
/// Contoh:
///   class SendOtp implements UseCase<void, SendOtpParams> { ... }
abstract class UseCase<Type, Params> {
  Future<Either<Failure, Type>> call(Params params);
}

/// Untuk use case yang tidak butuh input
class NoParams extends Equatable {
  const NoParams();
  @override
  List<Object?> get props => [];
}
