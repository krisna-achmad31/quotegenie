import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';

/// Splash page — pure visual.
/// AuthCheckRequested di-dispatch di main() sebelum runApp,
/// dan GoRouter redirect akan handle navigate begitu state resolved
/// (AuthAuthenticated / AuthUnauthenticated).
///
/// Splash tidak perlu trigger event apapun — passive page.
class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.directions_car_filled_rounded,
                size: 72, color: Colors.white),
            const SizedBox(height: 16),
            Text(
              AppConstants.appName,
              style: AppTypography.h1.copyWith(color: Colors.white),
            ),
            const SizedBox(height: 8),
            Text(
              'Smart Quote Requests',
              style: AppTypography.bodyMedium.copyWith(
                color: Colors.white.withOpacity(0.85),
              ),
            ),
            const SizedBox(height: 32),
            const SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
