import 'package:flutter/material.dart';

class AppColors {
  // Primary & Accent Colors
  static const Color primary = Color(0xFF4F46E5); // Indigo 600
  static const Color primaryLight = Color(0xFF6366F1); // Indigo 500
  static const Color primaryDark = Color(0xFF4338CA); // Indigo 700
  static const Color primarySoft = Color(0xFFEEF2FF); // Indigo 50

  // Secondary Accent
  static const Color secondary = Color(0xFF0EA5E9); // Ocean Sky
  static const Color secondarySoft = Color(0xFFE0F2FE);

  // Status & Priority Colors
  static const Color success = Color(0xFF10B981); // Emerald 500
  static const Color successSoft = Color(0xFFECFDF5);
  static const Color warning = Color(0xFFF59E0B); // Amber 500
  static const Color warningSoft = Color(0xFFFFFBEB);
  static const Color danger = Color(0xFFEF4444); // Rose 500
  static const Color dangerSoft = Color(0xFFFEF2F2);
  static const Color info = Color(0xFF3B82F6); // Blue 500
  static const Color infoSoft = Color(0xFFEFF6FF);

  // Priority Specific
  static const Color priorityUrgent = Color(0xFFDC2626); // Red 600
  static const Color priorityUrgentSoft = Color(0xFFFEE2E2);
  static const Color priorityHigh = Color(0xFFEA580C); // Orange 600
  static const Color priorityHighSoft = Color(0xFFFFEDD5);
  static const Color priorityMedium = Color(0xFF2563EB); // Blue 600
  static const Color priorityMediumSoft = Color(0xFFDBEAFE);
  static const Color priorityLow = Color(0xFF64748B); // Slate 500
  static const Color priorityLowSoft = Color(0xFFF1F5F9);

  // Light Mode Palette
  static const Color lightBg = Color(0xFFF8FAFC); // Slate 50
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceAlt = Color(0xFFF1F5F9); // Slate 100
  static const Color lightBorder = Color(0xFFE2E8F0); // Slate 200
  static const Color lightBorderFocus = Color(0xFFCBD5E1); // Slate 300
  static const Color lightTextPrimary = Color(0xFF0F172A); // Slate 900
  static const Color lightTextSecondary = Color(0xFF475569); // Slate 600
  static const Color lightTextMuted = Color(0xFF94A3B8); // Slate 400

  // Dark Mode Palette
  static const Color darkBg = Color(0xFF0F172A); // Slate 900
  static const Color darkSurface = Color(0xFF1E293B); // Slate 800
  static const Color darkSurfaceAlt = Color(0xFF334155); // Slate 700
  static const Color darkBorder = Color(0xFF334155); // Slate 700
  static const Color darkBorderFocus = Color(0xFF475569); // Slate 600
  static const Color darkTextPrimary = Color(0xFFF8FAFC); // Slate 50
  static const Color darkTextSecondary = Color(0xFF94A3B8); // Slate 400
  static const Color darkTextMuted = Color(0xFF64748B); // Slate 500

  // Project Tag Swatches
  static const List<Color> projectColors = [
    Color(0xFF4F46E5), // Indigo
    Color(0xFF0EA5E9), // Sky
    Color(0xFF10B981), // Emerald
    Color(0xFFF59E0B), // Amber
    Color(0xFFEC4899), // Pink
    Color(0xFF8B5CF6), // Purple
    Color(0xFF06B6D4), // Cyan
    Color(0xFFF97316), // Orange
  ];
}
