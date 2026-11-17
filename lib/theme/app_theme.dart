import 'package:flutter/material.dart';

/// Palette volontairement restreinte et douce : pas de rouge (associé à
/// l'échec/l'alerte), pas de contrastes criards. Ces constantes sont la
/// marque (thème clair) ; les écrans passent par `Theme.of(context)` et
/// [AppPalette] pour rester lisibles en thème sombre.
class AppColors {
  AppColors._();

  static const sage = Color(0xFF6B9080);
  static const sageDark = Color(0xFF3F6552);
  static const sageLight = Color(0xFF9CC5B1);
  static const sand = Color(0xFFF6F3EC);
  static const ink = Color(0xFF33403A);

  /// Utilisée pour "complétée" ET "interrompue" dans l'historique : le
  /// statut se lit dans le texte, jamais dans une couleur qui jugerait.
  static const neutralStatus = Color(0xFF6C7772);

  static const progressTrack = Color(0xFFE3E0D6);

  /// Ambre doux à la place du rouge pour les messages de validation.
  static const softAmber = Color(0xFF8A6A1F);
}

/// Les quelques couleurs de l'app qui n'ont pas d'équivalent direct dans
/// `ColorScheme`, déclinées par thème.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.neutralStatus,
    required this.track,
    required this.iconTileBackground,
    required this.iconTileForeground,
  });

  /// Texte secondaire neutre (statuts de l'historique, badges à venir…).
  final Color neutralStatus;

  /// Fond des anneaux et barres de progression.
  final Color track;

  /// Pastille ronde derrière une icône de routine, d'étape ou de badge.
  final Color iconTileBackground;
  final Color iconTileForeground;

  static const light = AppPalette(
    neutralStatus: AppColors.neutralStatus,
    track: AppColors.progressTrack,
    iconTileBackground: Color(0xFFE2ECE6),
    iconTileForeground: AppColors.sageDark,
  );

  static const dark = AppPalette(
    neutralStatus: Color(0xFFA3AEA9),
    track: Color(0xFF2F3A35),
    iconTileBackground: Color(0xFF29362F),
    iconTileForeground: AppColors.sageLight,
  );

  static AppPalette of(BuildContext context) =>
      Theme.of(context).extension<AppPalette>() ?? light;

  @override
  AppPalette copyWith({
    Color? neutralStatus,
    Color? track,
    Color? iconTileBackground,
    Color? iconTileForeground,
  }) {
    return AppPalette(
      neutralStatus: neutralStatus ?? this.neutralStatus,
      track: track ?? this.track,
      iconTileBackground: iconTileBackground ?? this.iconTileBackground,
      iconTileForeground: iconTileForeground ?? this.iconTileForeground,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      neutralStatus: Color.lerp(neutralStatus, other.neutralStatus, t)!,
      track: Color.lerp(track, other.track, t)!,
      iconTileBackground:
          Color.lerp(iconTileBackground, other.iconTileBackground, t)!,
      iconTileForeground:
          Color.lerp(iconTileForeground, other.iconTileForeground, t)!,
    );
  }
}

class AppTheme {
  AppTheme._();

  /// Thème clair (celui de la marque). Conservé sous ce nom pour les outils
  /// qui rendent des écrans hors de l'app.
  static ThemeData get theme => light;

  static final ThemeData light = _build(Brightness.light);
  static final ThemeData dark = _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isLight = brightness == Brightness.light;

    final background = isLight ? AppColors.sand : const Color(0xFF161C19);
    final card = isLight ? Colors.white : const Color(0xFF212A26);
    final onSurface = isLight ? AppColors.ink : const Color(0xFFE3E9E5);
    final primary = isLight ? AppColors.sageDark : AppColors.sageLight;
    final onPrimary = isLight ? Colors.white : const Color(0xFF10261C);
    final palette = isLight ? AppPalette.light : AppPalette.dark;

    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.sage,
      brightness: brightness,
    ).copyWith(
      primary: primary,
      onPrimary: onPrimary,
      surface: background,
      onSurface: onSurface,
      onSurfaceVariant: palette.neutralStatus,
      surfaceContainerLowest: card,
      surfaceContainerLow: card,
      surfaceContainer: card,
      surfaceContainerHigh: isLight ? Colors.white : const Color(0xFF29332E),
      surfaceContainerHighest:
          isLight ? const Color(0xFFECE8DE) : const Color(0xFF323D37),
      outlineVariant: palette.track,
      // Ambre doux plutôt que rouge : même une erreur de saisie ne doit pas
      // ressembler à une alerte.
      error: isLight ? AppColors.softAmber : const Color(0xFFDDBB6E),
      onError: isLight ? Colors.white : const Color(0xFF2B2105),
    );

    // Construit d'abord un thème de base pour récupérer sa typographie
    // complète (dont la famille de police de la plateforme) : les styles de
    // bouton ci-dessous en dérivent par `copyWith`, au lieu de créer des
    // `TextStyle` sans `fontFamily` qui ne l'hériteraient pas.
    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
    );
    final textTheme = base.textTheme
        .apply(bodyColor: onSurface, displayColor: onSurface)
        .copyWith(
          headlineMedium: base.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: onSurface,
          ),
          headlineSmall: base.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: onSurface,
          ),
          titleMedium: base.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: onSurface,
          ),
          bodyLarge: base.textTheme.bodyLarge?.copyWith(
            fontSize: 18,
            color: onSurface,
          ),
        );
    final buttonLabel = textTheme.labelLarge?.copyWith(
      fontSize: 18,
      fontWeight: FontWeight.w600,
    );
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    );

    return base.copyWith(
      scaffoldBackgroundColor: background,
      textTheme: textTheme,
      extensions: [palette],
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: onPrimary,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 32),
          minimumSize: const Size(64, 60),
          shape: buttonShape,
          textStyle: buttonLabel,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: onPrimary,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
          shape: buttonShape,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primary,
          side: BorderSide(color: palette.track, width: 1.5),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
          shape: buttonShape,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primary,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primary,
        foregroundColor: onPrimary,
        elevation: 2,
        highlightElevation: 2,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: primary,
        linearTrackColor: palette.track,
        circularTrackColor: palette.track,
      ),
      dividerTheme: DividerThemeData(color: palette.track, space: 1),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: card,
        surfaceTintColor: Colors.transparent,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: card,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: card,
        surfaceTintColor: Colors.transparent,
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: card,
        side: BorderSide(color: palette.track),
      ),
    );
  }
}
