import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/auth_result.dart';
import '../widgets/primary_button.dart';

/// Generic AccessDenied page. Menerima AuthResultAccessDenied via GoRouter extra.
/// Dipakai oleh dealer & salesman flow (UI sama, message berbeda).
class AccessDeniedPage extends StatelessWidget {
  const AccessDeniedPage({super.key});

  @override
  Widget build(BuildContext context) {
    final extra = GoRouterState.of(context).extra;
    final denied = extra is AuthResultAccessDenied
        ? extra
        : const AuthResultAccessDenied(
            reason: AccessDeniedReason.unknownRole,
            message: 'Access denied.',
          );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.go(AppRoutes.welcome),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppDimens.space24),
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: AppColors.error.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.block_rounded,
                  color: AppColors.error,
                  size: 64,
                ),
              ),
              const SizedBox(height: AppDimens.space24),
              Text(
                'Access Denied',
                style: AppTypography.h2.copyWith(color: AppColors.error),
              ),
              const SizedBox(height: AppDimens.space12),
              Text(
                denied.message,
                textAlign: TextAlign.center,
                style: AppTypography.bodyMedium
                    .copyWith(color: AppColors.textSecondary),
              ),
              if (denied.contactInfo != null) ...[
                const SizedBox(height: AppDimens.space24),
                Container(
                  padding: const EdgeInsets.all(AppDimens.space12),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(AppDimens.radiusMedium),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.mail_outline,
                          size: 18, color: AppColors.textSecondary),
                      const SizedBox(width: AppDimens.space8),
                      Text(
                        denied.contactInfo!,
                        style: AppTypography.bodyMedium.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const Spacer(),
              PrimaryButton(
                label: 'Back to Welcome',
                onPressed: () => context.go(AppRoutes.welcome),
              ),
              const SizedBox(height: AppDimens.space24),
            ],
          ),
        ),
      ),
    );
  }
}
