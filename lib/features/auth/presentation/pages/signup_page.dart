import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/signup_bloc.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/primary_button.dart';

/// Complete Your Profile / Quick Signup.
/// Fields:
/// - Profile photo (optional)
/// - Full name (required)
/// - Phone (already verified, locked display)
/// - Email (optional)
/// - Address (optional, with autocomplete)
class SignupPage extends StatelessWidget {
  final String phoneNumber;
  final String dialCode;
  final String countryCode;
  final String? prefilledName;
  final String? prefilledEmail;

  const SignupPage({
    super.key,
    required this.phoneNumber,
    required this.dialCode,
    required this.countryCode,
    this.prefilledName,
    this.prefilledEmail,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SignupBloc>()
        ..add(SignupInitialized(
          phoneNumber: phoneNumber,
          dialCode: dialCode,
          countryCode: countryCode,
          prefilledName: prefilledName,
          prefilledEmail: prefilledEmail,
        )),
      child: _SignupView(prefilledName: prefilledName, prefilledEmail: prefilledEmail),
    );
  }
}

class _SignupView extends StatefulWidget {
  final String? prefilledName;
  final String? prefilledEmail;

  const _SignupView({this.prefilledName, this.prefilledEmail});

  @override
  State<_SignupView> createState() => _SignupViewState();
}

class _SignupViewState extends State<_SignupView> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _emailCtrl;
  final _addressCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.prefilledName ?? '');
    _emailCtrl = TextEditingController(text: widget.prefilledEmail ?? '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SignupBloc, SignupState>(
      listenWhen: (p, c) => p.status != c.status,
      listener: (context, state) {
        if (state.status == SignupStatus.error && state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: AppColors.error,
            ),
          );
        }
        if (state.status == SignupStatus.success && state.createdUser != null) {
          context.go(AppRoutes.signupSuccess, extra: state.createdUser);
          // Akan trigger AuthBloc dari signup_success_page
        }
      },
      child: AuthScaffold(
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: AppDimens.space8),
              Text("Tell us a bit about you", style: AppTypography.h2),
              const SizedBox(height: AppDimens.space8),
              Text(
                'Just a few details to create your account',
                style: AppTypography.bodyMedium
                    .copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: AppDimens.space32),
              _AvatarPicker(),
              const SizedBox(height: AppDimens.space32),
              _FullNameField(controller: _nameCtrl),
              const SizedBox(height: AppDimens.space16),
              _PhoneFieldLocked(),
              const SizedBox(height: AppDimens.space16),
              _EmailFieldOptional(controller: _emailCtrl),
              const SizedBox(height: AppDimens.space16),
              _AddressFieldOptional(controller: _addressCtrl),
              const SizedBox(height: AppDimens.space32),
              _ContinueButton(),
            ],
          ),
        ),
      ),
    );
  }
}

class _AvatarPicker extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Stack(
        children: [
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.border, width: 1.5),
            ),
            child: const Icon(Icons.person_outline,
                size: 56, color: AppColors.textDisabled),
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.surface, width: 2),
              ),
              child: const Icon(Icons.camera_alt_outlined,
                  color: Colors.white, size: 16),
            ),
          ),
        ],
      ),
    );
  }
}

class _FullNameField extends StatelessWidget {
  final TextEditingController controller;
  const _FullNameField({required this.controller});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SignupBloc, SignupState>(
      buildWhen: (p, c) => p.nameError != c.nameError,
      builder: (context, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: 'Full Name ',
                    style: AppTypography.label.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  TextSpan(
                    text: '*',
                    style: AppTypography.label.copyWith(color: AppColors.error),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDimens.space8),
            TextField(
              controller: controller,
              onChanged: (v) =>
                  context.read<SignupBloc>().add(SignupNameChanged(v)),
              decoration: InputDecoration(
                hintText: 'John Doe',
                errorText: state.nameError,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _PhoneFieldLocked extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SignupBloc, SignupState>(
      buildWhen: (p, c) =>
          p.phoneNumber != c.phoneNumber || p.dialCode != c.dialCode,
      builder: (context, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: 'Phone Number ',
                    style: AppTypography.label.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  TextSpan(
                    text: '*',
                    style: AppTypography.label.copyWith(color: AppColors.error),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDimens.space8),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimens.space16,
                vertical: AppDimens.space16,
              ),
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(AppDimens.radiusMedium),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Text('${state.dialCode} ${state.phoneNumber}',
                      style: AppTypography.bodyLarge.copyWith(
                        fontWeight: FontWeight.w500,
                      )),
                  const Spacer(),
                  const Icon(Icons.lock_outline,
                      size: 16, color: AppColors.textSecondary),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _EmailFieldOptional extends StatelessWidget {
  final TextEditingController controller;
  const _EmailFieldOptional({required this.controller});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SignupBloc, SignupState>(
      buildWhen: (p, c) => p.emailError != c.emailError,
      builder: (context, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Email Address (Optional)',
              style: AppTypography.label.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: AppDimens.space8),
            TextField(
              controller: controller,
              keyboardType: TextInputType.emailAddress,
              onChanged: (v) =>
                  context.read<SignupBloc>().add(SignupEmailChanged(v)),
              decoration: InputDecoration(
                hintText: 'you@example.com',
                errorText: state.emailError,
                suffixIcon: controller.text.isNotEmpty && state.emailError == null
                    ? const Icon(Icons.check_circle, color: AppColors.success)
                    : null,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _AddressFieldOptional extends StatelessWidget {
  final TextEditingController controller;
  const _AddressFieldOptional({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Address (Optional)',
          style: AppTypography.label.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: AppDimens.space8),
        TextField(
          controller: controller,
          readOnly: true,
          onTap: () {
            // Phase 1: dummy → langsung set text
            // Phase 2: navigate ke address autocomplete page (Google Places)
            controller.text = 'Indiranagar, Bangalore, Karnataka';
            context
                .read<SignupBloc>()
                .add(SignupAddressChanged(controller.text));
          },
          decoration: const InputDecoration(
            hintText: 'Start typing your address',
            suffixIcon: Icon(Icons.chevron_right_rounded),
          ),
        ),
      ],
    );
  }
}

class _ContinueButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SignupBloc, SignupState>(
      builder: (context, state) {
        return PrimaryButton(
          label: 'Continue',
          isLoading: state.isSubmitting,
          onPressed: state.isValid
              ? () => context.read<SignupBloc>().add(const SignupSubmitted())
              : null,
        );
      },
    );
  }
}
