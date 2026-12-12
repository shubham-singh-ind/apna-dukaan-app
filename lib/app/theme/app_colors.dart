import 'package:material_ui/material_ui.dart';

/// Brand + semantic colours. Indigo matches the website (Tailwind indigo-600).
abstract final class AppColors {
  static const brand = Color(0xFF4F46E5);
  static const brandDark = Color(0xFF3730A3);
  static const accent = Color(0xFFF59E0B); // warm amber for highlights

  static const background = Color(0xFFF6F7FB);
  static const surface = Colors.white;
  static const border = Color(0xFFE6E8F0);
  static const textPrimary = Color(0xFF0F172A);
  static const textSecondary = Color(0xFF64748B);

  static const success = Color(0xFF15803D);
  static const successBg = Color(0xFFDCFCE7);
  static const warning = Color(0xFFB45309);
  static const warningBg = Color(0xFFFEF3C7);
  static const danger = Color(0xFFB91C1C);
  static const dangerBg = Color(0xFFFEE2E2);
  static const neutral = Color(0xFF475569);
  static const neutralBg = Color(0xFFF1F5F9);

  static const brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF6366F1), brand, brandDark],
  );
}
