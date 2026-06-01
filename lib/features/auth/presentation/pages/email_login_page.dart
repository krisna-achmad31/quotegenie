import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/validators.dart';
import '../../domain/entities/auth_result.dart';
import '../bloc/social_auth_bloc.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/primary_button.dart';

/// Email login page — sederhana, email+password, lalu lanjut ke phone verify.
class EmailLoginPage extends StatelessWidget {
  const EmailLoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SocialAuthBloc>(),
      child: const _EmailLoginView(),
    );
  }
}

class _EmailLoginView extends StatefulWidget {
  const _EmailLoginView();

  @override
  State<_EmailLoginView> createState() => _EmailLoginViewState();
}

class _EmailLoginViewState extends State<_EmailLoginView> {
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  String? _emailError;
  String? _passwordError;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final emailError = Validators.email(_emailCtrl.text);
    final passwordError = Validators.required(_passwordCtrl.text,
        field: 'Password');
    setState(() {
      _emailError = emailError;
      _passwordError = passwordError;
    });
    if (emailError == null && passwordError == null) {
      context.read<SocialAuthBloc>().add(EmailSignInRequested(
            email: _emailCtrl.text.trim(),
            password: _passwordCtrl.text,
          ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SocialAuthBloc, SocialAuthState>(
      listener: (context, state) {
        if (state.status == SocialAuthStatus.error) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? 'Login failed'),
              backgroundColor: AppColors.error,
            ),
          );
        }
        if (state.status == SocialAuthStatus.success && state.result != null) {
          _route(context, state.result!);
          context.read<SocialAuthBloc>().add(const SocialAuthReset());
        }
      },
      child: AuthScaffold(
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: AppDimens.space16),
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppColors.secondary.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.mail_outline_rounded,
                    color: AppColors.secondary, size: 40),
              ),
              const SizedBox(height: AppDimens.space24),
              Text('Login with Email', style: AppTypography.h2),
              const SizedBox(height: AppDimens.space8),
              Text(
                "Enter your email address and we'll\nsend you a verification code.",
                textAlign: TextAlign.center,
                style: AppTypography.bodyMedium
                    .copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: AppDimens.space32),
              _LabeledField(
                label: 'Email Address',
                controller: _emailCtrl,
                hint: 'you@example.com',
                keyboardType: TextInputType.emailAddress,
                error: _emailError,
                onChanged: (_) => setState(() => _emailError = null),
              ),
              const SizedBox(height: AppDimens.space16),
              _LabeledField(
                label: 'Password',
                controller: _passwordCtrl,
                hint: 'At least 6 characters',
                obscure: _obscurePassword,
                error: _passwordError,
                onChanged: (_) => setState(() => _passwordError = null),
                suffix: IconButton(
                  icon: Icon(_obscurePassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined),
                  onPressed: () =>
                      setState(() => _obscurePassword = !_obscurePassword),
                ),
              ),
              const SizedBox(height: AppDimens.space32),
              BlocBuilder<SocialAuthBloc, SocialAuthState>(
                builder: (context, state) {
                  return PrimaryButton(
                    label: 'Send OTP',
                    isLoading: state.status == SocialAuthStatus.loading,
                    onPressed: _submit,
                    backgroundColor: AppColors.secondary,
                  );
                },
              ),
              const SizedBox(height: AppDimens.space16),
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: "Don't have an account? ",
                      style: AppTypography.bodyMedium
                          .copyWith(color: AppColors.textSecondary),
                    ),
                    TextSpan(
                      text: 'Sign Up',
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.secondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _route(BuildContext context, AuthResult result) {
    switch (result) {
      case AuthResultPhoneNotVerified(:final providerEmail, :final providerDisplayName):
        context.push(
          AppRoutes.phoneInput,
          extra: {
            'prefilledName': providerDisplayName,
            'prefilledEmail': providerEmail,
          },
        );
      case _:
        break;
    }
  }
}

class _LabeledField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String hint;
  final bool obscure;
  final String? error;
  final ValueChanged<String>? onChanged;
  final TextInputType? keyboardType;
  final Widget? suffix;

  const _LabeledField({
    required this.label,
    required this.controller,
    required this.hint,
    this.obscure = false,
    this.error,
    this.onChanged,
    this.keyboardType,
    this.suffix,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: AppTypography.label.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w500,
            )),
        const SizedBox(height: AppDimens.space8),
        TextField(
          controller: controller,
          obscureText: obscure,
          keyboardType: keyboardType,
          onChanged: onChanged,
          decoration: InputDecoration(
            hintText: hint,
            suffixIcon: suffix,
            errorText: error,
          ),
        ),
      ],
    );
  }
}
