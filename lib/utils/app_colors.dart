import 'package:flutter/material.dart';

/// A utility class to hold common colors used throughout the application.
class AppColors {
  static const Color primaryOrange = Color(
    0xFFF97316,
  ); // Tailwind orange-500/600
  static const Color darkGray = Color(
    0xFF4A5568,
  ); // Tailwind gray-700/800 (text/bars)
  static const Color lightGrayBackground = Color(0xFFF3F4F6); // Background
  static const Color mediumGray = Color(0xFF6B7280); // Text gray (gray-500)
  static const Color borderGray = Color(0xFFD1D5DB); // Border (gray-300)
  static const Color greenSuccess = Color(
    0xFF22C55E,
  ); // Green for success/increase
  static const Color redDanger = Color(0xFFEF4444); // Red for Basic plan/alerts
  static const Color amberWarning = Color(0xFFF59E0B); // Amber for Premium plan
  static const Color bluePrimary = Color(
    0xFF3B82F6,
  ); // Blue for Enterprise plan
  static const Color customGray200 = Color(
    0xFFE5E7EB,
  ); // Gray-200 for icon backgrounds

  // ✅ Add these two:
  static const Color yellowWarning = Color(
    0xFFFFC107,
  ); // Yellow for warnings (Material amber)
  static const Color blueInfo = Color(
    0xFF2196F3,
  ); // Blue for informational statuses
}
