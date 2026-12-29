import 'package:flutter/material.dart';

class AppColors {
  static const bg = Color(0xFF0B0B10);
  static const panel = Color(0xFF15151C);
  static const panelAlt = Color(0xFF1C1C26);
  static const border = Color(0xFF262633);
  static const accent = Color(0xFF6C4DFF);
  static const accentSoft = Color(0xFF8B73FF);
  static const accentDeep = Color(0xFF2A2347);
  static const text = Color(0xFFEDEDF5);
  static const textMuted = Color(0xFF8A8A9C);
  static const gold = Color(0xFFFFB84D);
}

class AppTheme {
  static ThemeData dark() {
    final base = ThemeData(brightness: Brightness.dark, useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.bg,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.accent,
        surface: AppColors.panel,
      ),
      textTheme: base.textTheme.apply(
        bodyColor: AppColors.text,
        displayColor: AppColors.text,
      ),
      iconTheme: const IconThemeData(color: AppColors.textMuted, size: 20),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: AppColors.panelAlt,
          borderRadius: BorderRadius.circular(6),
        ),
        textStyle: const TextStyle(color: AppColors.text, fontSize: 12),
        waitDuration: const Duration(milliseconds: 500),
      ),
    );
  }
}

/// Rounded dark card used by every main region.
class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.panel,
        borderRadius: BorderRadius.circular(14),
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}
