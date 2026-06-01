import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/auth_purpose.dart';
import 'phone_input_page.dart';

/// Dealer Login page — wrapper di atas PhoneInputPage dengan AuthPurpose.dealerLogin.
/// Bisa tambah branding/welcome screen specific dealer di atasnya kalau perlu.
class DealerLoginPage extends StatelessWidget {
  const DealerLoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const PhoneInputPage(purpose: AuthPurpose.dealerLogin);
  }
}
