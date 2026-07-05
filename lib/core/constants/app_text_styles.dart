import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_values.dart';
// TODO: Jangan lupa import AppColors dan AppValues

class AppTextStyles {
  AppTextStyles._();

  // ==========================================
  // HEADINGS & TITLES
  // ==========================================

  static const TextStyle heading = TextStyle(
    fontSize: AppValues.fontHeading, // 28
    fontWeight: FontWeight.w900,
    color: AppColors.textPrimary,
    letterSpacing: -0.5,
  );

  static const TextStyle title = TextStyle(
    fontSize: AppValues.fontTitle, // 22
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
  );

  static const TextStyle subtitle = TextStyle(
    fontSize: AppValues.fontSubtitle, // 18
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  // ==========================================
  // BODY LARGE (16px)
  // ==========================================

  static const TextStyle bodyLg = TextStyle(
    fontSize: AppValues.fontBodyLg,
    fontWeight: FontWeight.normal,
    color: AppColors.textPrimary,
  );

  static const TextStyle bodyLgSecondary = TextStyle(
    fontSize: AppValues.fontBodyLg,
    fontWeight: FontWeight.normal,
    color: AppColors.textSecondary,
  );

  static const TextStyle bodyLgSemiBold = TextStyle(
    fontSize: AppValues.fontBodyLg,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  // ==========================================
  // BODY DEFAULT (14px)
  // ==========================================

  static const TextStyle body = TextStyle(
    fontSize: AppValues.fontBody,
    fontWeight: FontWeight.normal,
    color: AppColors.textPrimary,
  );

  static const TextStyle bodySecondary = TextStyle(
    fontSize: AppValues.fontBody,
    fontWeight: FontWeight.normal,
    color: AppColors.textSecondary,
  );

  static const TextStyle bodyMuted = TextStyle(
    fontSize: AppValues.fontBody,
    fontWeight: FontWeight.normal,
    color: AppColors.textMuted,
  );

  static const TextStyle bodySemiBold = TextStyle(
    fontSize: AppValues.fontBody,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  // ==========================================
  // CAPTIONS & SMALL TEXT (12px)
  // ==========================================

  static const TextStyle caption = TextStyle(
    fontSize: AppValues.fontCaption,
    fontWeight: FontWeight.normal,
    color: AppColors.textSecondary,
  );

  static const TextStyle captionMuted = TextStyle(
    fontSize: AppValues.fontCaption,
    fontWeight: FontWeight.normal,
    color: AppColors.textMuted,
  );

  static const TextStyle captionSemiBold = TextStyle(
    fontSize: AppValues.fontCaption,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  // ==========================================
  // SPECIAL PURPOSE
  // ==========================================

  /// Teks untuk tombol atau link yang bisa di-klik
  static const TextStyle action = TextStyle(
    fontSize: AppValues.fontBody,
    fontWeight: FontWeight.bold,
    color: AppColors.primary,
  );
}
