import 'package:flutter/material.dart';

/// Color palette QuoteGenie. Diambil dari UI design klien.
/// Primary: Biru (Customer flow & main brand)
/// Secondary: Ungu (Email/Apple flow accent)
/// Tertiary: Hijau (Success / Dealership)
class AppColors {
  AppColors._();

  // Brand
  static const Color primary = Color(0xFF1E5BFF);       // Biru utama
  static const Color primaryDark = Color(0xFF1646CC);
  static const Color primaryLight = Color(0xFF4C7DFF);

  static const Color secondary = Color(0xFF7B3FF2);     // Ungu (Email flow)
  static const Color tertiary = Color(0xFF22C55E);      // Hijau (success/dealership)

  // Semantic
  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  // Neutrals
  static const Color background = Color(0xFFF8F9FB);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF1F3F8);

  // Text
  static const Color textPrimary = Color(0xFF111827);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textDisabled = Color(0xFF9CA3AF);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // Borders & dividers
  static const Color border = Color(0xFFE5E7EB);
  static const Color divider = Color(0xFFEDEFF3);

  // Status indicator (quote status)
  static const Color statusNew = Color(0xFF3B82F6);          // biru
  static const Color statusInProgress = Color(0xFFF59E0B);   // oranye
  static const Color statusSent = Color(0xFF8B5CF6);         // ungu
  static const Color statusViewed = Color(0xFF06B6D4);       // cyan
  static const Color statusShortlisted = Color(0xFFEC4899);  // pink
  static const Color statusAccepted = Color(0xFF22C55E);     // hijau
  static const Color statusClosed = Color(0xFF6B7280);       // abu
  static const Color statusExpired = Color(0xFFEF4444);      // merah
}
