// Génère l'icône de l'app (assets/icon/) et le graphique de présentation
// Play Store (screenshots/feature_graphic.png en français, puis un par
// langue de l'app dans screenshots/<langue>/), dessinés directement avec
// Flutter (CustomPaint) et rendus en PNG via le harnais de test — même
// technique que tool/screenshots/generate_screenshots.dart, faute d'outil
// de génération d'image dédié dans cet environnement.
//
// Motif : le check_circle utilisé partout dans l'app comme icône d'étape
// par défaut (kDefaultStepIcon), pour que l'icône de l'app fasse écho au
// vocabulaire visuel de l'app elle-même plutôt que d'être un logo générique.
//
// Lancer avec : flutter test tool/icon/generate_icon.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:routine_app/l10n/app_localizations.dart';
import 'package:routine_app/l10n/languages.dart';
import 'package:routine_app/theme/app_theme.dart';

const _iconDir = 'assets/icon';
const _screenshotsDir = 'screenshots';

Future<void> _loadMaterialIconsFont() async {
  const iconsPath =
      '/home/adampinaud/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf';
  final iconBytes = File(iconsPath).readAsBytesSync();
  final iconLoader = FontLoader('MaterialIcons')
    ..addFont(Future.value(ByteData.view(iconBytes.buffer)));
  await iconLoader.load();

  const robotoDir = '/mnt/chromeos/fonts/roboto';
  final robotoLoader = FontLoader('Roboto');
  for (final weight in ['Regular', 'Bold']) {
    final bytes = File('$robotoDir/Roboto-$weight.ttf').readAsBytesSync();
    robotoLoader.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await robotoLoader.load();
}

Future<void> _renderToFile(
  WidgetTester tester, {
  required Widget child,
  required Size size,
  required String path,
}) async {
  final key = GlobalKey();
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  await tester.pumpWidget(RepaintBoundary(
    key: key,
    child: MediaQuery(
      data: MediaQueryData(size: size),
      child: Directionality(textDirection: TextDirection.ltr, child: child),
    ),
  ));
  await tester.pump();

  final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 1.0);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    await File(path).writeAsBytes(byteData!.buffer.asUint8List());
  });
  // ignore: avoid_print
  print('Écrit $path');
}

/// Le motif central : un cercle plein légèrement plus clair que le fond,
/// avec le glyphe check_circle en blanc par-dessus — donne un peu de
/// profondeur sans sortir de la palette douce de l'app.
Widget _checkMotif({required double size, required Color background}) {
  return Container(
    width: size,
    height: size,
    color: background,
    alignment: Alignment.center,
    child: Icon(
      Icons.check_circle,
      size: size * 0.62,
      color: Colors.white,
    ),
  );
}

/// Mockup stylisé de l'écran de lecture d'une routine, pour donner au
/// graphique de présentation un peu de contenu concret au-delà du logo.
Widget _phoneMockup() {
  return Container(
    width: 560,
    height: 820,
    padding: const EdgeInsets.all(48),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(56),
      border: Border.all(color: Colors.white.withValues(alpha: 0.4), width: 5),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _routineRow(checked: true, active: false),
        const SizedBox(height: 40),
        _routineRow(checked: false, active: true),
        const SizedBox(height: 40),
        _routineRow(checked: false, active: false),
      ],
    ),
  );
}

Widget _routineRow({required bool checked, required bool active}) {
  return Row(
    children: [
      Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: checked ? Colors.white : Colors.white.withValues(alpha: 0.18),
          border: Border.all(color: Colors.white.withValues(alpha: 0.6), width: 3),
        ),
        alignment: Alignment.center,
        child: checked
            ? const Icon(Icons.check, color: AppColors.sageDark, size: 48)
            : null,
      ),
      const SizedBox(width: 32),
      Expanded(
        child: Container(
          height: 40,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: active ? 0.95 : 0.35),
            borderRadius: BorderRadius.circular(20),
          ),
        ),
      ),
    ],
  );
}

/// Graphique de présentation : dégradé, nom de l'app et mockup.
Widget _featureGraphic(String title) {
  return Container(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppColors.sageDark, AppColors.sage],
      ),
    ),
    child: Row(
      children: [
        const SizedBox(width: 100),
        const Icon(Icons.check_circle, size: 260, color: Colors.white),
        const SizedBox(width: 36),
        Text(
          title,
          style: const TextStyle(
            fontFamily: 'Roboto',
            fontSize: 104,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        const Spacer(),
        _phoneMockup(),
        const SizedBox(width: 100),
      ],
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('génère l\'icône et le graphique de présentation', (tester) async {
    await _loadMaterialIconsFont();
    Directory(_iconDir).createSync(recursive: true);
    Directory(_screenshotsDir).createSync(recursive: true);

    // 1. Icône adaptative — calque de premier plan (transparent, motif
    // centré dans la zone de sécurité ~66% pour survivre au masquage
    // cercle/squircle/etc. appliqué par le launcher).
    await _renderToFile(
      tester,
      size: const Size(1024, 1024),
      path: '$_iconDir/icon_foreground.png',
      child: const Center(
        child: SizedBox(
          width: 1024 * 0.66,
          height: 1024 * 0.66,
          child: Icon(Icons.check_circle, size: 1024 * 0.66, color: Colors.white),
        ),
      ),
    );

    // 2. Icône adaptative — calque de fond (couleur pleine, pas de motif :
    // flutter_launcher_icons accepte aussi une simple couleur hex pour ça,
    // mais on rend un PNG plein pour rester cohérent avec le reste du flux).
    await _renderToFile(
      tester,
      size: const Size(1024, 1024),
      path: '$_iconDir/icon_background.png',
      child: Container(color: AppColors.sageDark),
    );

    // 3. Icône "legacy" (pré-Android 8, fallback) : fond + motif combinés,
    // motif plus grand puisque non soumis au masquage adaptatif.
    await _renderToFile(
      tester,
      size: const Size(1024, 1024),
      path: '$_iconDir/icon.png',
      child: _checkMotif(size: 1024, background: AppColors.sageDark),
    );

    // 4. Graphique de présentation Play Store, rendu à 2048x1000 (2x le
    // minimum 1024x500, même ratio 2.048:1 — Play Console refuse un import
    // pile au minimum). Design plus riche qu'un simple aplat + texte
    // (dégradé + mockup stylisé d'une routine) : une première version en
    // fond uni + icône + texte se voyait systématiquement refusée par le
    // sélecteur d'éléments de la fiche ("recadrez-la"/"trop petite") quelle
    // que soit la taille ou le ratio essayés — probablement un filtre de
    // qualité visuelle plutôt qu'une contrainte de dimensions.
    // Une bannière par langue de l'app : seul le nom de l'app change.
    for (final locale in kSupportedLocales) {
      final code = locale.languageCode;
      final dir = code == 'fr' ? _screenshotsDir : '$_screenshotsDir/$code';
      Directory(dir).createSync(recursive: true);
      await _renderToFile(
        tester,
        size: const Size(2048, 1000),
        path: '$dir/feature_graphic.png',
        child: _featureGraphic(lookupAppLocalizations(locale).appTitle),
      );
      // Un titre trop long déborderait de la rangée, sans arrêter le rendu.
      expect(tester.takeException(), isNull, reason: code);
    }
  });
}
