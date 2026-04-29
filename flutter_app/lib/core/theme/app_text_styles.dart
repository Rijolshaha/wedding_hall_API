import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTextStyles {
  AppTextStyles._();

  // ── Serif (sarlavhalar) ────────────
  static TextStyle headline1 = const TextStyle(
    fontSize: 32, fontWeight: FontWeight.w700,
    color: AppColors.textPrimary, letterSpacing: 0.3, fontFamily: 'serif',
  );
  static TextStyle headline2 = const TextStyle(
    fontSize: 28, fontWeight: FontWeight.w700,
    color: AppColors.textPrimary, letterSpacing: 0.5, fontFamily: 'serif',
  );
  static TextStyle headline3 = const TextStyle(
    fontSize: 22, fontWeight: FontWeight.w700,
    color: AppColors.textPrimary, fontFamily: 'serif',
  );
  static TextStyle headline4 = const TextStyle(
    fontSize: 18, fontWeight: FontWeight.w600,
    color: AppColors.textPrimary, fontFamily: 'serif',
  );
  static TextStyle headlineWhite = const TextStyle(
    fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white,
    fontFamily: 'serif',
  );

  // ── System Sans (matn) ────────────────────────────
  static TextStyle body1 = const TextStyle(
    fontSize: 16, fontWeight: FontWeight.w400, color: AppColors.textPrimary,
  );
  static TextStyle body2 = const TextStyle(
    fontSize: 14, fontWeight: FontWeight.w400, color: AppColors.textPrimary,
  );
  static TextStyle body2Secondary = const TextStyle(
    fontSize: 14, fontWeight: FontWeight.w400, color: AppColors.textSecondary,
  );
  static TextStyle body3 = const TextStyle(
    fontSize: 13, fontWeight: FontWeight.w400, color: AppColors.textSecondary,
  );
  static TextStyle button = const TextStyle(
    fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white,
    letterSpacing: 0.3,
  );
  static TextStyle label = const TextStyle(
    fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary,
  );
  static TextStyle caption = const TextStyle(
    fontSize: 12, fontWeight: FontWeight.w400, color: AppColors.textSecondary,
  );
  static TextStyle chip = const TextStyle(
    fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textPrimary,
  );
  static TextStyle tabSelected = const TextStyle(
    fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary,
  );
  static TextStyle tabUnselected = const TextStyle(
    fontSize: 14, fontWeight: FontWeight.w400, color: AppColors.textSecondary,
  );
  static TextStyle navLabel = const TextStyle(
    fontSize: 10, fontWeight: FontWeight.w400, color: AppColors.textHint,
  );
  static TextStyle navLabelActive = const TextStyle(
    fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.primary,
  );
  static TextStyle hintStyle = const TextStyle(
    fontSize: 14, fontWeight: FontWeight.w400, color: AppColors.textHint,
  );

  // ── Monospace (raqamlar/narx) ───────────────────
  static TextStyle price = const TextStyle(
    fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.primary,
    fontFamily: 'monospace',
  );
  static TextStyle priceLarge = const TextStyle(
    fontSize: 20, fontWeight: FontWeight.w600, color: AppColors.primary,
    fontFamily: 'monospace',
  );
}
