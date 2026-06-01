import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';

class DealershipDashboardPage extends StatelessWidget {
  const DealershipDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.menu_rounded),
          onPressed: () {},
        ),
        title: RichText(
          text: TextSpan(
            children: [
              TextSpan(
                  text: 'Quote',
                  style: AppTypography.h4
                      .copyWith(color: AppColors.textPrimary)),
              TextSpan(
                  text: 'Genie',
                  style:
                      AppTypography.h4.copyWith(color: AppColors.primary)),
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
      body: SafeArea(
        child: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            if (state is! AuthAuthenticated) {
              return const Center(child: CircularProgressIndicator());
            }
            final user = state.user;
            final dealership = user.dealershipProfile;
            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppDimens.space20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _WelcomeBanner(
                    userName: user.fullName,
                    dealershipName:
                        dealership?.dealershipName ?? 'Your Dealership',
                  ),
                  const SizedBox(height: AppDimens.space20),
                  _MenuGrid(
                    pendingRequests: dealership?.pendingRequestsCount ?? 0,
                    quotesSent: dealership?.totalQuotesSent ?? 0,
                    activeSalesmenCount:
                        dealership?.activeSalesmenCount ?? 0,
                    onManageSalesmen: () => context.push(
                      AppRoutes.dealershipManageSalesmen,
                    ),
                  ),
                  const SizedBox(height: AppDimens.space24),
                  Text('Today at a glance', style: AppTypography.h4),
                  const SizedBox(height: AppDimens.space12),
                  Row(
                    children: [
                      Expanded(
                        child: _StatTile(
                          icon: Icons.inbox_outlined,
                          label: 'New Requests',
                          value: '${dealership?.pendingRequestsCount ?? 0}',
                          color: AppColors.statusNew,
                        ),
                      ),
                      const SizedBox(width: AppDimens.space12),
                      Expanded(
                        child: _StatTile(
                          icon: Icons.send_outlined,
                          label: 'Quotes Sent',
                          value: '${dealership?.totalQuotesSent ?? 0}',
                          color: AppColors.statusSent,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimens.space12),
                  _StatTile(
                    icon: Icons.people_outline_rounded,
                    label: 'Active Salesmen',
                    value: '${dealership?.activeSalesmenCount ?? 0}',
                    color: AppColors.statusAccepted,
                  ),
                  const SizedBox(height: AppDimens.space24),
                  TextButton.icon(
                    onPressed: () => context
                        .read<AuthBloc>()
                        .add(const AuthLogoutRequested()),
                    icon: const Icon(Icons.logout_rounded, size: 18),
                    label: const Text('Logout'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: const _DealershipBottomNav(),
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
                  style: AppTypography.bodySmall
                      .copyWith(color: Colors.white.withOpacity(0.85)),
                ),
                const SizedBox(height: 4),
                Text(
                  userName,
                  style: AppTypography.h3.copyWith(color: Colors.white),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.store_outlined,
                        color: Colors.white, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      dealershipName,
                      style: AppTypography.bodySmall.copyWith(
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.store_rounded,
                color: Colors.white, size: 32),
          ),
        ],
      ),
    );
  }
}

class _MenuGrid extends StatelessWidget {
  final int pendingRequests;
  final int quotesSent;
  final int activeSalesmenCount;
  final VoidCallback onManageSalesmen;

  const _MenuGrid({
    required this.pendingRequests,
    required this.quotesSent,
    required this.activeSalesmenCount,
    required this.onManageSalesmen,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: AppDimens.space12,
      mainAxisSpacing: AppDimens.space12,
      childAspectRatio: 0.95,
      children: [
        const _MenuTile(
            icon: Icons.dashboard_outlined, label: 'Dashboard\nOverview'),
        _MenuTile(
          icon: Icons.people_outline_rounded,
          label: 'Manage\nSalesmen',
          badge: activeSalesmenCount > 0 ? '$activeSalesmenCount' : null,
          onTap: onManageSalesmen,
        ),
        _MenuTile(
          icon: Icons.request_quote_outlined,
          label: 'Quote\nRequests',
          badge: pendingRequests > 0 ? '$pendingRequests' : null,
          badgeColor: AppColors.error,
        ),
        _MenuTile(
          icon: Icons.send_outlined,
          label: 'My Quotes',
          badge: quotesSent > 0 ? '$quotesSent' : null,
        ),
        const _MenuTile(
          icon: Icons.notifications_none_rounded,
          label: 'Notifications',
        ),
        const _MenuTile(
          icon: Icons.settings_outlined,
          label: 'Account\nSettings',
        ),
      ],
    );
  }
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? badge;
  final Color? badgeColor;
  final VoidCallback? onTap;

  const _MenuTile({
    required this.icon,
    required this.label,
    this.badge,
    this.badgeColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimens.radiusMedium),
      child: Stack(
        children: [
          Container(
            padding: const EdgeInsets.all(AppDimens.space12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppDimens.radiusMedium),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: AppColors.primary, size: 28),
                const SizedBox(height: AppDimens.space8),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          if (badge != null)
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: badgeColor ?? AppColors.primary,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  badge!,
                  style: AppTypography.caption.copyWith(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  const _StatTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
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
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: AppDimens.space12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppTypography.caption),
              Text(value, style: AppTypography.h3.copyWith(color: color)),
            ],
          ),
        ],
      ),
    );
  }
}

class _DealershipBottomNav extends StatelessWidget {
  const _DealershipBottomNav();
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        child: SizedBox(
          height: 64,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: const [
              _NavItem(
                  icon: Icons.dashboard_rounded,
                  label: 'Dashboard',
                  selected: true),
              _NavItem(
                  icon: Icons.request_quote_outlined, label: 'Quotes'),
              _NavCenter(),
              _NavItem(
                  icon: Icons.people_outline_rounded, label: 'Customers'),
              _NavItem(icon: Icons.more_horiz_rounded, label: 'More'),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  const _NavItem({
    required this.icon,
    required this.label,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primary : AppColors.textSecondary;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 2),
        Text(label, style: AppTypography.caption.copyWith(color: color)),
      ],
    );
  }
}

class _NavCenter extends StatelessWidget {
  const _NavCenter();
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Icon(Icons.add, color: Colors.white, size: 28),
    );
  }
}
