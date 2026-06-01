import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../auth/presentation/widgets/primary_button.dart';

class DealClosedPage extends StatelessWidget {
  final String customerName;
  final String vehicleName;
  final String dealValue;
  final DateTime dealDate;

  const DealClosedPage({
    super.key,
    required this.customerName,
    required this.vehicleName,
    required this.dealValue,
    required this.dealDate,
  });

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
              const Icon(Icons.handshake_outlined, size: 80, color: AppColors.primary),
              const SizedBox(height: 24),
              Text(
                'Deal Closed!',
                style: AppTypography.h2.copyWith(color: AppColors.textPrimary),
              ),
              const SizedBox(height: 12),
              Text(
                'Great job! The deal has been\nsuccessfully closed.',
                textAlign: TextAlign.center,
                style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 40),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    _DetailRow(label: 'Customer', value: customerName),
                    _DetailRow(label: 'Vehicle', value: vehicleName),
                    _DetailRow(label: 'Deal Value', value: dealValue, isPrimary: true),
                    _DetailRow(label: 'Closed On', value: DateFormat('dd MMM yyyy').format(dealDate)),
                  ],
                ),
              ),
              const Spacer(),
              PrimaryButton(
                label: 'View Deal Details',
                onPressed: () {
                  // Reuses the Review layout for read-only view
                  context.go(AppRoutes.salesmanDashboard);
                },
              ),
              const SizedBox(height: 12),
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

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isPrimary;

  const _DetailRow({required this.label, required this.value, this.isPrimary = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary)),
          Text(
            value,
            style: AppTypography.bodyMedium.copyWith(
              fontWeight: FontWeight.w600,
              color: isPrimary ? AppColors.primary : AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
