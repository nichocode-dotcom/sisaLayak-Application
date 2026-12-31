import 'package:material_ui/material_ui.dart';

/// Shared color tokens based on DESIGN.md.
abstract final class AppColors {
  static const Color primary = Color(0xFF2FB996);
  static const Color primaryDark = Color(0xFF1E8E72);
  static const Color primaryAction = Color(0xFF176B56);
  static const Color primarySoft = Color(0xFFE8F8F4);

  // Hero header palette (Soft Mint Wash: edit these 5 tokens to restyle all hero headers).
  static const Color headerBackground = Color(0xFFE6F4EF);
  static const Color headerSurface = Colors.white;
  static const Color headerBorder = Color(0xFFD3E8E0);
  static const Color headerTextPrimary = Color(0xFF1A2421);
  static const Color headerTextSecondary = Color(0xFF3F524C);

  static const Color accentOrange = Color(0xFFF46A25);
  static const Color accentAmber = Color(0xFFF6B12D);

  static const Color surface = Colors.white;
  static const Color background = Color(0xFFF8FAF9);

  static const Color textPrimary = Color(0xFF1A2421);
  static const Color textSecondary = Color(0xFF46534F);
  static const Color textMuted = Color(0xFF647470);

  static const Color border = Color(0xFFE2EBE8);
  static const Color inputBorder = Color(0xFF879792);

  static const Color statusSuccess = Color(0xFF22A06B);
  static const Color statusDanger = Color(0xFFB3261E);
  static const Color statusDangerSoft = Color(0xFFFCE8E6);
  static const Color statusWarning = Color(0xFF9A3412);
  static const Color statusWarningSoft = Color(0xFFFFF4ED);
  static const Color neutralSoft = Color(0xFFF1F4F3);
}
