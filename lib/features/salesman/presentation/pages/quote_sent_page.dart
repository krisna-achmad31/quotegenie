import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../auth/presentation/widgets/primary_button.dart';

class QuoteSentPage extends StatelessWidget {
  final String quoteId;

  const QuoteSentPage({super.key, required this.quoteId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppDimens.space24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.mark_email_read_outlined,
                  color: AppColors.primary,
                  size: 64,
                ),
              ),
              const SizedBox(height: AppDimens.space32),
              Text(
                'Quote Sent Successfully!',
                textAlign: TextAlign.center,
                style: AppTypography.h2,
              ),
              const SizedBox(height: AppDimens.space12),
              Text(
                'The customer has been notified\nand will review your offer shortly.',
                textAlign: TextAlign.center,
                style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: AppDimens.space40),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppDimens.space16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppDimens.radiusMedium),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    Text(
                      'Quote ID',
                      style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      quoteId,
                      style: AppTypography.h4.copyWith(letterSpacing: 1.2),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              PrimaryButton(
                label: 'View Sent Quote',
                onPressed: () {
                  context.push(AppRoutes.salesmanQuoteTracking, extra: quoteId);
                },
              ),
              const SizedBox(height: AppDimens.space12),
              TextButton(
                onPressed: () => context.go(AppRoutes.salesmanDashboard),
                child: Text(
                  'Back to Dashboard',
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
