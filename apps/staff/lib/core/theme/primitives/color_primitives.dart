import 'package:flutter/material.dart';

/// Raw color palette (primitives). No semantic meaning.
class ColorPrimitives {
  ColorPrimitives._();

  // ── Gray scale ─────────────────────────────────────────────────────
  static const Color gray600 = Color(0xFF4B5563);
  static const Color gray900 = Color(0xFF111827);
  static const Color gray100 = Color(0xFFF3F4F6);
  static const Color gray200 = Color(0xFFE5E7EB);
  static const Color gray300 = Color(0xFFD1D5DB);
  static const Color gray700 = Color(0xFF374151);

  // ── Primary (orange) ───────────────────────────────────────────────
  static const Color orange500 = Color(0xFFF97316);
  static const Color orange600 = Color(0xFFEA580C);

  // ── Secondary (emerald) ───────────────────────────────────────────
  static const Color darkYellow = Color(0xFFE88723);
  static const Color green = Color(0xFF0EA33E);

  // ── Semantic ──────────────────────────────────────────────────────
  static const Color red500 = Color(0xFFEF4444);
  static const Color red400 = Color(0xFFF87171);

  // ── Neutrals ──────────────────────────────────────────────────────
  static const Color white = Colors.white;
  static const Color black = Colors.black;

  // ── Button states ───────────────────────────────────────────────────
  static const Color buttonDisabledLight = Color(0xFFE0E0E0);
  static const Color buttonDisabledDark = Color(0xFF424242);

  // ── Dark mode ─────────────────────────────────────────────────────
  static const Color surfaceDark = Color(0xFF15151A);
  static const Color textOnDark = Color(0xFFF8FAFC);
}
