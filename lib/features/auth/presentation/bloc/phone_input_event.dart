part of 'phone_input_bloc.dart';

sealed class PhoneInputEvent extends Equatable {
  const PhoneInputEvent();

  @override
  List<Object?> get props => [];
}

class PhoneInputInitialized extends PhoneInputEvent {
  final AuthPurpose purpose;
  const PhoneInputInitialized({this.purpose = AuthPurpose.customerLogin});

  @override
  List<Object?> get props => [purpose];
}

class PhoneInputChanged extends PhoneInputEvent {
  final String phoneNumber;
  const PhoneInputChanged(this.phoneNumber);

  @override
  List<Object?> get props => [phoneNumber];
}

class PhoneInputSubmitted extends PhoneInputEvent {
  const PhoneInputSubmitted();
}

class PhoneInputReset extends PhoneInputEvent {
  const PhoneInputReset();
}
