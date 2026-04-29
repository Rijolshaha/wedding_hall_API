import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color primary      = Color(0xFF6D1A36);
  static const Color primaryLight = Color(0xFF9B2C52);
  static const Color primaryDark  = Color(0xFF4A0F24);

  static const Color gold      = Color(0xFFC9A84C);
  static const Color goldLight = Color(0xFFE8C870);

  static const Color background = Color(0xFFFAF7F2);
  static const Color surface    = Color(0xFFFFFFFF);
  static const Color surfaceAlt = Color(0xFFF5F0E8);

  static const Color textPrimary   = Color(0xFF1C1C1E);
  static const Color textSecondary = Color(0xFF6B6B70);
  static const Color textHint      = Color(0xFFADADB0);

  static const Color border  = Color(0xFFE8E0D5);
  static const Color error   = Color(0xFFD63A3A);
  static const Color success = Color(0xFF2E7D52);

  static const Color primaryTint  = Color(0xFFF5E8ED);
  static const Color primaryTint2 = Color(0xFFD4A0B0);

  static const List<BoxShadow> shadow1 = [
    BoxShadow(color: Color(0x0A000000), blurRadius: 8, offset: Offset(0, 2)),
  ];
  static const List<BoxShadow> shadow2 = [
    BoxShadow(color: Color(0x14000000), blurRadius: 16, offset: Offset(0, 4)),
  ];
  static const List<BoxShadow> shadow3 = [
    BoxShadow(color: Color(0x1F000000), blurRadius: 32, offset: Offset(0, 8)),
  ];
  static const List<BoxShadow> shadowPrimary = [
    BoxShadow(color: Color(0x336D1A36), blurRadius: 32, offset: Offset(0, 12)),
  ];
}
