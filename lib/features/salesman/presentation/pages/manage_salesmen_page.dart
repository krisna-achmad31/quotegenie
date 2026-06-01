import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../domain/entities/salesman.dart';
import '../../domain/entities/salesman_profile.dart';
import '../bloc/manage_salesmen_bloc.dart';

class ManageSalesmenPage extends StatelessWidget {
  const ManageSalesmenPage({super.key});

  @override
  Widget build(BuildContext context) {
    final authState = context.read<AuthBloc>().state;
    final dealershipId = authState is AuthAuthenticated
        ? (authState.user.dealershipProfile?.id ?? '')
        : '';

    return BlocProvider(
      create: (_) => sl<ManageSalesmenBloc>()
        ..add(ManageSalesmenLoaded(dealershipId: dealershipId)),
      child: const _ManageSalesmenView(),
    );
  }
}

class _ManageSalesmenView extends StatelessWidget {
  const _ManageSalesmenView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('Manage Salesmen'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline_rounded,
                color: AppColors.primary),
            onPressed: () => context.push(AppRoutes.dealershipAddSalesman),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppDimens.space20),
          child: Column(
            children: [
              const SizedBox(height: AppDimens.space12),
              const _SearchBar(),
              const SizedBox(height: AppDimens.space12),
              Expanded(
                child: BlocBuilder<ManageSalesmenBloc, ManageSalesmenState>(
                  builder: (context, state) {
                    if (state.status == ManageSalesmenStatus.loading) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (state.status == ManageSalesmenStatus.error) {
                      return _ErrorView(message: state.errorMessage ?? 'Error');
                    }
                    final list = state.filteredSalesmen;
                    if (list.isEmpty) return const _EmptyView();
                    return RefreshIndicator(
                      onRefresh: () async => context
                          .read<ManageSalesmenBloc>()
                          .add(const ManageSalesmenRefreshed()),
                      child: ListView.separated(
                        itemCount: list.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: AppDimens.space12),
                        itemBuilder: (_, i) =>
                            _SalesmanCard(salesman: list[i]),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: () => context.push(AppRoutes.dealershipAddSalesman),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar();
  @override
  Widget build(BuildContext context) {
    return TextField(
      onChanged: (v) => context
          .read<ManageSalesmenBloc>()
          .add(ManageSalesmenSearchChanged(v)),
      decoration: InputDecoration(
        hintText: 'Search salesman...',
        prefixIcon: const Icon(Icons.search, color: AppColors.textSecondary),
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusMedium),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusMedium),
          borderSide: const BorderSide(color: AppColors.border),
        ),
      ),
    );
  }
}

class _SalesmanCard extends StatelessWidget {
  final Salesman salesman;
  const _SalesmanCard({required this.salesman});

  Color get _statusColor {
    switch (salesman.status) {
      case SalesmanStatus.active:
        return AppColors.success;
      case SalesmanStatus.pendingActivation:
        return AppColors.warning;
      case SalesmanStatus.inactive:
        return AppColors.textSecondary;
      case SalesmanStatus.removed:
      case SalesmanStatus.unknown:
        return AppColors.error;
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _showActionsBottomSheet(context),
      borderRadius: BorderRadius.circular(AppDimens.radiusMedium),
      child: Container(
        padding: const EdgeInsets.all(AppDimens.space16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimens.radiusMedium),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: AppColors.primary.withOpacity(0.1),
              child: Text(
                _initials(salesman.fullName),
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: AppDimens.space12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          salesman.fullName,
                          style: AppTypography.bodyLarge
                              .copyWith(fontWeight: FontWeight.w600),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: _statusColor.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          salesman.status.displayName,
                          style: AppTypography.caption.copyWith(
                            color: _statusColor,
                            fontWeight: FontWeight.w600,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text('Salesman ID: ${salesman.salesmanCode}',
                      style: AppTypography.caption
                          .copyWith(color: AppColors.textSecondary)),
                  if (salesman.email != null)
                    Text(salesman.email!,
                        style: AppTypography.caption
                            .copyWith(color: AppColors.textSecondary),
                        overflow: TextOverflow.ellipsis),
                  Text(salesman.phoneNumber,
                      style: AppTypography.caption
                          .copyWith(color: AppColors.textSecondary)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded,
                color: AppColors.textDisabled),
          ],
        ),
      ),
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(' ');
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
        .toUpperCase();
  }

  void _showActionsBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppDimens.radiusLarge)),
      ),
      builder: (_) =>
          _ActionsSheet(salesman: salesman, parentContext: context),
    );
  }
}

class _ActionsSheet extends StatelessWidget {
  final Salesman salesman;
  final BuildContext parentContext;
  const _ActionsSheet(
      {required this.salesman, required this.parentContext});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppDimens.space20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(salesman.fullName, style: AppTypography.h4),
          Text(salesman.phoneNumber,
              style: AppTypography.caption
                  .copyWith(color: AppColors.textSecondary)),
          const SizedBox(height: AppDimens.space20),
          if (salesman.status == SalesmanStatus.active)
            _ActionTile(
              icon: Icons.toggle_off_outlined,
              label: 'Deactivate Salesman',
              color: AppColors.warning,
              onTap: () {
                parentContext.read<ManageSalesmenBloc>().add(
                      ManageSalesmenStatusToggled(
                        salesmanId: salesman.id,
                        activate: false,
                      ),
                    );
                Navigator.pop(context);
              },
            )
          else if (salesman.status == SalesmanStatus.inactive)
            _ActionTile(
              icon: Icons.toggle_on_outlined,
              label: 'Activate Salesman',
              color: AppColors.success,
              onTap: () {
                parentContext.read<ManageSalesmenBloc>().add(
                      ManageSalesmenStatusToggled(
                        salesmanId: salesman.id,
                        activate: true,
                      ),
                    );
                Navigator.pop(context);
              },
            ),
          _ActionTile(
            icon: Icons.delete_outline_rounded,
            label: 'Remove Salesman',
            color: AppColors.error,
            onTap: () {
              parentContext
                  .read<ManageSalesmenBloc>()
                  .add(ManageSalesmenRemoved(salesman.id));
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _ActionTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: color),
      title: Text(label,
          style: AppTypography.bodyMedium.copyWith(
              color: color, fontWeight: FontWeight.w500)),
      onTap: onTap,
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.people_outline,
              size: 80, color: AppColors.textDisabled),
          const SizedBox(height: AppDimens.space12),
          Text('No salesmen yet', style: AppTypography.h4),
          const SizedBox(height: AppDimens.space4),
          Text(
            'Tap + to add your first salesman.',
            style: AppTypography.bodySmall
                .copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  const _ErrorView({required this.message});
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: AppColors.error),
          const SizedBox(height: AppDimens.space12),
          Text(message,
              textAlign: TextAlign.center, style: AppTypography.bodyMedium),
        ],
      ),
    );
  }
}
