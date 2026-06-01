import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/validators.dart';
import '../../domain/entities/auth_purpose.dart';
import '../../domain/entities/auth_result.dart';
import '../../domain/usecases/auth_actions.dart';
import '../../domain/usecases/verify_otp.dart';

part 'otp_event.dart';
part 'otp_state.dart';

class OtpBloc extends Bloc<OtpEvent, OtpState> {
  final VerifyOtp verifyOtp;
  final ResendOtp resendOtpUseCase;

  Timer? _timer;

  OtpBloc({
    required this.verifyOtp,
    required this.resendOtpUseCase,
  }) : super(const OtpState()) {
    on<OtpInitialized>(_onInitialized);
    on<OtpChanged>(_onChanged);
    on<OtpSubmitted>(_onSubmitted);
    on<OtpResendRequested>(_onResendRequested);
    on<OtpTimerTicked>(_onTimerTicked);
  }

  void _onInitialized(OtpInitialized event, Emitter<OtpState> emit) {
    emit(state.copyWith(
      phoneNumber: event.phoneNumber,
      dialCode: event.dialCode,
      purpose: event.purpose,
      remainingSeconds: AppConstants.otpResendCooldownSeconds,
    ));
    _startTimer();
  }

  void _onChanged(OtpChanged event, Emitter<OtpState> emit) {
    final error = Validators.otp(event.code, length: AppConstants.otpLength);
    emit(state.copyWith(
      code: event.code,
      otpError: event.code.length == AppConstants.otpLength ? error : null,
      status: state.status == OtpStatus.error ? OtpStatus.idle : state.status,
      errorMessage: null,
    ));

    if (event.code.length == AppConstants.otpLength && error == null) {
      add(const OtpSubmitted());
    }
  }

  Future<void> _onSubmitted(OtpSubmitted event, Emitter<OtpState> emit) async {
    if (state.code.length != AppConstants.otpLength) {
      emit(state.copyWith(
        otpError: 'OTP must be ${AppConstants.otpLength} digits',
      ));
      return;
    }

    emit(state.copyWith(status: OtpStatus.verifying));
    final result = await verifyOtp(VerifyOtpParams(
      phoneNumber: state.phoneNumber,
      dialCode: state.dialCode,
      otp: state.code,
      purpose: state.purpose,
    ));
    result.fold(
      (failure) => emit(state.copyWith(
        status: OtpStatus.error,
        errorMessage: failure.message,
      )),
      (authResult) {
        _timer?.cancel();
        emit(state.copyWith(
          status: OtpStatus.verified,
          authResult: authResult,
        ));
      },
    );
  }

  Future<void> _onResendRequested(
    OtpResendRequested event,
    Emitter<OtpState> emit,
  ) async {
    if (state.remainingSeconds > 0) return;

    emit(state.copyWith(status: OtpStatus.resending));
    final result = await resendOtpUseCase(ResendOtpParams(
      phoneNumber: state.phoneNumber,
      dialCode: state.dialCode,
      purpose: state.purpose,
    ));
    result.fold(
      (failure) => emit(state.copyWith(
        status: OtpStatus.error,
        errorMessage: failure.message,
      )),
      (_) {
        emit(state.copyWith(
          status: OtpStatus.idle,
          remainingSeconds: AppConstants.otpResendCooldownSeconds,
          code: '',
        ));
        _startTimer();
      },
    );
  }

  void _onTimerTicked(OtpTimerTicked event, Emitter<OtpState> emit) {
    emit(state.copyWith(remainingSeconds: event.remainingSeconds));
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final remaining = state.remainingSeconds - 1;
      if (remaining <= 0) {
        timer.cancel();
        add(const OtpTimerTicked(0));
      } else {
        add(OtpTimerTicked(remaining));
      }
    });
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
