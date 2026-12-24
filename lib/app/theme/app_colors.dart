import 'package:flutter/material.dart';

/// Warm matte graphite and chalk-white color system for STRIVE.
///
/// The palette stays intentionally quiet so the 3D sculpted humanoid remains
/// the single focal centerpiece. Surface depth moves softly from [canvas] up
/// to [surfaceControl], separated by whisper-quiet hairline borders
/// ([borderSubtle]) rather than drop shadows or glowing washes.
abstract final class AppColors {
  // Canonical Semantic Aliases (Warm Matte Graphite + Chalk White)
  static const Color canvas = Color(0xFF0E0F12);
  static const Color surface = Color(0xFF17191E);
  static const Color surfaceRaised = Color(0xFF1F2229);
  static const Color surfaceControl = Color(0xFF282C35);

  static const Color ink = Color(0xFFF3F2EE);
  static const Color inkSecondary = Color(0xFF9BA0AB);
  static const Color inkMuted = Color(0xFF7D8391);

  static const Color primaryCta = Color(0xFFF3F2EE);
  static const Color focusBlue = Color(0xFF4F8EF7);
  static const Color sageMint = Color(0xFF34B88A);
  static const Color ochre = Color(0xFFE5A93C);
  static const Color mutedCoral = Color(0xFFE05A5A);

  // Core Surfaces (Legacy-compatible names mapped to refined tones)
  static const Color oledBackground = canvas;
  static const Color surfaceBase = surface;
  static const Color surfaceElevated = surfaceRaised;
  static const Color surfaceHighest = surfaceControl;

  // Borders & Dividers
  static const Color borderSubtle = Color(0xFF262A33);
  static const Color borderStrong = Color(0xFF363C49);

  // Typography Hierarchy (Legacy-compatible names mapped to refined tones)
  static const Color textPrimary = ink;
  static const Color textSecondary = inkSecondary;
  static const Color textMuted = inkMuted;
  static const Color textOnAccent = canvas;

  // Brand & Semantic Accents (Calm, functional — no acid neon)
  static const Color accentEmerald = sageMint;
  static const Color accentEmeraldDeep = Color(0xFF26966F);
  static const Color accentCyan = focusBlue;
  static const Color accentAmber = ochre;
  static const Color accentAmberDeep = Color(0xFFC48A25);
  static const Color accentCoral = mutedCoral;
  static const Color accentCoralDeep = Color(0xFFBD4242);
  static const Color accentViolet = Color(0xFF8B7FD9);
  static const Color accentIndigo = Color(0xFF6B7CF0);

  // Heatmap Semantic Palette (Matches Native 3D Anatomy Viewer)
  static const Color zeroSets = Color(0xFF3E4452);
  static const Color lowAmber = ochre;
  static const Color optimalEmerald = sageMint;
  static const Color highCoral = mutedCoral;
  static const Color recoveryFreshCyan = Color(0xFF4DA8DA);

  // Rank Tier Accents
  static const Color rankBronze = Color(0xFFC48647);
  static const Color rankSilver = Color(0xFFC2C7D1);
  static const Color rankGold = Color(0xFFE5BD4C);
  static const Color rankPlatinum = Color(0xFF7BC2D6);
  static const Color rankDiamond = Color(0xFF699DF2);
  static const Color rankObsidian = Color(0xFF9C91D9);
  static const Color rankApex = sageMint;

  // Utility
  static const Color scrim = Color(0xC20E0F12);
  static const Color transparent = Colors.transparent;
}

/// Restrained tonal gradients retained for purposeful focal surfaces and bars.
///
/// Primary buttons default to flat chalk-white ([AppColors.primaryCta]) with
/// zero glow. Use these subtle gradients only for progress fills, hero surface
/// tone shifts, or rank badges—never as decorative washes on list cards.
abstract final class AppGradients {
  /// Whisper-subtle matte graphite surface shift for focal hero containers.
  static const LinearGradient obsidianHero = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF1A1D24),
      Color(0xFF14161B),
    ],
  );

  /// Calm sage-mint progress fill for XP, quest, and volume bars.
  static const LinearGradient kineticEmerald = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [
      Color(0xFF34B88A),
      Color(0xFF2AA37A),
    ],
  );

  /// Warm ochre gradient for streak and intensity highlights.
  static const LinearGradient moltenAmber = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFE5A93C),
      Color(0xFFCF912C),
    ],
  );

  /// Restrained tonal triad reserved for rank badges and milestone banners.
  static const LinearGradient rankObsidian = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF4F8EF7),
      Color(0xFF8B7FD9),
      Color(0xFF34B88A),
    ],
    stops: [0.0, 0.52, 1.0],
  );

  /// Ultra-subtle overhead rim sheen inside the 3D heatmap stage.
  static const LinearGradient surfaceSheen = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0x10FFFFFF),
      Color(0x04FFFFFF),
      Color(0x00FFFFFF),
    ],
    stops: [0.0, 0.35, 1.0],
  );
}
