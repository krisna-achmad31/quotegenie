import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';

/// Welcome page — role picker.
/// Customer & Dealer = primary buttons. Salesman = link kecil (karena dia
/// di-invite oleh dealer, bukan discover sendiri).
class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppDimens.space24),
          child: Column(
            children: [
              const Spacer(),
              const _Logo(),
              const SizedBox(height: AppDimens.space24),
              _HeroIllustration(),
              const SizedBox(height: AppDimens.space24),
              Text('Welcome to',
                  style: AppTypography.bodyLarge
                      .copyWith(color: AppColors.textSecondary)),
              const SizedBox(height: AppDimens.space4),
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: 'Quote',
                      style: AppTypography.h1
                          .copyWith(color: AppColors.textPrimary),
                    ),
                    TextSpan(
                      text: 'Genie',
                      style:
                          AppTypography.h1.copyWith(color: AppColors.primary),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDimens.space12),
              Text(
                'Get the best vehicle quotes\nfrom verified best dealers.',
                textAlign: TextAlign.center,
                style: AppTypography.bodyMedium
                    .copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: AppDimens.space32),
              _RoleButton(
                title: "I'm a Customer",
                subtitle: 'Get quotes for your vehicles',
                icon: Icons.directions_car_outlined,
                color: AppColors.primary,
                onTap: () => context.push(AppRoutes.loginMethod),
              ),
              const SizedBox(height: AppDimens.space12),
              _RoleButton(
                title: 'Dealer Login',
                subtitle: 'Manage your dealership',
                icon: Icons.store_outlined,
                color: AppColors.primary,
                outlined: true,
                onTap: () => context.push(AppRoutes.dealerLogin),
              ),
              const SizedBox(height: AppDimens.space16),
              TextButton(
                onPressed: () => context.push(AppRoutes.salesmanLogin),
                child: RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: 'Are you a salesman? ',
                        style: AppTypography.bodyMedium
                            .copyWith(color: AppColors.textSecondary),
                      ),
                      TextSpan(
                        text: 'Salesman Login',
                        style: AppTypography.bodyMedium.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppDimens.space12),
            ],
          ),
        ),
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo();
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.directions_car_rounded,
            color: AppColors.primary, size: 28),
        const SizedBox(width: AppDimens.space8),
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                  text: 'Quote',
                  style: AppTypography.h3
                      .copyWith(color: AppColors.textPrimary)),
              TextSpan(
                  text: 'Genie',
                  style:
                      AppTypography.h3.copyWith(color: AppColors.primary)),
            ],
          ),
        ),
      ],
    );
  }
}

class _HeroIllustration extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 180,
      height: 180,
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.08),
        shape: BoxShape.circle,
      ),
      child: Icon(
        Icons.directions_car_filled_rounded,
        size: 96,
        color: AppColors.primary.withOpacity(0.7),
      ),
    );
  }
}

class _RoleButton extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final bool outlined;
  final VoidCallback onTap;

  const _RoleButton({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
    this.outlined = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimens.radiusMedium),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppDimens.space16),
        decoration: BoxDecoration(
          color: outlined ? AppColors.surface : color,
          borderRadius: BorderRadius.circular(AppDimens.radiusMedium),
          border: Border.all(color: color, width: 1.5),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: outlined
                    ? color.withOpacity(0.1)
                    : Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon,
                  color: outlined ? color : Colors.white, size: 22),
            ),
            const SizedBox(width: AppDimens.space12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.bodyLarge.copyWith(
                      color: outlined ? color : Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: AppTypography.caption.copyWith(
                      color: outlined
                          ? AppColors.textSecondary
                          : Colors.white.withOpacity(0.85),
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right,
                color: outlined ? color : Colors.white),
          ],
        ),
      ),
    );
  }
}
