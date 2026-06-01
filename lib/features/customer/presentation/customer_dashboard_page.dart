import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:go_router/go_router.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_typography.dart';
import '../../auth/presentation/bloc/auth_bloc.dart';

/// Customer Dashboard — sesuai Image 2 screen #10.
/// Placeholder Phase 1 — akan dilengkapi dengan Request Quote flow nanti.
class CustomerDashboardPage extends StatelessWidget {
  const CustomerDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: 'Quote',
                style: AppTypography.h4.copyWith(color: AppColors.textPrimary),
              ),
              TextSpan(
                text: 'Genie',
                style: AppTypography.h4.copyWith(color: AppColors.primary),
              ),
            ],
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            onPressed: () =>
                context.read<AuthBloc>().add(const AuthLogoutRequested()),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppDimens.space24),
          child: BlocBuilder<AuthBloc, AuthState>(
            builder: (context, state) {
              final name =
                  state is AuthAuthenticated ? state.user.fullName : 'Guest';
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Hi ${name.split(" ").first} 👋',
                              style: AppTypography.h2,
                            ),
                            const SizedBox(height: AppDimens.space4),
                            Text(
                              'What vehicle are you looking for?',
                              style: AppTypography.bodyMedium.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.directions_car,
                          size: 64, color: AppColors.primary),
                    ],
                  ),
                  const SizedBox(height: AppDimens.space24),
                  _RequestQuoteCard(),
                  const SizedBox(height: AppDimens.space24),
                  Row(
                    children: [
                      Expanded(
                          child: _MenuTile(
                              icon: Icons.description_outlined,
                              label: 'My Quotes',
                              count: '0')),
                      const SizedBox(width: AppDimens.space12),
                      Expanded(
                          child: _MenuTile(
                              icon: Icons.bookmark_border_rounded,
                              label: 'Saved Searches',
                              count: '0')),
                    ],
                  ),
                  const SizedBox(height: AppDimens.space12),
                  Row(
                    children: [
                      Expanded(
                          child: _MenuTile(
                              icon: Icons.chat_bubble_outline_rounded,
                              label: 'Messages',
                              count: '0')),
                      const SizedBox(width: AppDimens.space12),
                      Expanded(
                          child: _MenuTile(
                              icon: Icons.person_outline_rounded,
                              label: 'My Profile')),
                    ],
                  ),
                  const SizedBox(height: AppDimens.space40),
                  Center(
                    child: Text(
                      'Customer Dashboard (Phase 1 placeholder)',
                      style: AppTypography.caption
                          .copyWith(color: AppColors.textDisabled),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
      bottomNavigationBar: const _BottomNav(),
    );
  }
}

class _RequestQuoteCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => context.push(AppRoutes.requestQuote),
      borderRadius: BorderRadius.circular(AppDimens.radiusLarge),
      child: Container(
        padding: const EdgeInsets.all(AppDimens.space20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.primary, AppColors.primaryDark],
          ),
          borderRadius: BorderRadius.circular(AppDimens.radiusLarge),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.request_quote_outlined,
                  color: Colors.white, size: 24),
            ),
            const SizedBox(width: AppDimens.space16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Request a Quote',
                    style: AppTypography.h4.copyWith(color: Colors.white),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'New, Used or Demo vehicles',
                    style: AppTypography.bodySmall
                        .copyWith(color: Colors.white.withOpacity(0.85)),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Colors.white),
          ],
        ),
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? count;

  const _MenuTile({required this.icon, required this.label, this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimens.space16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusMedium),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.primary, size: 24),
          const SizedBox(height: AppDimens.space12),
          Text(label,
              style: AppTypography.bodyMedium
                  .copyWith(fontWeight: FontWeight.w500)),
          if (count != null)
            Text('($count)',
                style: AppTypography.caption
                    .copyWith(color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  const _BottomNav();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        child: SizedBox(
          height: 64,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: const [
              _NavItem(icon: Icons.home_rounded, label: 'Home', selected: true),
              _NavItem(icon: Icons.description_outlined, label: 'Quotes'),
              _NavCenter(),
              _NavItem(
                  icon: Icons.chat_bubble_outline_rounded, label: 'Messages'),
              _NavItem(icon: Icons.person_outline_rounded, label: 'Profile'),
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
