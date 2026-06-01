import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/salesman.dart';
import '../repositories/salesman_repository.dart';

class GetSalesmen implements UseCase<List<Salesman>, GetSalesmenParams> {
  final SalesmanRepository repository;
  GetSalesmen(this.repository);

  @override
  Future<Either<Failure, List<Salesman>>> call(GetSalesmenParams params) {
    return repository.getSalesmen(dealershipId: params.dealershipId);
  }
}

class GetSalesmenParams extends Equatable {
  final String dealershipId;
  const GetSalesmenParams({required this.dealershipId});
  @override
  List<Object?> get props => [dealershipId];
}

class AddSalesman implements UseCase<Salesman, AddSalesmanParams> {
  final SalesmanRepository repository;
  AddSalesman(this.repository);

  @override
  Future<Either<Failure, Salesman>> call(AddSalesmanParams params) {
    return repository.addSalesman(
      dealershipId: params.dealershipId,
      fullName: params.fullName,
      phoneNumber: params.phoneNumber,
      dialCode: params.dialCode,
      countryCode: params.countryCode,
      email: params.email,
    );
  }
}

class AddSalesmanParams extends Equatable {
  final String dealershipId;
  final String fullName;
  final String phoneNumber;
  final String dialCode;
  final String countryCode;
  final String? email;

  const AddSalesmanParams({
    required this.dealershipId,
    required this.fullName,
    required this.phoneNumber,
    required this.dialCode,
    required this.countryCode,
    this.email,
  });

  @override
  List<Object?> get props =>
      [dealershipId, fullName, phoneNumber, dialCode, countryCode, email];
}

class ToggleSalesmanStatus
    implements UseCase<Salesman, ToggleSalesmanStatusParams> {
  final SalesmanRepository repository;
  ToggleSalesmanStatus(this.repository);

  @override
  Future<Either<Failure, Salesman>> call(ToggleSalesmanStatusParams params) {
    return repository.toggleSalesmanStatus(
      salesmanId: params.salesmanId,
      activate: params.activate,
    );
  }
}

class ToggleSalesmanStatusParams extends Equatable {
  final String salesmanId;
  final bool activate;
  const ToggleSalesmanStatusParams({
    required this.salesmanId,
    required this.activate,
  });
  @override
  List<Object?> get props => [salesmanId, activate];
}

class RemoveSalesman implements UseCase<Unit, RemoveSalesmanParams> {
  final SalesmanRepository repository;
  RemoveSalesman(this.repository);

  @override
  Future<Either<Failure, Unit>> call(RemoveSalesmanParams params) {
    return repository.removeSalesman(salesmanId: params.salesmanId);
  }
}

class RemoveSalesmanParams extends Equatable {
  final String salesmanId;
  const RemoveSalesmanParams({required this.salesmanId});
  @override
  List<Object?> get props => [salesmanId];
}

class ResendInvitation implements UseCase<Unit, ResendInvitationParams> {
  final SalesmanRepository repository;
  ResendInvitation(this.repository);

  @override
  Future<Either<Failure, Unit>> call(ResendInvitationParams params) {
    return repository.resendInvitation(salesmanId: params.salesmanId);
  }
}

class ResendInvitationParams extends Equatable {
  final String salesmanId;
  const ResendInvitationParams({required this.salesmanId});
  @override
  List<Object?> get props => [salesmanId];
}
