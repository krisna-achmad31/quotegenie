import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/utils/validators.dart';
import '../../domain/entities/salesman.dart';
import '../../domain/usecases/salesman_usecases.dart';

part 'add_salesman_event.dart';
part 'add_salesman_state.dart';

class AddSalesmanBloc extends Bloc<AddSalesmanEvent, AddSalesmanState> {
  final AddSalesman addSalesman;

  AddSalesmanBloc({required this.addSalesman})
      : super(const AddSalesmanState()) {
    on<AddSalesmanInitialized>(_onInit);
    on<AddSalesmanNameChanged>(_onName);
    on<AddSalesmanPhoneChanged>(_onPhone);
    on<AddSalesmanEmailChanged>(_onEmail);
    on<AddSalesmanSubmitted>(_onSubmit);
    on<AddSalesmanReset>((_, emit) => emit(const AddSalesmanState()));
  }

  void _onInit(AddSalesmanInitialized event, Emitter<AddSalesmanState> emit) {
    emit(state.copyWith(
      dealershipId: event.dealershipId,
      dialCode: event.dialCode,
      countryCode: event.countryCode,
    ));
  }

  void _onName(AddSalesmanNameChanged event, Emitter<AddSalesmanState> emit) {
    emit(state.copyWith(
      fullName: event.name,
      nameError: Validators.fullName(event.name),
      errorMessage: null,
    ));
  }

  void _onPhone(AddSalesmanPhoneChanged event, Emitter<AddSalesmanState> emit) {
    final clean = event.phone.replaceAll(RegExp(r'\D'), '');
    emit(state.copyWith(
      phoneNumber: clean,
      phoneError: Validators.phone(clean),
      errorMessage: null,
    ));
  }

  void _onEmail(AddSalesmanEmailChanged event, Emitter<AddSalesmanState> emit) {
    emit(state.copyWith(
      email: event.email,
      emailError: Validators.emailOptional(event.email),
      errorMessage: null,
    ));
  }

  Future<void> _onSubmit(
    AddSalesmanSubmitted event,
    Emitter<AddSalesmanState> emit,
  ) async {
    final nameErr = Validators.fullName(state.fullName);
    final phoneErr = Validators.phone(state.phoneNumber);
    final emailErr = Validators.emailOptional(state.email);
    if (nameErr != null || phoneErr != null || emailErr != null) {
      emit(state.copyWith(
        nameError: nameErr,
        phoneError: phoneErr,
        emailError: emailErr,
      ));
      return;
    }

    emit(state.copyWith(status: AddSalesmanStatus.submitting));
    final result = await addSalesman(AddSalesmanParams(
      dealershipId: state.dealershipId,
      fullName: state.fullName.trim(),
      phoneNumber: state.phoneNumber,
      dialCode: state.dialCode,
      countryCode: state.countryCode,
      email: state.email?.isNotEmpty == true ? state.email : null,
    ));
    result.fold(
      (failure) => emit(state.copyWith(
        status: AddSalesmanStatus.error,
        errorMessage: failure.message,
      )),
      (created) => emit(state.copyWith(
        status: AddSalesmanStatus.success,
        createdSalesman: created,
      )),
    );
  }
}
