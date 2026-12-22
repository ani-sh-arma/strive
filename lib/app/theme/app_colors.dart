import 'package:flutter/material.dart';

/// True OLED obsidian color tokens and semantic heatmap palette for MyoForge.
///
/// Surface hierarchy runs strictly from deep obsidian black ([oledBackground])
/// up to elevated slate pills ([surfaceHighest]), separated by crisp 1px
/// hairline borders ([borderSubtle]) rather than heavy drop shadows.
abstract final class AppColors {
  // Core OLED Surfaces
  static const Color oledBackground = Color(0xFF05070B);
  static const Color surfaceBase = Color(0xFF0C1018);
  static const Color surfaceElevated = Color(0xFF131924);
  static const Color surfaceHighest = Color(0xFF1B2333);

  // Borders & Dividers
  static const Color borderSubtle = Color(0xFF222B3B);
  static const Color borderStrong = Color(0xFF324056);

  // Typography Hierarchy
  static const Color textPrimary = Color(0xFFF4F7FB);
  static const Color textSecondary = Color(0xFF9CA9BC);
  static const Color textMuted = Color(0xFF667387);
  static const Color textOnAccent = Color(0xFF04110C);

  // Brand & Semantic Accents
  static const Color accentEmerald = Color(0xFF18E096);
  static const Color accentEmeraldDeep = Color(0xFF0BAA70);
  static const Color accentCyan = Color(0xFF38BDF8);
  static const Color accentAmber = Color(0xFFF59E0B);
  static const Color accentAmberDeep = Color(0xFFD97706);
  static const Color accentCoral = Color(0xFFFF5A5F);
  static const Color accentCoralDeep = Color(0xFFDC2626);
  static const Color accentViolet = Color(0xFF8B5CF6);
  static const Color accentIndigo = Color(0xFF6366F1);

  // Heatmap Semantic Palette (Matches 3D WebGL Viewer Hex Contract)
  static const Color zeroSets = Color(0xFF262F3E);
  static const Color lowAmber = Color(0xFFF59E0B);
  static const Color optimalEmerald = Color(0xFF18E096);
  static const Color highCoral = Color(0xFFFF5A5F);
  static const Color recoveryFreshCyan = Color(0xFF38BDF8);

  // Rank Tier Accents
  static const Color rankBronze = Color(0xFFCD7F32);
  static const Color rankSilver = Color(0xFFC0CBD8);
  static const Color rankGold = Color(0xFFFACC15);
  static const Color rankPlatinum = Color(0xFF67E8F9);
  static const Color rankDiamond = Color(0xFF60A5FA);
  static const Color rankObsidian = Color(0xFFA78BFA);
  static const Color rankApex = Color(0xFF18E096);

  // Utility
  static const Color scrim = Color(0xB805070B);
  static const Color transparent = Colors.transparent;
}

/// Selective, purposeful gradients reserved strictly for high-value focal points.
///
/// **Do use on:** Rank/Hero banners, primary workout CTA, XP progress bar fill,
/// active streak/intensity flame badges, and subtle hero surface sheen.
/// **Do NOT use on:** Every list card, exercise row, settings tile, or bottom bar.
abstract final class AppGradients {
  /// Subtle dark atmospheric hero surface for the main dashboard/rank header.
  static const LinearGradient obsidianHero = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF162131),
      Color(0xFF0E1420),
      Color(0xFF090D14),
    ],
    stops: [0.0, 0.55, 1.0],
  );

  /// Primary active workout CTA and XP bar fill gradient.
  static const LinearGradient kineticEmerald = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [
      Color(0xFF18E096),
      Color(0xFF0FC7A8),
    ],
  );

  /// Streak multiplier and high-intensity flame badge gradient.
  static const LinearGradient moltenAmber = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFFBBF24),
      Color(0xFFF97316),
    ],
  );

  /// Reserved for Obsidian/Apex rank highlights and milestone banners.
  static const LinearGradient rankObsidian = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF6366F1),
      Color(0xFF8B5CF6),
      Color(0xFF18E096),
    ],
    stops: [0.0, 0.52, 1.0],
  );

  /// Ultra-subtle overhead rim sheen inside the 3D heatmap stage or focal hero card.
  static const LinearGradient surfaceSheen = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0x18FFFFFF),
      Color(0x05FFFFFF),
      Color(0x00FFFFFF),
    ],
    stops: [0.0, 0.35, 1.0],
  );
}
