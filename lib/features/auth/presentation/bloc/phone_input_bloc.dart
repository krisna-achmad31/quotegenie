import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/geolocation_service.dart';
import '../../../../core/utils/validators.dart';
import '../../domain/entities/auth_purpose.dart';
import '../../domain/usecases/detect_country.dart';
import '../../domain/usecases/send_otp.dart';

part 'phone_input_event.dart';
part 'phone_input_state.dart';

/// PhoneInputBloc — generic, dipakai untuk semua role.
/// Purpose dibawa di event init & diteruskan ke use case.
class PhoneInputBloc extends Bloc<PhoneInputEvent, PhoneInputState> {
  final DetectCountry detectCountry;
  final SendOtp sendOtp;

  PhoneInputBloc({
    required this.detectCountry,
    required this.sendOtp,
  }) : super(const PhoneInputState()) {
    on<PhoneInputInitialized>(_onInitialized);
    on<PhoneInputChanged>(_onPhoneChanged);
    on<PhoneInputSubmitted>(_onSubmitted);
    on<PhoneInputReset>(_onReset);
  }

  Future<void> _onInitialized(
    PhoneInputInitialized event,
    Emitter<PhoneInputState> emit,
  ) async {
    emit(state.copyWith(
      status: PhoneInputStatus.detectingCountry,
      purpose: event.purpose,
    ));
    final result = await detectCountry(const NoParams());
    result.fold(
      (_) => emit(state.copyWith(
        status: PhoneInputStatus.ready,
        country: DetectedCountry.fallback,
      )),
      (country) => emit(state.copyWith(
        status: PhoneInputStatus.ready,
        country: country,
      )),
    );
  }

  void _onPhoneChanged(
    PhoneInputChanged event,
    Emitter<PhoneInputState> emit,
  ) {
    final phone = event.phoneNumber.replaceAll(RegExp(r'\D'), '');
    final error = Validators.phone(phone);
    emit(state.copyWith(
      phoneNumber: phone,
      phoneError: error,
      status: state.status == PhoneInputStatus.error
          ? PhoneInputStatus.ready
          : state.status,
      errorMessage: null,
    ));
  }

  Future<void> _onSubmitted(
    PhoneInputSubmitted event,
    Emitter<PhoneInputState> emit,
  ) async {
    final error = Validators.phone(state.phoneNumber);
    if (error != null) {
      emit(state.copyWith(phoneError: error));
      return;
    }
    if (state.country == null) {
      emit(state.copyWith(
        status: PhoneInputStatus.error,
        errorMessage: 'Country not detected yet, please wait',
      ));
      return;
    }

    emit(state.copyWith(status: PhoneInputStatus.submitting));
    final result = await sendOtp(SendOtpParams(
      phoneNumber: state.phoneNumber,
      dialCode: state.country!.dialCode,
      purpose: state.purpose,
    ));
    result.fold(
      (failure) => emit(state.copyWith(
        status: PhoneInputStatus.error,
        errorMessage: failure.message,
      )),
      (_) => emit(state.copyWith(status: PhoneInputStatus.otpSent)),
    );
  }

  void _onReset(PhoneInputReset event, Emitter<PhoneInputState> emit) {
    emit(PhoneInputState(purpose: state.purpose));
    add(PhoneInputInitialized(purpose: state.purpose));
  }
}
