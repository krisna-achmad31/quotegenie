import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/auth_result.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/social_auth_bloc.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/primary_button.dart';

/// Login method picker — 4 method sesuai flow:
/// 1. Phone (langsung ke OTP flow)
/// 2. Google → check phone verified → ke OTP atau ke signup/dashboard
/// 3. Apple → check phone verified → ke OTP atau ke signup/dashboard
/// 4. Email → ke email login form
class LoginMethodPage extends StatelessWidget {
  const LoginMethodPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SocialAuthBloc>(),
      child: const _LoginMethodView(),
    );
  }
}

class _LoginMethodView extends StatelessWidget {
  const _LoginMethodView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<SocialAuthBloc, SocialAuthState>(
      listener: _onSocialAuthState,
      child: AuthScaffold(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: AppDimens.space32),
            Text("Let's Get Started", style: AppTypography.h2),
            const SizedBox(height: AppDimens.space8),
            Text(
              'Choose a quick way to sign in',
              style: AppTypography.bodyMedium
                  .copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppDimens.space40),
            BlocBuilder<SocialAuthBloc, SocialAuthState>(
              builder: (context, state) {
                final isLoading = state.status == SocialAuthStatus.loading;
                return Column(
                  children: [
                    SocialButton(
                      label: 'Continue with Google',
                      icon: const _GoogleIcon(),
                      isLoading:
                          isLoading && state.method == AuthMethod.google,
                      onPressed: isLoading
                          ? null
                          : () => context
                              .read<SocialAuthBloc>()
                              .add(const GoogleSignInRequested()),
                    ),
                    const SizedBox(height: AppDimens.space12),
                    SocialButton(
                      label: 'Continue with Apple',
                      icon: const Icon(Icons.apple, color: Colors.black),
                      isLoading: isLoading && state.method == AuthMethod.apple,
                      onPressed: isLoading
                          ? null
                          : () => context
                              .read<SocialAuthBloc>()
                              .add(const AppleSignInRequested()),
                    ),
                    const SizedBox(height: AppDimens.space12),
                    SocialButton(
                      label: 'Continue with Phone',
                      icon: const Icon(Icons.phone_iphone_rounded,
                          color: AppColors.primary),
                      isSelected: true,
                      onPressed: isLoading
                          ? null
                          : () => context.push(AppRoutes.phoneInput),
                    ),
                    const SizedBox(height: AppDimens.space12),
                    SocialButton(
                      label: 'Continue with Email',
                      icon: const Icon(Icons.email_outlined,
                          color: AppColors.secondary),
                      onPressed: isLoading
                          ? null
                          : () => context.push(AppRoutes.emailLogin),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: AppDimens.space24),
            _SecurityNote(),
            const Spacer(),
          ],
        ),
      ),
    );
  }

  void _onSocialAuthState(BuildContext context, SocialAuthState state) {
    if (state.status == SocialAuthStatus.error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(state.errorMessage ?? 'Sign in failed'),
          backgroundColor: AppColors.error,
        ),
      );
      context.read<SocialAuthBloc>().add(const SocialAuthReset());
    }

    if (state.status == SocialAuthStatus.success) {
      _routeAuthResult(context, state.result!, state.method);
      context.read<SocialAuthBloc>().add(const SocialAuthReset());
    }
  }

  void _routeAuthResult(
    BuildContext context,
    AuthResult result,
    AuthMethod method,
  ) {
    switch (result) {
      case AuthResultPhoneNotVerified(:final providerEmail, :final providerDisplayName):
        // Lanjut ke phone input dengan prefilled data
        context.push(
          AppRoutes.phoneInput,
          extra: {
            'prefilledName': providerDisplayName,
            'prefilledEmail': providerEmail,
          },
        );
      case AuthResultNewUser(
          :final phoneNumber,
          :final dialCode,
          :final countryCode,
          :final prefilledName,
          :final prefilledEmail
        ):
        context.push(
          AppRoutes.signup,
          extra: {
            'phoneNumber': phoneNumber,
            'dialCode': dialCode,
            'countryCode': countryCode,
            'prefilledName': prefilledName,
            'prefilledEmail': prefilledEmail,
          },
        );
      case AuthResultExistingUser(:final user):
        context.read<AuthBloc>().add(AuthUserAuthenticated(user: user));
        // GoRouter redirect akan handle ke dashboard
      case AuthResultAccessDenied():
        // TODO: Handle this case.
        throw UnimplementedError();
    }
  }
}

class _GoogleIcon extends StatelessWidget {
  const _GoogleIcon();
  @override
  Widget build(BuildContext context) {
    // Placeholder G text logo (ganti dengan SVG asli nanti)
    return Container(
      decoration: const BoxDecoration(shape: BoxShape.circle),
      child: const Text(
        'G',
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: Color(0xFF4285F4),
        ),
      ),
    );
  }
}

class _SecurityNote extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimens.space12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusMedium),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.shield_outlined,
                color: AppColors.primary, size: 18),
          ),
          const SizedBox(width: AppDimens.space12),
          Expanded(
            child: Text(
              'We will verify your phone number\nwith OTP to secure your account',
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
