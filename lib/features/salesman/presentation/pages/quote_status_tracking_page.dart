import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../shared/domain/entities/quote_status.dart';

class QuoteStatusTrackingPage extends StatefulWidget {
  final String quoteId;

  const QuoteStatusTrackingPage({super.key, required this.quoteId});

  @override
  State<QuoteStatusTrackingPage> createState() => _QuoteStatusTrackingPageState();
}

class _QuoteStatusTrackingPageState extends State<QuoteStatusTrackingPage> {
  // DEMO state management
  QuoteStatus _currentStatus = QuoteStatus.sent;
  final List<Map<String, dynamic>> _timeline = [
    {'title': 'Request Received', 'time': '20 May 10:30 AM', 'done': true},
    {'title': 'Assigned to You', 'time': '20 May 10:45 AM', 'done': true},
    {'title': 'Quote Sent', 'time': '20 May 11:15 AM', 'done': true},
    {'title': 'Viewed by Customer', 'time': '', 'done': false},
    {'title': 'Customer Shortlisted', 'time': '', 'done': false},
    {'title': 'Quote Accepted', 'time': '', 'done': false},
  ];

  void _simulateView() {
    setState(() {
      _currentStatus = QuoteStatus.viewed;
      _timeline[3]['time'] = DateFormat('dd MMM hh:mm a').format(DateTime.now());
      _timeline[3]['done'] = true;
    });
  }

  void _simulateShortlist() {
    setState(() {
      _currentStatus = QuoteStatus.shortlisted;
      _timeline[4]['time'] = DateFormat('dd MMM hh:mm a').format(DateTime.now());
      _timeline[4]['done'] = true;
    });
  }

  void _simulateAcceptance() {
    setState(() {
      _currentStatus = QuoteStatus.accepted;
      _timeline[5]['time'] = DateFormat('dd MMM hh:mm a').format(DateTime.now());
      _timeline[5]['done'] = true;
    });
    
    context.push(AppRoutes.salesmanQuoteAccepted, extra: {
      'customerName': 'John Doe',
      'dealValue': '₹ 36,85,000',
      'dealDate': DateTime.now(),
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Quote Tracking'),
        backgroundColor: AppColors.surface,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(AppRoutes.salesmanDashboard),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppDimens.space24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(widget.quoteId, style: AppTypography.h4),
                      _StatusBadge(status: _currentStatus),
                    ],
                  ),
                  const SizedBox(height: 32),
                  ...List.generate(_timeline.length, (index) {
                    final item = _timeline[index];
                    final isLast = index == _timeline.length - 1;
                    return _TimelineItem(
                      title: item['title'],
                      time: item['time'],
                      isDone: item['done'],
                      isLast: isLast,
                    );
                  }),
                  const SizedBox(height: 40),
                  // Simulation Controls
                  Text('DEMO SIMULATION', 
                    style: AppTypography.caption.copyWith(fontWeight: FontWeight.w700, color: AppColors.textDisabled)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      ElevatedButton(
                        onPressed: _currentStatus == QuoteStatus.sent ? _simulateView : null,
                        child: const Text('Simulate View'),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: _currentStatus == QuoteStatus.viewed ? _simulateShortlist : null,
                        child: const Text('Simulate Shortlist'),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: _currentStatus == QuoteStatus.shortlisted ? _simulateAcceptance : null,
                        child: const Text('Simulate Acceptance'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppDimens.space24),
            child: SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton.icon(
                onPressed: () {
                  context.push(AppRoutes.salesmanChat, extra: {
                    'quoteId': widget.quoteId,
                    'customerName': 'John Doe', // Mock
                  });
                },
                icon: const Icon(Icons.chat_bubble_outline),
                label: const Text('Chat with Customer'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final QuoteStatus status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.displayName,
        style: AppTypography.caption.copyWith(
          color: AppColors.primary,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _TimelineItem extends StatelessWidget {
  final String title;
  final String time;
  final bool isDone;
  final bool isLast;

  const _TimelineItem({
    required this.title,
    required this.time,
    required this.isDone,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        children: [
          Column(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isDone ? AppColors.primary : Colors.transparent,
                  border: Border.all(
                    color: isDone ? AppColors.primary : AppColors.border,
                    width: 2,
                  ),
                ),
                child: isDone ? const Icon(Icons.check, size: 14, color: Colors.white) : null,
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: isDone ? AppColors.primary : AppColors.border,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.bodyMedium.copyWith(
                    fontWeight: isDone ? FontWeight.w700 : FontWeight.w500,
                    color: isDone ? AppColors.textPrimary : AppColors.textDisabled,
                  ),
                ),
                if (time.isNotEmpty)
                  Text(
                    time,
                    style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                  ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
