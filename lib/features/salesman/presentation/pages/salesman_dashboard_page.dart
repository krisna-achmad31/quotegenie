import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/domain/entities/quote_request_entity.dart';
import '../../../../shared/domain/entities/quote_status.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../bloc/salesman_quote_bloc.dart';
import '../widgets/request_card.dart';

class SalesmanDashboardPage extends StatefulWidget {
  const SalesmanDashboardPage({super.key});

  @override
  State<SalesmanDashboardPage> createState() => _SalesmanDashboardPageState();
}

class _SalesmanDashboardPageState extends State<SalesmanDashboardPage> {
  // Start with 'New Requests' tab to match Phase 1 design
  int _selectedIndex = 1;

  void _onTabChanged(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        final authState = context.read<AuthBloc>().state;
        final bloc = sl<SalesmanQuoteBloc>();
        if (authState is AuthAuthenticated) {
          bloc.add(SalesmanLoadRequests(
            salesmanId: authState.user.id,
            city: 'Bangalore',
            state: 'Karnataka',
          ));
        }
        return bloc;
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.surface,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.menu_rounded),
            onPressed: () => setState(() => _selectedIndex = 0),
          ),
          title: RichText(
            text: TextSpan(
              children: [
                TextSpan(
                    text: 'Quote',
                    style: AppTypography.h4.copyWith(color: AppColors.textPrimary)),
                TextSpan(
                    text: 'Genie',
                    style: AppTypography.h4.copyWith(color: AppColors.primary)),
              ],
            ),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.notifications_none_rounded),
              onPressed: () {},
            ),
          ],
        ),
        body: IndexedStack(
          index: _selectedIndex,
          children: [
            _DashboardMenuView(onTabRequested: _onTabChanged),
            const _RequestsView(statusFilter: 'New'),
            const _RequestsView(statusFilter: 'In Progress'),
            const _RequestsView(statusFilter: 'Sent'),
            const _RequestsView(statusFilter: 'Closed'),
          ],
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: _onTabChanged,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: AppColors.textSecondary,
          selectedLabelStyle: AppTypography.caption.copyWith(fontWeight: FontWeight.w600),
          unselectedLabelStyle: AppTypography.caption,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.dashboard_rounded), label: 'Dashboard'),
            BottomNavigationBarItem(icon: Icon(Icons.star_outline), label: 'New'),
            BottomNavigationBarItem(icon: Icon(Icons.pending_actions), label: 'Active'),
            BottomNavigationBarItem(icon: Icon(Icons.send_outlined), label: 'Sent'),
            BottomNavigationBarItem(icon: Icon(Icons.check_circle_outline), label: 'Closed'),
          ],
        ),
      ),
    );
  }
}

class _DashboardMenuView extends StatelessWidget {
  final ValueChanged<int> onTabRequested;
  const _DashboardMenuView({required this.onTabRequested});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          if (state is! AuthAuthenticated) {
            return const Center(child: CircularProgressIndicator());
          }
          final user = state.user;
          final sp = user.salesmanProfile;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppDimens.space20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _WelcomeBanner(
                  userName: user.fullName,
                  dealershipName: sp?.parentDealershipName ?? '',
                ),
                const SizedBox(height: AppDimens.space20),
                _MenuList(
                  quotesSent: sp?.quotesSent ?? 0,
                  responsesReceived: sp?.responsesReceived ?? 0,
                  onTabRequested: onTabRequested,
                  onLogout: () => context.read<AuthBloc>().add(const AuthLogoutRequested()),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _RequestsView extends StatelessWidget {
  final String statusFilter;
  const _RequestsView({required this.statusFilter});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SalesmanQuoteBloc, SalesmanQuoteState>(
      builder: (context, state) {
        if (state.status == SalesmanQuoteStatus.loading) {
          return const Center(child: CircularProgressIndicator());
        }

        final List<QuoteRequestEntity> requests;
        if (statusFilter == 'New') {
          requests = state.newRequests;
        } else if (statusFilter == 'In Progress') {
          requests = state.assignedRequests.where((r) => r.status == QuoteStatus.inProgress).toList();
        } else if (statusFilter == 'Sent') {
          requests = state.assignedRequests.where((r) => r.status == QuoteStatus.sent).toList();
        } else if (statusFilter == 'Closed') {
          requests = state.assignedRequests.where((r) => r.status == QuoteStatus.closed).toList();
        } else {
          requests = [];
        }

        if (requests.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.inbox_outlined, size: 64, color: AppColors.textDisabled),
                const SizedBox(height: 16),
                Text(
                  'No $statusFilter requests found',
                  style: AppTypography.bodyLarge.copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
            final authState = context.read<AuthBloc>().state;
            if (authState is AuthAuthenticated) {
              context.read<SalesmanQuoteBloc>().add(SalesmanLoadRequests(
                    salesmanId: authState.user.id,
                    city: 'Bangalore',
                    state: 'Karnataka',
                  ));
            }
          },
          child: ListView.builder(
            padding: const EdgeInsets.all(AppDimens.space20),
            itemCount: requests.length,
            itemBuilder: (context, index) {
              final request = requests[index];
              return RequestCard(
                request: request,
                onAssignToMe: () {
                  final authState = context.read<AuthBloc>().state;
                  if (authState is AuthAuthenticated) {
                    context.read<SalesmanQuoteBloc>().add(SalesmanAssignRequest(
                          requestId: request.id,
                          salesmanId: authState.user.id,
                          city: 'Bangalore',
                          state: 'Karnataka',
                        ));
                  }
                },
                onViewDetails: () {
                  // TODO: Phase 2
                },
                onPrepareQuote: () {
                  context.push(AppRoutes.salesmanPrepareQuote, extra: request);
                },
              );
            },
          ),
        );
      },
    );
  }
}

