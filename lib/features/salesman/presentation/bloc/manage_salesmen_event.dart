part of 'manage_salesmen_bloc.dart';

sealed class ManageSalesmenEvent extends Equatable {
  const ManageSalesmenEvent();
  @override
  List<Object?> get props => [];
}

class ManageSalesmenLoaded extends ManageSalesmenEvent {
  final String dealershipId;
  const ManageSalesmenLoaded({required this.dealershipId});
  @override
  List<Object?> get props => [dealershipId];
}

class ManageSalesmenRefreshed extends ManageSalesmenEvent {
  const ManageSalesmenRefreshed();
}

class ManageSalesmenSearchChanged extends ManageSalesmenEvent {
  final String query;
  const ManageSalesmenSearchChanged(this.query);
  @override
  List<Object?> get props => [query];
}

class ManageSalesmenStatusToggled extends ManageSalesmenEvent {
  final String salesmanId;
  final bool activate;
  const ManageSalesmenStatusToggled({
    required this.salesmanId,
    required this.activate,
  });
  @override
  List<Object?> get props => [salesmanId, activate];
}

class ManageSalesmenRemoved extends ManageSalesmenEvent {
  final String salesmanId;
  const ManageSalesmenRemoved(this.salesmanId);
  @override
  List<Object?> get props => [salesmanId];
}
