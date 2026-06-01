import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/user.dart';
import '../bloc/auth_bloc.dart';
import '../widgets/primary_button.dart';

/// Success page setelah signup. Sesuai Image 2 screen #8 dan Image 3 screen #9.
class SignupSuccessPage extends StatelessWidget {
  const SignupSuccessPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = GoRouterState.of(context).extra as User?;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppDimens.space24),
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: 120,
                height: 120,
                decoration: const BoxDecoration(
                  color: AppColors.success,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_rounded,
                    color: Colors.white, size: 72),
              ),
              const SizedBox(height: AppDimens.space32),
              Text(
                'Account Created\nSuccessfully!',
                textAlign: TextAlign.center,
                style: AppTypography.h2,
              ),
              const SizedBox(height: AppDimens.space12),
              Text(
                'You can now explore and request\nquotes from verified dealers.',
                textAlign: TextAlign.center,
                style: AppTypography.bodyMedium
                    .copyWith(color: AppColors.textSecondary),
              ),
              const Spacer(),
              PrimaryButton(
                label: 'Go to Dashboard',
                onPressed: () {
                  if (user != null) {
                    context
                        .read<AuthBloc>()
                        .add(AuthUserAuthenticated(user: user));
                  }
                  // GoRouter redirect akan handle ke dashboard sesuai role
                },
              ),
              const SizedBox(height: AppDimens.space12),
              TextButton(
                onPressed: () {
                  if (user != null) {
                    context
                        .read<AuthBloc>()
                        .add(AuthUserAuthenticated(user: user));
                  }
                },
                child: Text(
                  'Maybe later',
                  style: AppTypography.bodyMedium
                      .copyWith(color: AppColors.textSecondary),
                ),
              ),
              const SizedBox(height: AppDimens.space24),
            ],
          ),
        ),
      ),
    );
  }
}
