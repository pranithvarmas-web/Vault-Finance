import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Background layers
  static const Color background  = Color(0xFF0A0E1A);
  static const Color surface     = Color(0xFF131929);
  static const Color card        = Color(0xFF1C2537);
  static const Color cardBorder  = Color(0xFF2A3550);

  // Brand accent — gold
  static const Color gold        = Color(0xFFF5A623);
  static const Color goldLight   = Color(0xFFFFD080);
  static const Color goldMuted   = Color(0xFF7A5318);
  static const Color textOnGold  = Color(0xFF0A0E1A);

  // Semantic
  static const Color success     = Color(0xFF00C48C);
  static const Color successDim  = Color(0x3300C48C);
  static const Color danger      = Color(0xFFFF6B6B);
  static const Color dangerDim   = Color(0x33FF6B6B);
  static const Color warning     = Color(0xFFFF9F43);
  static const Color warningDim  = Color(0x33FF9F43);
  static const Color info        = Color(0xFF4A90D9);
  static const Color infoDim     = Color(0x334A90D9);

  // Text
  static const Color textPrimary   = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF8B9CB6);
  static const Color textMuted     = Color(0xFF4A5568);

  // Score band colors — indexed by score range
  static Color scoreColor(double score) {
    if (score >= 86) return success;
    if (score >= 71) return info;
    if (score >= 51) return gold;
    if (score >= 31) return warning;
    return danger;
  }

  static Color scoreDimColor(double score) {
    if (score >= 86) return successDim;
    if (score >= 71) return infoDim;
    if (score >= 51) return Color(0x33F5A623);
    if (score >= 31) return warningDim;
    return dangerDim;
  }

  static String scoreLabel(double score) {
    if (score >= 86) return 'Thriving';
    if (score >= 71) return 'Stable';
    if (score >= 51) return 'Building';
    if (score >= 31) return 'Struggling';
    return 'Critical';
  }
}