class _WelcomeBanner extends StatelessWidget {
  final String userName;
  final String dealershipName;
  const _WelcomeBanner({
    required this.userName,
    required this.dealershipName,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimens.space20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryDark],
        ),
        borderRadius: BorderRadius.circular(AppDimens.radiusLarge),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome Back,',
                  style: AppTypography.bodySmall.copyWith(color: Colors.white.withOpacity(0.85)),
                ),
                const SizedBox(height: 4),
                Text(userName, style: AppTypography.h3.copyWith(color: Colors.white)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.store_outlined, color: Colors.white, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      dealershipName,
                      style: AppTypography.bodySmall.copyWith(color: Colors.white.withOpacity(0.9)),
                    ),
                    const Icon(Icons.keyboard_arrow_down, color: Colors.white, size: 16),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuList extends StatelessWidget {
  final int quotesSent;
  final int responsesReceived;
  final ValueChanged<int> onTabRequested;
  final VoidCallback onLogout;

  const _MenuList({
    required this.quotesSent,
    required this.responsesReceived,
    required this.onTabRequested,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _MenuRow(
          icon: Icons.description_outlined,
          label: 'My Quotes',
          trailing: '$quotesSent',
          onTap: () => onTabRequested(3), // Sent tab
        ),
        _MenuRow(
          icon: Icons.inbox_outlined,
          label: 'New Quote Requests',
          showChevron: true,
          onTap: () => onTabRequested(1), // New tab
        ),
        _MenuRow(
          icon: Icons.chat_bubble_outline_rounded,
          label: 'Respond to Customers',
          showChevron: true,
          onTap: () => onTabRequested(2), // Active tab
        ),
        _MenuRow(
          icon: Icons.bar_chart_rounded,
          label: 'My Performance',
          subtitle: 'View Stats',
          showChevron: true,
        ),
        _MenuRow(
          icon: Icons.notifications_none_rounded,
          label: 'Notifications',
          trailing: '5',
          trailingColor: AppColors.error,
        ),
        _MenuRow(
          icon: Icons.settings_outlined,
          label: 'Account Settings',
          showChevron: true,
        ),
        const SizedBox(height: AppDimens.space20),
        TextButton.icon(
          onPressed: onLogout,
          icon: const Icon(Icons.logout_rounded, size: 18),
          label: const Text('Logout'),
        ),
      ],
    );
  }
}

class _MenuRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? subtitle;
  final String? trailing;
  final Color? trailingColor;
  final bool showChevron;
  final VoidCallback? onTap;

  const _MenuRow({
    required this.icon,
    required this.label,
    this.subtitle,
    this.trailing,
    this.trailingColor,
    this.showChevron = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimens.radiusMedium),
      child: Container(
        margin: const EdgeInsets.only(bottom: AppDimens.space12),
        padding: const EdgeInsets.all(AppDimens.space16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimens.radiusMedium),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: AppColors.primary, size: 20),
            ),
            const SizedBox(width: AppDimens.space12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.w500)),
                  if (subtitle != null)
                    Text(subtitle!, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
                ],
              ),
            ),
            if (trailing != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: (trailingColor ?? AppColors.primary).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  trailing!,
                  style: AppTypography.caption.copyWith(
                    color: trailingColor ?? AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            if (showChevron)
              const Padding(
                padding: EdgeInsets.only(left: 8),
                child: Icon(Icons.chevron_right_rounded, color: AppColors.textDisabled),
              ),
          ],
        ),
      ),
    );
  }
}