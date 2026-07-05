import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF1E3A8A);
  static const Color primaryLight = Color(0xFF3B5FC4);
  static const Color primaryDark = Color(0xFF152C69);

  static const Color secondary = Color(0xFF14B8A6);
  static const Color secondaryLight = Color(0xFF5EEAD4);
  static const Color secondaryDark = Color(0xFF0F766E);

  static const Color tertiary = Color(0xFFF8FAFC);
  static const Color neutral = Color(0xFF64748B);

  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);
  static const Color textMuted = Color(0xFF94A3B8);
  static const Color textDisabled = Color(0xFFCBD5E1);
  static const Color textOnPrimary = Color(0xFFFFFFFF);
  static const Color textOnSecondary = Color(0xFFFFFFFF);
  static const Color textLink = secondaryDark;

  static const Color background = Color(0xFFFFFFFF);
  static const Color surface = Color(
    0xFFF8FAFC,
  ); // = tertiary, dipakai buat card/section bg
  static const Color surfaceAlt = Color(
    0xFFF1F5F9,
  ); // bg sedikit lebih gelap dari surface

  static const Color border = Color(0xFFE2E8F0);
  static const Color borderStrong = Color(0xFFCBD5E1);
  static const Color divider = Color(0xFFE2E8F0);

  static const Color success = Color(0xFF16A34A);
  static const Color successBg = Color(0xFFDCFCE7);

  static const Color error = Color(0xFFDC2626);
  static const Color errorBg = Color(0xFFFEE2E2);

  static const Color warning = Color(0xFFD97706);
  static const Color warningBg = Color(0xFFFEF3C7);

  static const Color info = Color(0xFF2563EB);
  static const Color infoBg = Color(0xFFDBEAFE);

  static const Color ticketValid = success;
  static const Color ticketUsed = neutral;
  static const Color ticketExpired = error;
  static const Color ticketPending = warning;

  static const Color overlay = Color(0x66000000);
  static const Color shadow = Color(0x1A000000);

  static const Color transparent = Colors.transparent;
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
}
