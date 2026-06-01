import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../auth/presentation/widgets/primary_button.dart';

class QuoteAcceptedPage extends StatelessWidget {
  final String customerName;
  final String dealValue;
  final DateTime dealDate;

  const QuoteAcceptedPage({
    super.key,
    required this.customerName,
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
              const Text('🎉', style: TextStyle(fontSize: 64)),
              const SizedBox(height: 16),
              Text(
                'Congratulations!',
                style: AppTypography.h2.copyWith(color: AppColors.primary),
              ),
              const SizedBox(height: 12),
              Text(
                '$customerName has accepted your quote.',
                textAlign: TextAlign.center,
                style: AppTypography.bodyLarge,
              ),
              const SizedBox(height: 40),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppDimens.space20),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppDimens.radiusMedium),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    _RowItem(label: 'Deal Value', value: dealValue, isPrimary: true),
                    const Divider(height: 32),
                    _RowItem(label: 'Deal Date', value: DateFormat('dd MMM yyyy').format(dealDate)),
                  ],
                ),
              ),
              const Spacer(),
              PrimaryButton(
                label: 'View Deal Details',
                onPressed: () {
                   context.push(AppRoutes.salesmanDealClosed, extra: {
                     'customerName': customerName,
                     'vehicleName': 'Toyota Fortuner 4x4 Diesel AT', // Mock
                     'dealValue': dealValue,
                     'dealDate': dealDate,
                   });
                },
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}

class _RowItem extends StatelessWidget {
  final String label;
  final String value;
  final bool isPrimary;

  const _RowItem({required this.label, required this.value, this.isPrimary = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary)),
        Text(
          value,
          style: AppTypography.bodyLarge.copyWith(
            fontWeight: FontWeight.w700,
            color: isPrimary ? AppColors.primary : AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
