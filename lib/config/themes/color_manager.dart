import 'package:flutter/material.dart';

// Holds every color used in the app, mapped to the Mishkat green-and-gold identity, in a light and a soft dark palette.
class ColorsManager {
  ColorsManager._();

  // Whether the dark palette is active; changed only through the app theme cubit, which then redraws the app.
  static bool isDark = false;

  // Picks the light or dark value of a color.
  static Color _pick(Color light, Color dark) => isDark ? dark : light;

  // Brand: primary fills headers, buttons and selected states; primaryText is the same green when used for text and icons.
  static Color get primary => _pick(const Color(0xFF0F3D2E), const Color(0xFF235C47));
  static Color get primaryText => _pick(const Color(0xFF0F3D2E), const Color(0xFF8FCDB1));
  static Color get primaryLight => _pick(const Color(0xFFE7EFE9), const Color(0xFF213A30));
  static const Color primaryMiddle = Color(0xFF0A2A20);

  // Deep brand green of the painted night scenes and feature cards, the same in both palettes.
  static const Color brandDeep = Color(0xFF0F3D2E);
  // Brand band behind the home header and the splash: deep green by day, a calmer muted green at night.
  static Color get brandBand => _pick(const Color(0xFF0F3D2E), const Color(0xFF173A2F));
  static const Color secondry = Color(0xFFC9A24A);
  static Color get secondryDark => _pick(const Color(0xFF7A5C14), const Color(0xFFE2C47C));

  // Feedback
  static Color get red => _pick(const Color(0xFFB3261E), const Color(0xFFF08A80));
  static Color get redLight => _pick(const Color(0xFFF9DEDC), const Color(0xFF43261F));

  // Neutrals: a warm cream page in light mode, a soft green-charcoal page in dark mode that is never pure black.
  static Color get grey => _pick(const Color(0xFF5B6B63), const Color(0xFFA9B7AF));
  static Color get greyLight => _pick(const Color(0xFFE6DCC3), const Color(0xFF34433C));
  static Color get greyBackground => _pick(const Color(0xFFF7F2E6), const Color(0xFF151F1B));
  static Color get divider => _pick(const Color(0xFFEAE1CB), const Color(0xFF2B3832));
  static Color get track => _pick(const Color(0xFFEFE7D4), const Color(0xFF2E3B35));
  static Color get darkLight => _pick(const Color(0xFF3E4D46), const Color(0xFFC9D4CE));
  static const Color mutedOnDark = Color(0xFFB9C8BF);
  static Color get black => _pick(const Color(0xFF1B2A24), const Color(0xFFECE8DD));
  static const Color white = Color(0xFFFFFDF8);
  static Color get surface => _pick(const Color(0xFFFFFDF8), const Color(0xFF1E2A25));
  static Color get onSurface => _pick(const Color(0xFF1B2A24), const Color(0xFFECE8DD));
  static const Color transparent = Colors.transparent;

  // Extras kept for completeness of the shared palette
  static Color get blue => _pick(const Color(0xFF2C5D8A), const Color(0xFF8DB6DC));
  static Color get green => _pick(const Color(0xFF2E7D4F), const Color(0xFF7CC89A));
  static const Color yellow = Color(0xFFC9A24A);
  static Color get purple => _pick(const Color(0xFF6B4E8A), const Color(0xFFB9A2D4));
  static Color get lightBlue => _pick(const Color(0xFFDCE8F2), const Color(0xFF203443));

  // Social media brand colors
  static const Color facebook = Color(0xFF1877F2);
  static const Color whatsapp = Color(0xFF25D366);
  static const Color instagramYellow = Color(0xFFFEDA75);
  static const Color instagramOrange = Color(0xFFFA7E1E);
  static const Color instagramPink = Color(0xFFD62976);
  static const Color instagramPurple = Color(0xFF962FBF);
  static const Color instagramBlue = Color(0xFF4F5BD5);

  // Fajr dawn scene
  static const Color nightSky = Color(0xFF061C15);
  static const Color dawnGlow = Color(0xFFE8B45A);
  static const Color mosqueSilhouette = Color(0xFF04140E);
  static const Color windowLight = Color(0xFFF3CF7A);
  static const Color starLight = Color(0xFFFFF6E0);

  // Translucent overlays
  static const Color whiteOverlay = Color(0x0FFFFFFF);
  static const Color whiteBorder = Color(0x24FFFFFF);
  static const Color goldOverlay = Color(0x3DC9A24A);
  static const Color goldBorder = Color(0x73C9A24A);
  static Color get shadow => _pick(const Color(0x1F0F3D2E), const Color(0x40000000));
}
