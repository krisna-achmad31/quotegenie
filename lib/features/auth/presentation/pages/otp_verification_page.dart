import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/auth_purpose.dart';
import '../../domain/entities/auth_result.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/otp_bloc.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/primary_button.dart';

class OtpVerificationPage extends StatelessWidget {
  final String phoneNumber;
  final String dialCode;
  final String countryCode;
  final AuthPurpose purpose;
  final String? prefilledName;
  final String? prefilledEmail;

  const OtpVerificationPage({
    super.key,
    required this.phoneNumber,
    required this.dialCode,
    required this.countryCode,
    this.purpose = AuthPurpose.customerLogin,
    this.prefilledName,
    this.prefilledEmail,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<OtpBloc>()
        ..add(OtpInitialized(
          phoneNumber: phoneNumber,
          dialCode: dialCode,
          purpose: purpose,
        )),
      child: _OtpView(
        countryCode: countryCode,
        purpose: purpose,
        prefilledName: prefilledName,
        prefilledEmail: prefilledEmail,
      ),
    );
  }
}

class _OtpView extends StatelessWidget {
  final String countryCode;
  final AuthPurpose purpose;
  final String? prefilledName;
  final String? prefilledEmail;

  const _OtpView({
    required this.countryCode,
    required this.purpose,
    this.prefilledName,
    this.prefilledEmail,
  });

  @override
  Widget build(BuildContext context) {
    return BlocListener<OtpBloc, OtpState>(
      listenWhen: (p, c) => p.status != c.status,
      listener: (context, state) {
        if (state.status == OtpStatus.error && state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: AppColors.error,
            ),
          );
        }
        if (state.status == OtpStatus.verified && state.authResult != null) {
          _routeAfterVerify(context, state);
        }
      },
      child: AuthScaffold(
        child: BlocBuilder<OtpBloc, OtpState>(
          builder: (context, state) {
            return SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: AppDimens.space16),
                  const _Illustration(),
                  const SizedBox(height: AppDimens.space24),
                  Text('Enter OTP', style: AppTypography.h2),
                  const SizedBox(height: AppDimens.space12),
                  Text(
                    'Enter the ${AppConstants.otpLength}-digit OTP sent to',
                    style: AppTypography.bodyMedium
                        .copyWith(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: AppDimens.space4),
                  Text(
                    '${state.dialCode} ${_formatPhone(state.phoneNumber)}',
                    style: AppTypography.bodyLarge.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: AppDimens.space32),
                  const _OtpField(),
                  if (state.otpError != null || state.errorMessage != null) ...[
                    const SizedBox(height: AppDimens.space8),
                    Text(
                      state.otpError ?? state.errorMessage ?? '',
                      style: AppTypography.caption
                          .copyWith(color: AppColors.error),
                    ),
                  ],
                  const SizedBox(height: AppDimens.space24),
                  const _ResendRow(),
                  const SizedBox(height: AppDimens.space32),
                  PrimaryButton(
                    label: 'Verify & Continue',
                    isLoading: state.status == OtpStatus.verifying,
                    onPressed: state.code.length == AppConstants.otpLength
                        ? () => context
                            .read<OtpBloc>()
                            .add(const OtpSubmitted())
                        : null,
                  ),
                  const SizedBox(height: AppDimens.space16),
                  Text(
                    'Demo: Use OTP 123456',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textDisabled,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  /// Routing setelah verify — branch berdasarkan AuthResult & purpose.
  void _routeAfterVerify(BuildContext context, OtpState state) {
    final result = state.authResult!;

    switch (result) {
      case AuthResultExistingUser(:final user):
        // Login sukses — AuthBloc handle redirect ke dashboard sesuai role.
        context.read<AuthBloc>().add(AuthUserAuthenticated(user: user));

      case AuthResultNewUser(
          :final phoneNumber,
          :final dialCode,
          :final countryCode,
        ):
        // Hanya customer flow yang punya jalur ini.
        context.go(
          AppRoutes.signup,
          extra: {
            'phoneNumber': phoneNumber,
            'dialCode': dialCode,
            'countryCode': countryCode,
            'prefilledName': prefilledName,
            'prefilledEmail': prefilledEmail,
          },
        );

      case AuthResultAccessDenied():
        // Routing ke AccessDenied page yang sesuai role.
        final route = purpose == AuthPurpose.dealerLogin
            ? AppRoutes.dealerAccessDenied
            : AppRoutes.salesmanAccessDenied;
        context.go(route, extra: result);

      case AuthResultPhoneNotVerified():
        // Tidak seharusnya terjadi di flow OTP.
        break;
    }
  }

  String _formatPhone(String phone) {
    if (phone.length <= 5) return phone;
    return '${phone.substring(0, 5)} ${phone.substring(5)}';
  }
}

class _Illustration extends StatelessWidget {
  const _Illustration();
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 100,
        height: 100,
        decoration: BoxDecoration(
          color: AppColors.primary.withOpacity(0.08),
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.message_outlined,
            size: 56, color: AppColors.primary),
      ),
    );
  }
}

class _OtpField extends StatelessWidget {
  const _OtpField();
  @override
  Widget build(BuildContext context) {
    return PinCodeTextField(
      appContext: context,
      length: AppConstants.otpLength,
      keyboardType: TextInputType.number,
      autoFocus: true,
      animationType: AnimationType.fade,
      pinTheme: PinTheme(
        shape: PinCodeFieldShape.box,
        borderRadius: BorderRadius.circular(AppDimens.radiusMedium),
        fieldHeight: 56,
        fieldWidth: 48,
        activeFillColor: AppColors.surface,
        inactiveFillColor: AppColors.surface,
        selectedFillColor: AppColors.primary.withOpacity(0.05),
        activeColor: AppColors.primary,
        inactiveColor: AppColors.border,
        selectedColor: AppColors.primary,
        borderWidth: 1.5,
      ),
      enableActiveFill: true,
      onChanged: (v) => context.read<OtpBloc>().add(OtpChanged(v)),
      onCompleted: (_) {},
    );
  }
}

class _ResendRow extends StatelessWidget {
  const _ResendRow();
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OtpBloc, OtpState>(
      buildWhen: (p, c) =>
          p.remainingSeconds != c.remainingSeconds || p.status != c.status,
      builder: (context, state) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "Didn't receive OTP? ",
              style: AppTypography.bodyMedium
                  .copyWith(color: AppColors.textSecondary),
            ),
            GestureDetector(
              onTap: state.canResend
                  ? () => context
                      .read<OtpBloc>()
                      .add(const OtpResendRequested())
                  : null,
              child: Text(
                state.resendLabel,
                style: AppTypography.bodyMedium.copyWith(
                  color: state.canResend
                      ? AppColors.primary
                      : AppColors.textDisabled,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
