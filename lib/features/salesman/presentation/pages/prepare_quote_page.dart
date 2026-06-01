import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../shared/domain/entities/quote_entity.dart';
import '../../../../shared/domain/entities/quote_request_entity.dart';
import '../../../../shared/domain/entities/quote_status.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/widgets/primary_button.dart';

class PrepareQuotePage extends StatefulWidget {
  final QuoteRequestEntity request;

  const PrepareQuotePage({super.key, required this.request});

  @override
  State<PrepareQuotePage> createState() => _PrepareQuotePageState();
}

class _PrepareQuotePageState extends State<PrepareQuotePage> {
  final _exShowroomCtrl = TextEditingController();
  final _rtoCtrl = TextEditingController();
  final _insuranceCtrl = TextEditingController();
  final _otherCtrl = TextEditingController(text: '0');
  final _discountCtrl = TextEditingController(text: '0');
  
  DateTime _validityDate = DateTime.now().add(const Duration(days: 7));
  double _totalOnRoad = 0;

  @override
  void initState() {
    super.initState();
    _exShowroomCtrl.addListener(_calculateTotal);
    _rtoCtrl.addListener(_calculateTotal);
    _insuranceCtrl.addListener(_calculateTotal);
    _otherCtrl.addListener(_calculateTotal);
    _discountCtrl.addListener(_calculateTotal);
  }

  @override
  void dispose() {
    _exShowroomCtrl.dispose();
    _rtoCtrl.dispose();
    _insuranceCtrl.dispose();
    _otherCtrl.dispose();
    _discountCtrl.dispose();
    super.dispose();
  }

  void _calculateTotal() {
    final ex = double.tryParse(_exShowroomCtrl.text) ?? 0;
    final rto = double.tryParse(_rtoCtrl.text) ?? 0;
    final ins = double.tryParse(_insuranceCtrl.text) ?? 0;
    final oth = double.tryParse(_otherCtrl.text) ?? 0;
    final dis = double.tryParse(_discountCtrl.text) ?? 0;
    
    setState(() {
      _totalOnRoad = ex + rto + ins + oth - dis;
    });
  }

  String _formatCurrency(double value) {
    return NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹ ',
      decimalDigits: 0,
    ).format(value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Prepare Quote'),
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
                  _buildVehicleHeader(),
                  const SizedBox(height: 24),
                  _buildPriceField('Ex-Showroom Price', _exShowroomCtrl),
                  const SizedBox(height: 16),
                  _buildPriceField('RTO Charges (Est.)', _rtoCtrl),
                  const SizedBox(height: 16),
                  _buildPriceField('Insurance (Est.)', _insuranceCtrl),
                  const SizedBox(height: 16),
                  _buildPriceField('Other Charges', _otherCtrl),
                  const SizedBox(height: 16),
                  _buildPriceField('Discount', _discountCtrl, isDiscount: true),
                  const Divider(height: 48),
                  _buildTotalRow(),
                  const SizedBox(height: 24),
                  _buildValidityPicker(),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppDimens.space24),
            child: PrimaryButton(
              label: 'Continue to Review',
              onPressed: _totalOnRoad > 0 
                ? () {
                    final authState = context.read<AuthBloc>().state;
                    if (authState is AuthAuthenticated) {
                      final quote = QuoteEntity(
                        id: 'QT-${const Uuid().v4().substring(0, 8).toUpperCase()}',
                        requestId: widget.request.id,
                        salesmanId: authState.user.id,
                        exShowroomPrice: double.tryParse(_exShowroomCtrl.text) ?? 0,
                        rtoCharges: double.tryParse(_rtoCtrl.text) ?? 0,
                        insuranceCharges: double.tryParse(_insuranceCtrl.text) ?? 0,
                        otherCharges: double.tryParse(_otherCtrl.text) ?? 0,
                        discount: double.tryParse(_discountCtrl.text) ?? 0,
                        onRoadPrice: _totalOnRoad,
                        offerValidity: _validityDate,
                        status: QuoteStatus.inProgress,
                        createdAt: DateTime.now(),
                      );
                      context.push(AppRoutes.salesmanReviewQuote, extra: {
                        'request': widget.request,
                        'quote': quote,
                      });
                    }
                  } 
                : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVehicleHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.directions_car, color: AppColors.primary, size: 40),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${widget.request.make} ${widget.request.model}',
                  style: AppTypography.h4,
                ),
                Text(
                  widget.request.variant ?? 'Standard Variant',
                  style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceField(String label, TextEditingController ctrl, {bool isDiscount = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.label),
        const SizedBox(height: 8),
        TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            prefixText: isDiscount ? '- ₹ ' : '₹ ',
            hintText: '0',
          ),
        ),
      ],
    );
  }

  Widget _buildTotalRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text('On-Road Price', style: AppTypography.h3),
        Text(
          _formatCurrency(_totalOnRoad),
          style: AppTypography.h3.copyWith(color: AppColors.primary),
        ),
      ],
    );
  }

  Widget _buildValidityPicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Offer Validity', style: AppTypography.label),
        const SizedBox(height: 8),
        InkWell(
          onTap: () async {
            final date = await showDatePicker(
              context: context,
              initialDate: _validityDate,
              firstDate: DateTime.now(),
              lastDate: DateTime.now().add(const Duration(days: 30)),
            );
            if (date != null) setState(() => _validityDate = date);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(DateFormat('dd MMM yyyy').format(_validityDate)),
                const Icon(Icons.calendar_today, size: 18),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
