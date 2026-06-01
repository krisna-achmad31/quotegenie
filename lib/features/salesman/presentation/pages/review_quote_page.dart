import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/domain/entities/quote_entity.dart';
import '../../../../shared/domain/entities/quote_request_entity.dart';
import '../../../../shared/domain/entities/quote_status.dart';
import '../../../auth/presentation/widgets/primary_button.dart';
import '../bloc/salesman_quote_bloc.dart';

class ReviewQuotePage extends StatelessWidget {
  final QuoteRequestEntity request;
  final QuoteEntity quote;

  const ReviewQuotePage({super.key, required this.request, required this.quote});

  String _formatCurrency(double value) {
    return NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹ ',
      decimalDigits: 0,
    ).format(value);
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<SalesmanQuoteBloc>(),
      child: BlocListener<SalesmanQuoteBloc, SalesmanQuoteState>(
        listener: (context, state) {
          if (state.status == SalesmanQuoteStatus.loaded) {
            context.go(AppRoutes.salesmanQuoteSent, extra: quote.id);
          }
        },
        child: Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: const Text('Review Quote'),
            backgroundColor: AppColors.surface,
          ),
          body: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppDimens.space20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _SectionHeader(title: 'Vehicle'),
                      _buildSummaryCard([
                        _SummaryRow(label: 'Make', value: request.make),
                        _SummaryRow(label: 'Model', value: request.model),
                        _SummaryRow(label: 'Variant', value: request.variant ?? '-'),
                      ]),
                      const SizedBox(height: 24),
                      _SectionHeader(title: 'Price Breakdown'),
                      _buildSummaryCard([
                        _SummaryRow(label: 'Ex-Showroom Price', value: _formatCurrency(quote.exShowroomPrice)),
                        _SummaryRow(label: 'RTO Charges', value: _formatCurrency(quote.rtoCharges)),
                        _SummaryRow(label: 'Insurance', value: _formatCurrency(quote.insuranceCharges)),
                        _SummaryRow(label: 'Other Charges', value: _formatCurrency(quote.otherCharges)),
                        _SummaryRow(
                          label: 'Discount',
                          value: '- ${_formatCurrency(quote.discount)}',
                          valueColor: AppColors.success,
                        ),
                        const Divider(height: 24),
                        _SummaryRow(
                          label: 'On-Road Price',
                          value: _formatCurrency(quote.onRoadPrice),
                          isBold: true,
                        ),
                      ]),
                      const SizedBox(height: 24),
                      _SectionHeader(title: 'Offer Details'),
                      _buildSummaryCard([
                        _SummaryRow(
                          label: 'Validity',
                          value: DateFormat('dd MMM yyyy').format(quote.offerValidity),
                        ),
                      ]),
                      const SizedBox(height: 24),
                      _SectionHeader(title: 'Customer Details (Shared)'),
                      _buildCustomerSharedDetails(),
                      const SizedBox(height: 16),
                      Center(
                        child: TextButton(
                          onPressed: () => context.pop(),
                          child: Text(
                            'Edit Quote',
                            style: AppTypography.bodyMedium.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Builder(
                builder: (context) {
                  return Padding(
                    padding: const EdgeInsets.all(AppDimens.space24),
                    child: PrimaryButton(
                      label: 'Send Quote',
                      onPressed: () {
                        final updatedQuote = QuoteEntity(
                          id: quote.id,
                          requestId: quote.requestId,
                          salesmanId: quote.salesmanId,
                          exShowroomPrice: quote.exShowroomPrice,
                          rtoCharges: quote.rtoCharges,
                          insuranceCharges: quote.insuranceCharges,
                          otherCharges: quote.otherCharges,
                          discount: quote.discount,
                          onRoadPrice: quote.onRoadPrice,
                          offerValidity: quote.offerValidity,
                          status: QuoteStatus.sent,
                          createdAt: DateTime.now(),
                        );
                        context.read<SalesmanQuoteBloc>().add(SalesmanSubmitQuote(updatedQuote));
                      },
                    ),
                  );
                }
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCard(List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(children: children),
    );
  }

  Widget _buildCustomerSharedDetails() {
    final showPhone = request.shareOption == 'Phone' || request.shareOption == 'Both';
    final showEmail = request.shareOption == 'Email' || request.shareOption == 'Both';

    return _buildSummaryCard([
      if (request.shareOption == 'None')
        Text(
          'Customer chose to keep details private.',
          style: AppTypography.bodySmall.copyWith(fontStyle: FontStyle.italic),
        )
      else ...[
        if (showPhone)
          _SummaryRow(label: 'Phone', value: request.customerPhone ?? 'Not provided'),
        if (showEmail)
          _SummaryRow(label: 'Email', value: request.customerEmail ?? 'Not provided'),
      ],
    ]);
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Text(
        title.toUpperCase(),
        style: AppTypography.caption.copyWith(
          fontWeight: FontWeight.w700,
          color: AppColors.textSecondary,
          letterSpacing: 1.1,
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isBold;
  final Color? valueColor;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.isBold = false,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary)),
          Text(
            value,
            style: AppTypography.bodyMedium.copyWith(
              fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
              color: valueColor ?? AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
