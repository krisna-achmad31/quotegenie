import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/domain/entities/quote_request_entity.dart';
import '../../../../shared/domain/entities/quote_status.dart';

class RequestCard extends StatelessWidget {
  final QuoteRequestEntity request;
  final VoidCallback? onViewDetails;
  final VoidCallback? onAssignToMe;
  final VoidCallback? onPrepareQuote;

  const RequestCard({
    super.key,
    required this.request,
    this.onViewDetails,
    this.onAssignToMe,
    this.onPrepareQuote,
  });

  @override
  Widget build(BuildContext context) {
    final isNew = request.status == QuoteStatus.newRequest;
    final isInProgress = request.status == QuoteStatus.inProgress;

    return Container(
      margin: const EdgeInsets.only(bottom: AppDimens.space16),
      padding: const EdgeInsets.all(AppDimens.space16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusMedium),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _getStatusColor(request.status).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  request.status.displayName,
                  style: AppTypography.caption.copyWith(
                    color: _getStatusColor(request.status),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                DateFormat('dd MMM yyyy, hh:mm a').format(request.createdAt),
                style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: AppDimens.space12),
          Text(
            request.shareOption == 'None' ? 'Anonymous Customer' : request.customerName,
            style: AppTypography.h4,
          ),
          const SizedBox(height: 4),
          Text(
            '${request.make} ${request.model}${request.variant != null ? " ${request.variant}" : ""}',
            style: AppTypography.bodyMedium.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: AppDimens.space12),
          _InfoRow(icon: Icons.location_on_outlined, label: '${request.city}, ${request.state}'),
          const SizedBox(height: 4),
          _InfoRow(
            icon: Icons.account_balance_wallet_outlined,
            label: 'Budget: ₹ ${request.minPrice} - ${request.maxPrice}',
          ),
          const SizedBox(height: 4),
          _InfoRow(icon: Icons.tag, label: 'Request ID: ${request.id}'),
          const SizedBox(height: AppDimens.space16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onViewDetails,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    side: const BorderSide(color: AppColors.primary),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: Text('View Details', style: AppTypography.button.copyWith(color: AppColors.primary)),
                ),
              ),
              const SizedBox(width: AppDimens.space12),
              Expanded(
                child: ElevatedButton(
                  onPressed: isNew ? onAssignToMe : (isInProgress ? onPrepareQuote : null),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    elevation: 0,
                  ),
                  child: Text(
                    isNew ? 'Assign to Me' : (isInProgress ? 'Prepare Quote' : 'View Quote'),
                    style: AppTypography.button.copyWith(color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(QuoteStatus status) {
    switch (status) {
      case QuoteStatus.newRequest: return AppColors.primary;
      case QuoteStatus.inProgress: return Colors.orange;
      case QuoteStatus.sent: return Colors.blue;
      case QuoteStatus.accepted: return AppColors.success;
      case QuoteStatus.closed: return AppColors.textSecondary;
      default: return AppColors.textDisabled;
    }
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoRow({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.textSecondary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
          ),
        ),
      ],
    );
  }
}
