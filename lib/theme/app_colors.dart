import 'package:flutter/material.dart';

/// PesaSmart Design System — Color Tokens from Stitch
/// Deep Forest Dark Theme for the Kenyan Market
class AppColors {
  // Core Brand Colors
  static const primary = Color(0xFF66DF6E);
  static const primaryContainer = Color(0xFF39B54A);
  static const onPrimary = Color(0xFF00390C);
  static const onPrimaryContainer = Color(0xFF003F0E);
  static const primaryFixed = Color(0xFF82FC87);
  static const primaryFixedDim = Color(0xFF66DF6E);

  // Secondary
  static const secondary = Color(0xFFB5CDB8);
  static const secondaryContainer = Color(0xFF374C3C);
  static const onSecondary = Color(0xFF213526);
  static const onSecondaryContainer = Color(0xFFA4BBA7);
  static const secondaryFixed = Color(0xFFD0E9D3);
  static const secondaryFixedDim = Color(0xFFB5CDB8);

  // Tertiary (Success / Highlight)
  static const tertiary = Color(0xFF31E193);
  static const tertiaryContainer = Color(0xFF00B572);
  static const onTertiary = Color(0xFF003920);
  static const onTertiaryContainer = Color(0xFF003E24);
  static const tertiaryFixed = Color(0xFF59FEAD);
  static const tertiaryFixedDim = Color(0xFF31E193);

  // Surface / Background (Deep Forest)
  static const background = Color(0xFF0D150F);
  static const surface = Color(0xFF0D150F);
  static const surfaceDim = Color(0xFF0D150F);
  static const surfaceBright = Color(0xFF333B34);
  static const surfaceContainer = Color(0xFF19221B);
  static const surfaceContainerHigh = Color(0xFF242C25);
  static const surfaceContainerHighest = Color(0xFF2E3730);
  static const surfaceContainerLow = Color(0xFF151D17);
  static const surfaceContainerLowest = Color(0xFF08100A);
  static const surfaceVariant = Color(0xFF2E3730);
  static const surfaceTint = Color(0xFF66DF6E);

  // On Surface
  static const onBackground = Color(0xFFDCE5DB);
  static const onSurface = Color(0xFFDCE5DB);
  static const onSurfaceVariant = Color(0xFFBDCAB8);
  static const inverseSurface = Color(0xFFDCE5DB);
  static const inverseOnSurface = Color(0xFF2A322C);
  static const inversePrimary = Color(0xFF006E20);

  // Error
  static const error = Color(0xFFFFB4AB);
  static const errorContainer = Color(0xFF93000A);
  static const onError = Color(0xFF690005);
  static const onErrorContainer = Color(0xFFFFDAD6);

  // Outline
  static const outline = Color(0xFF879483);
  static const outlineVariant = Color(0xFF3E4A3C);

  // Glassmorphism
  static Color glassBackground = const Color(0xFF66DF6E).withValues(alpha: 0.10);
  static Color glassBorder = const Color(0xFF66DF6E).withValues(alpha: 0.15);

  // Gradients
  static const primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF66DF6E), Color(0xFF39B54A)],
  );

  static const surfaceGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF19221B), Color(0xFF0D150F)],
  );

  static const cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF242C25), Color(0xFF19221B)],
  );

  // Category Colors
  static const catFood = Color(0xFFFF6B6B);
  static const catTransport = Color(0xFF4ECDC4);
  static const catShopping = Color(0xFFFFE66D);
  static const catBills = Color(0xFF6C5CE7);
  static const catMpesa = Color(0xFF00B894);
  static const catSalary = Color(0xFF66DF6E);
  static const catLoans = Color(0xFFFF7675);
  static const catSavings = Color(0xFF74B9FF);
  static const catOther = Color(0xFFBDCAB8);
}
