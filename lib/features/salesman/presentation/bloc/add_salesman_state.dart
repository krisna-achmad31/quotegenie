part of 'add_salesman_bloc.dart';

enum AddSalesmanStatus { idle, submitting, success, error }

class AddSalesmanState extends Equatable {
  final AddSalesmanStatus status;
  final String dealershipId;
  final String dialCode;
  final String countryCode;
  final String fullName;
  final String phoneNumber;
  final String? email;
  final String? nameError;
  final String? phoneError;
  final String? emailError;
  final String? errorMessage;
  final Salesman? createdSalesman;

  const AddSalesmanState({
    this.status = AddSalesmanStatus.idle,
    this.dealershipId = '',
    this.dialCode = '+91',
    this.countryCode = 'IN',
    this.fullName = '',
    this.phoneNumber = '',
    this.email,
    this.nameError,
    this.phoneError,
    this.emailError,
    this.errorMessage,
    this.createdSalesman,
  });

  bool get isValid =>
      fullName.trim().length >= 2 &&
      phoneNumber.isNotEmpty &&
      nameError == null &&
      phoneError == null &&
      emailError == null;

  bool get isSubmitting => status == AddSalesmanStatus.submitting;

  AddSalesmanState copyWith({
    AddSalesmanStatus? status,
    String? dealershipId,
    String? dialCode,
    String? countryCode,
    String? fullName,
    String? phoneNumber,
    String? email,
    String? nameError,
    String? phoneError,
    String? emailError,
    String? errorMessage,
    Salesman? createdSalesman,
  }) {
    return AddSalesmanState(
      status: status ?? this.status,
      dealershipId: dealershipId ?? this.dealershipId,
      dialCode: dialCode ?? this.dialCode,
      countryCode: countryCode ?? this.countryCode,
      fullName: fullName ?? this.fullName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      nameError: nameError,
      phoneError: phoneError,
      emailError: emailError,
      errorMessage: errorMessage,
      createdSalesman: createdSalesman ?? this.createdSalesman,
    );
  }

  @override
  List<Object?> get props => [
        status,
        dealershipId,
        dialCode,
        countryCode,
        fullName,
        phoneNumber,
        email,
        nameError,
        phoneError,
        emailError,
        errorMessage,
        createdSalesman,
      ];
}
