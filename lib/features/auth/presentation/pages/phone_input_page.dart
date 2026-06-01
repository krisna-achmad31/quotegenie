import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/auth_purpose.dart';
import '../bloc/phone_input_bloc.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/primary_button.dart';

/// Generic phone input page — dipakai untuk customer/dealer/salesman.
/// Pakai purpose untuk customize title, hint, dan routing setelah send OTP.
class PhoneInputPage extends StatelessWidget {
  final AuthPurpose purpose;
  final String? prefilledName;
  final String? prefilledEmail;

  const PhoneInputPage({
    super.key,
    this.purpose = AuthPurpose.customerLogin,
    this.prefilledName,
    this.prefilledEmail,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<PhoneInputBloc>()
        ..add(PhoneInputInitialized(purpose: purpose)),
      child: _PhoneInputView(
        purpose: purpose,
        prefilledName: prefilledName,
        prefilledEmail: prefilledEmail,
      ),
    );
  }
}

class _PhoneInputView extends StatelessWidget {
  final AuthPurpose purpose;
  final String? prefilledName;
  final String? prefilledEmail;

  const _PhoneInputView({
    required this.purpose,
    this.prefilledName,
    this.prefilledEmail,
  });

  String _routeForOtp() {
    switch (purpose) {
      case AuthPurpose.customerLogin:
        return AppRoutes.otpVerify;
      case AuthPurpose.dealerLogin:
        return AppRoutes.dealerOtp;
      case AuthPurpose.salesmanLogin:
        return AppRoutes.salesmanOtp;
      case AuthPurpose.salesmanActivation:
        return AppRoutes.salesmanOtp;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<PhoneInputBloc, PhoneInputState>(
      listener: (context, state) {
        if (state.status == PhoneInputStatus.otpSent) {
          context.push(
            _routeForOtp(),
            extra: {
              'phoneNumber': state.phoneNumber,
              'dialCode': state.country!.dialCode,
              'countryCode': state.country!.countryCode,
              'purpose': purpose,
              'prefilledName': prefilledName,
              'prefilledEmail': prefilledEmail,
            },
          );
        }
        if (state.status == PhoneInputStatus.error &&
            state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      child: AuthScaffold(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppDimens.space16),
              _Illustration(purpose: purpose),
              const SizedBox(height: AppDimens.space24),
              Text(
                purpose.displayTitle,
                textAlign: TextAlign.center,
                style: AppTypography.h2,
              ),
              const SizedBox(height: AppDimens.space8),
              Text(
                purpose.hintMessage,
                textAlign: TextAlign.center,
                style: AppTypography.bodyMedium
                    .copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: AppDimens.space32),
              const _PhoneField(),
              const SizedBox(height: AppDimens.space16),
              const _CountryLockNote(),
              const SizedBox(height: AppDimens.space32),
              const _SendOtpButton(),
              const SizedBox(height: AppDimens.space16),
              _DemoHints(purpose: purpose),
            ],
          ),
        ),
      ),
    );
  }
}

class _Illustration extends StatelessWidget {
  final AuthPurpose purpose;
  const _Illustration({required this.purpose});

  IconData get _icon {
    switch (purpose) {
      case AuthPurpose.customerLogin:
        return Icons.public_rounded;
      case AuthPurpose.dealerLogin:
        return Icons.store_outlined;
      case AuthPurpose.salesmanLogin:
      case AuthPurpose.salesmanActivation:
        return Icons.person_outline_rounded;
    }
  }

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
        child: Icon(_icon, size: 56, color: AppColors.primary),
      ),
    );
  }
}

class _PhoneField extends StatelessWidget {
  const _PhoneField();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PhoneInputBloc, PhoneInputState>(
      buildWhen: (p, c) =>
          p.country != c.country ||
          p.phoneError != c.phoneError ||
          p.status != c.status,
      builder: (context, state) {
        final country = state.country;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppDimens.radiusMedium),
                border: Border.all(
                  color: state.phoneError != null
                      ? AppColors.error
                      : AppColors.border,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimens.space12,
                      vertical: AppDimens.space16,
                    ),
                    decoration: const BoxDecoration(
                      border:
                          Border(right: BorderSide(color: AppColors.border)),
                    ),
                    child: Row(
                      children: [
                        Text(
                          _flagEmoji(country?.countryCode ?? 'IN'),
                          style: const TextStyle(fontSize: 22),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          country?.dialCode ?? '+91',
                          style: AppTypography.bodyLarge
                              .copyWith(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.lock_outline,
                            size: 14, color: AppColors.textSecondary),
                      ],
                    ),
                  ),
                  Expanded(
                    child: TextField(
                      keyboardType: TextInputType.phone,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(15),
                      ],
                      onChanged: (v) => context
                          .read<PhoneInputBloc>()
                          .add(PhoneInputChanged(v)),
                      style: AppTypography.bodyLarge,
                      decoration: const InputDecoration(
                        hintText: '98765 43210',
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: AppDimens.space12,
                          vertical: AppDimens.space16,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (state.phoneError != null) ...[
              const SizedBox(height: AppDimens.space8),
              Text(state.phoneError!,
                  style: AppTypography.caption.copyWith(color: AppColors.error)),
            ],
          ],
        );
      },
    );
  }

  String _flagEmoji(String iso2) {
    if (iso2.length != 2) return '🌐';
    const base = 127397;
    return iso2
        .toUpperCase()
        .codeUnits
        .map((c) => String.fromCharCode(c + base))
        .join();
  }
}

class _CountryLockNote extends StatelessWidget {
  const _CountryLockNote();
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimens.space12),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppDimens.radiusMedium),
      ),
      child: Row(
        children: [
          const Icon(Icons.lock_outline,
              size: 18, color: AppColors.textSecondary),
          const SizedBox(width: AppDimens.space8),
          Expanded(
            child: Text(
              'Country code is auto selected\nbased on your location and\ncannot be changed.',
              style: AppTypography.caption.copyWith(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SendOtpButton extends StatelessWidget {
  const _SendOtpButton();
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PhoneInputBloc, PhoneInputState>(
      builder: (context, state) {
        return PrimaryButton(
          label: 'Send OTP',
          isLoading: state.isLoading,
          onPressed: state.isValid
              ? () => context
                  .read<PhoneInputBloc>()
                  .add(const PhoneInputSubmitted())
              : null,
        );
      },
    );
  }
}

class _DemoHints extends StatelessWidget {
  final AuthPurpose purpose;
  const _DemoHints({required this.purpose});

  String get _hints {
    switch (purpose) {
      case AuthPurpose.customerLogin:
        return 'Demo: 9999999999 = existing user, others = new signup';
      case AuthPurpose.dealerLogin:
        return 'Demo: 8888888888 = approved, 8888880001 = pending,\n'
            '8888880002 = rejected, 8888880003 = suspended';
      case AuthPurpose.salesmanLogin:
        return 'Demo: 7777777777 = active, 7777770001 = pending activation,\n'
            '7777770002 = inactive, 7777770003 = removed';
      case AuthPurpose.salesmanActivation:
        return 'Demo: any 10-digit phone will activate';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimens.space8),
      decoration: BoxDecoration(
        color: Colors.amber.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppDimens.radiusSmall),
      ),
      child: Text(
        _hints,
        textAlign: TextAlign.center,
        style: AppTypography.caption.copyWith(
          color: Colors.amber.shade900,
          fontSize: 11,
          fontStyle: FontStyle.italic,
        ),
      ),
    );
  }
}
