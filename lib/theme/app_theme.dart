import 'package:flutter/material.dart';

/// Palette volontairement restreinte et douce : pas de rouge (associé à
/// l'échec/l'alerte), pas de contrastes criards. Un seul thème — les
/// "thèmes visuels multiples" sont explicitement reportés à la v2.
class AppColors {
  AppColors._();

  static const sage = Color(0xFF6B9080);
  static const sageDark = Color(0xFF3F6552);
  static const sand = Color(0xFFF6F3EC);
  static const ink = Color(0xFF33403A);

  /// Utilisée pour "complétée" ET "interrompue" dans l'historique : le
  /// statut se lit dans le texte, jamais dans une couleur qui jugerait.
  static const neutralStatus = Color(0xFF7A8580);

  static const progressTrack = Color(0xFFE3E0D6);
}

class AppTheme {
  AppTheme._();

  static ThemeData get theme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.sage,
      brightness: Brightness.light,
    ).copyWith(
      primary: AppColors.sageDark,
      surface: AppColors.sand,
      error: const Color(0xFFB08A3E), // ambre doux plutôt que rouge
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.sand,
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          fontWeight: FontWeight.w600,
          color: AppColors.ink,
        ),
        bodyLarge: TextStyle(color: AppColors.ink, fontSize: 18),
        bodyMedium: TextStyle(color: AppColors.ink),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.sand,
        foregroundColor: AppColors.ink,
        elevation: 0,
        centerTitle: true,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.sageDark,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 32),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.sageDark,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.sageDark,
        linearTrackColor: AppColors.progressTrack,
      ),
      dividerTheme: const DividerThemeData(color: AppColors.progressTrack),
    );
  }
}
