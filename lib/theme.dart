import 'package:flutter/material.dart';

/// Festive "cool" palette ported from the original web app.
class AppColors {
  static const bg = Color(0xFFF6F7FF);
  static const card = Color(0xFFFFFFFF);
  static const text = Color(0xFF0B1324);
  static const muted = Color(0xFF637087);
  static const primary = Color(0xFF7C3AED); // purple
  static const secondary = Color(0xFF06B6D4); // cyan
  static const accent = Color(0xFF60A5FA); // blue
  static const success = Color(0xFF10B981); // green
  static const warning = Color(0xFFF59E0B); // amber
  static const danger = Color(0xFFEF4444); // red

  static const chipBg = Color(0xFFFFFFFF);
  static const chipBorder = Color(0xFFDCE4FF);
  static const chipFg = Color(0xFF22304D);
  static const chipSelBg = Color(0xFFEEF2FF);
  static const chipSelBorder = Color(0xFF7C3AED);
  static const chipSelFg = Color(0xFF4C1D95);

  static const pillBg = Color(0xFFEEF2FF);
  static const pillFg = Color(0xFF3730A3);
  static const pillBorder = Color(0xFFE0E7FF);

  static const fieldBorder = Color(0xFFDCE4FF);
  static const footerBg = Color(0xFF0B1324);
  static const footerFg = Color(0xFFC7D2FE);
}

class AppTheme {
  static ThemeData light() {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        surface: AppColors.card,
      ),
      scaffoldBackgroundColor: AppColors.bg,
      fontFamily: 'Roboto',
    );
    return base.copyWith(
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.fieldBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.fieldBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.accent, width: 2),
        ),
      ),
    );
  }
}

/// Rounded gradient "pill" chip used throughout the app.
class Pill extends StatelessWidget {
  final String text;
  const Pill(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.pillBg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.pillBorder),
      ),
      child: Text(
        text,
        style: const TextStyle(
            fontSize: 12,
            color: AppColors.pillFg,
            fontWeight: FontWeight.w600),
      ),
    );
  }
}

BoxShadow get softShadow => BoxShadow(
      color: const Color(0xFF141828).withOpacity(0.12),
      blurRadius: 30,
      offset: const Offset(0, 12),
    );
