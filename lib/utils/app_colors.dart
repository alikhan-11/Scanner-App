import 'package:flutter/material.dart';

class AppColors {
  // Deep Night Backgrounds matching the reference UI
  static const Color darkBackground = Color(0xFF070913); // Deep midnight navy/black
  static const Color darkSurface = Color(0xFF0F1424);
  static const Color darkSurfaceVariant = Color(0xFF161B30);
  static const Color darkCard = Color(0xFF13182C);
  static const Color darkBorder = Color(0xFF222B48);
  static const Color darkBorderLight = Color(0xFF2D3860);

  // Text Colors
  static const Color darkTextPrimary = Color(0xFFFFFFFF);
  static const Color darkTextSecondary = Color(0xFFA0AEC0);
  static const Color darkTextMuted = Color(0xFF64748B);

  // Light Card & Document Sheet Colors
  static const Color lightBackground = Color(0xFFF8FAFC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFF1F5F9);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFE2E8F0);
  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF334155);
  static const Color lightTextMuted = Color(0xFF64748B);

  // Brand Accents
  static const Color primary = Color(0xFF635BFF); // Electric Indigo/Purple
  static const Color primaryLight = Color(0xFF827BFF);
  static const Color primaryDark = Color(0xFF4B42E8);

  static const Color secondary = Color(0xFF38BDF8); // Cyan/Electric Blue
  static const Color secondaryLight = Color(0xFF7DD3FC);
  static const Color secondaryDark = Color(0xFF0284C7);

  static const Color accent = Color(0xFF8B5CF6); // Purple
  static const Color success = Color(0xFF10B981); // Emerald Green
  static const Color warning = Color(0xFFF59E0B); // Amber / Gold
  static const Color error = Color(0xFFEF4444); // Red
  static const Color orange = Color(0xFFF97316); // Orange

  // Category Colors
  static const Color ocrBlue = Color(0xFF38BDF8);
  static const Color summarizeGreen = Color(0xFF10B981);
  static const Color translatePurple = Color(0xFF8B5CF6);
  static const Color rewriteOrange = Color(0xFFF97316);
  static const Color pdfRed = Color(0xFFEF4444);
  static const Color askCyan = Color(0xFF06B6D4);

  // Gradients matching UI
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF6D5FFD), Color(0xFF3B82F6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient userBubbleGradient = LinearGradient(
    colors: [Color(0xFF5C4CE5), Color(0xFF7C6EF6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient aiTextGradient = LinearGradient(
    colors: [Color(0xFF8B5CF6), Color(0xFF38BDF8)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient darkCardGradient = LinearGradient(
    colors: [Color(0xFF151B33), Color(0xFF0D1224)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient scanFrameGradient = LinearGradient(
    colors: [Color(0xFF38BDF8), Color(0xFF818CF8)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient amberGradient = LinearGradient(
    colors: [Color(0xFFF59E0B), Color(0xFFD97706)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
