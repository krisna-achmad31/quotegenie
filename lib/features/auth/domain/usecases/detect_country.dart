import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/geolocation_service.dart';
import '../repositories/auth_repository.dart';

class DetectCountry implements UseCase<DetectedCountry, NoParams> {
  final AuthRepository repository;

  DetectCountry(this.repository);

  @override
  Future<Either<Failure, DetectedCountry>> call(NoParams params) {
    return repository.detectCountry();
  }
}
