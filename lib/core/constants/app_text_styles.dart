import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_font.dart';

class AppTextStyles {
  AppTextStyles._();

  static const TextStyle h1 = TextStyle(
    fontFamily: AppFontFamily.poppins,
    fontSize: 32,
    fontWeight: AppFontWeight.bold,
    color: AppColors.textPrimary,
  );

  static const TextStyle h2 = TextStyle(
    fontFamily: AppFontFamily.poppins,
    fontSize: 24,
    fontWeight: AppFontWeight.bold,
    color: AppColors.textPrimary,
  );

  static const TextStyle h3 = TextStyle(
    fontFamily: AppFontFamily.poppins,
    fontSize: 20,
    fontWeight: AppFontWeight.semiBold,
    color: AppColors.textPrimary,
  );

  static const TextStyle h4 = TextStyle(
    fontFamily: AppFontFamily.poppins,
    fontSize: 18,
    fontWeight: AppFontWeight.semiBold,
    color: AppColors.textPrimary,
  );

  static const TextStyle bodyL = TextStyle(
    fontFamily: AppFontFamily.poppins,
    fontSize: 16,
    fontWeight: AppFontWeight.regular,
    color: AppColors.textPrimary,
  );

  static const TextStyle bodyM = TextStyle(
    fontFamily: AppFontFamily.poppins,
    fontSize: 14,
    fontWeight: AppFontWeight.regular,
    color: AppColors.textSecondary,
  );

  static const TextStyle bodyS = TextStyle(
    fontFamily: AppFontFamily.poppins,
    fontSize: 12,
    fontWeight: AppFontWeight.regular,
    color: AppColors.textMuted,
  );

  static const TextStyle scoreNumber = TextStyle(
    fontFamily: AppFontFamily.poppins,
    fontSize: 64,
    fontWeight: AppFontWeight.extraBold,
    color: AppColors.gold,
  );

  static const TextStyle mono = TextStyle(
    fontFamily: AppFontFamily.poppins,
    fontSize: 14,
    fontWeight: AppFontWeight.medium,
    color: AppColors.textPrimary,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static const TextStyle monoL = TextStyle(
    fontFamily: AppFontFamily.poppins,
    fontSize: 20,
    fontWeight: AppFontWeight.bold,
    color: AppColors.textPrimary,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static const TextStyle label = TextStyle(
    fontFamily: AppFontFamily.poppins,
    fontSize: 11,
    fontWeight: AppFontWeight.semiBold,
    color: AppColors.textMuted,
    letterSpacing: 1.2,
  );

  static const TextStyle button = TextStyle(
    fontFamily: AppFontFamily.poppins,
    fontSize: 16,
    fontWeight: AppFontWeight.bold,
    color: AppColors.textOnGold,
  );

  static const TextStyle buttonSecondary = TextStyle(
    fontFamily: AppFontFamily.poppins,
    fontSize: 16,
    fontWeight: AppFontWeight.semiBold,
    color: AppColors.textPrimary,
  );
}
