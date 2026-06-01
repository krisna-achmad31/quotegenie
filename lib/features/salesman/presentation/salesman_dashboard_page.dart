import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../auth/presentation/bloc/auth_bloc.dart';

class SalesmanDashboardPage extends StatelessWidget {
  const SalesmanDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Salesman Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            onPressed: () =>
                context.read<AuthBloc>().add(const AuthLogoutRequested()),
          ),
        ],
      ),
      body: Center(
        child: Text(
          'Salesman Dashboard\n(Placeholder — to be built next)',
          textAlign: TextAlign.center,
          style: AppTypography.bodyLarge
              .copyWith(color: AppColors.textSecondary),
        ),
      ),
    );
  }
}
