part of 'add_salesman_bloc.dart';

sealed class AddSalesmanEvent extends Equatable {
  const AddSalesmanEvent();
  @override
  List<Object?> get props => [];
}

class AddSalesmanInitialized extends AddSalesmanEvent {
  final String dealershipId;
  final String dialCode;
  final String countryCode;
  const AddSalesmanInitialized({
    required this.dealershipId,
    required this.dialCode,
    required this.countryCode,
  });
  @override
  List<Object?> get props => [dealershipId, dialCode, countryCode];
}

class AddSalesmanNameChanged extends AddSalesmanEvent {
  final String name;
  const AddSalesmanNameChanged(this.name);
  @override
  List<Object?> get props => [name];
}

class AddSalesmanPhoneChanged extends AddSalesmanEvent {
  final String phone;
  const AddSalesmanPhoneChanged(this.phone);
  @override
  List<Object?> get props => [phone];
}

class AddSalesmanEmailChanged extends AddSalesmanEvent {
  final String email;
  const AddSalesmanEmailChanged(this.email);
  @override
  List<Object?> get props => [email];
}

class AddSalesmanSubmitted extends AddSalesmanEvent {
  const AddSalesmanSubmitted();
}

class AddSalesmanReset extends AddSalesmanEvent {
  const AddSalesmanReset();
}
