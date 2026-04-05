import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// PesaSmart Typography Scale
/// Manrope (Display/Headlines) + Inter (Body/Labels)
class AppTypography {
  // ── Display ──────────────────────────────────────────
  static TextStyle displayLg = GoogleFonts.manrope(
    fontSize: 56,
    fontWeight: FontWeight.w800,
    color: AppColors.primary,
    letterSpacing: -1.5,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  static TextStyle displayMd = GoogleFonts.manrope(
    fontSize: 44,
    fontWeight: FontWeight.w700,
    color: AppColors.onSurface,
    letterSpacing: -1.0,
  );

  static TextStyle displaySm = GoogleFonts.manrope(
    fontSize: 36,
    fontWeight: FontWeight.w700,
    color: AppColors.onSurface,
    letterSpacing: -0.5,
  );

  // ── Headline ─────────────────────────────────────────
  static TextStyle headlineLg = GoogleFonts.manrope(
    fontSize: 32,
    fontWeight: FontWeight.w700,
    color: AppColors.onSurface,
  );

  static TextStyle headlineMd = GoogleFonts.manrope(
    fontSize: 28,
    fontWeight: FontWeight.w600,
    color: AppColors.onSurface,
  );

  static TextStyle headlineSm = GoogleFonts.manrope(
    fontSize: 24,
    fontWeight: FontWeight.w600,
    color: AppColors.onSurface,
  );

  // ── Title ─────────────────────────────────────────────
  static TextStyle titleLg = GoogleFonts.inter(
    fontSize: 22,
    fontWeight: FontWeight.w600,
    color: AppColors.onSurface,
  );

  static TextStyle titleMd = GoogleFonts.inter(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.onSurface,
  );

  static TextStyle titleSm = GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.onSurface,
  );

  // ── Body ──────────────────────────────────────────────
  static TextStyle bodyLg = GoogleFonts.inter(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppColors.onSurface,
    height: 1.5,
  );

  static TextStyle bodyMd = GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.onSurface,
    height: 1.5,
  );

  static TextStyle bodySm = GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.onSurfaceVariant,
    height: 1.4,
  );

  // ── Label ─────────────────────────────────────────────
  static TextStyle labelLg = GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.onSurfaceVariant,
    letterSpacing: 0.1,
  );

  static TextStyle labelMd = GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.onSurfaceVariant,
    letterSpacing: 0.5,
  );

  static TextStyle labelSm = GoogleFonts.inter(
    fontSize: 11,
    fontWeight: FontWeight.w400,
    color: AppColors.onSurfaceVariant,
    letterSpacing: 0.5,
  );

  // ── Currency ──────────────────────────────────────────
  static TextStyle currencyHero = GoogleFonts.manrope(
    fontSize: 48,
    fontWeight: FontWeight.w800,
    color: AppColors.primary,
    letterSpacing: -1.0,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  static TextStyle currencyMd = GoogleFonts.inter(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.onSurface,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  static TextStyle currencySm = GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.onSurfaceVariant,
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}
