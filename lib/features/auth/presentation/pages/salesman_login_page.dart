import 'package:flutter/material.dart';

import '../../domain/entities/auth_purpose.dart';
import 'phone_input_page.dart';

class SalesmanLoginPage extends StatelessWidget {
  const SalesmanLoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const PhoneInputPage(purpose: AuthPurpose.salesmanLogin);
  }
}
