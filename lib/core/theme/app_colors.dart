import 'package:flutter/material.dart';

abstract final class AppColors {
  // ── Foundation ──────────────────────────────────────────────────────────────
  static const Color bgPrimary   = Color(0xFF0A0A0A); // Deep Obsidian
  static const Color bgSecondary = Color(0xFF141414); // Soft Onyx
  static const Color bgTertiary  = Color(0xFF1C1C1C); // Elevated Gray

  // ── Brand / Accents ─────────────────────────────────────────────────────────
  static const Color accentPrimary = Color(0xFFD1FF00); // Sulu Lime
  // rgba(209, 255, 0, 0.10) → ARGB: 0x1A = 26 ≈ 10%
  static const Color accentMuted   = Color(0x1AD1FF00);

  // ── Typography ──────────────────────────────────────────────────────────────
  static const Color textPrimary   = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFA1A1AA); // Zinc Gray
  static const Color textTertiary  = Color(0xFF52525B);

  // ── Borders ─────────────────────────────────────────────────────────────────
  static const Color borderSubtle = Color(0xFF27272A);
}
