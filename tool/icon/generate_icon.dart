// Génère l'icône de l'app (assets/icon/) et le graphique de présentation
// Play Store (screenshots/feature_graphic.png), dessinés directement avec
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

    // 4. Graphique de présentation Play Store (1024x500) : même motif,
    // recentré, avec le nom de l'app à côté.
    await _renderToFile(
      tester,
      size: const Size(1024, 500),
      path: '$_screenshotsDir/feature_graphic.png',
      child: Container(
        color: AppColors.sageDark,
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle, size: 260, color: Colors.white),
            SizedBox(width: 32),
            Text(
              'Mes routines',
              style: TextStyle(
                fontFamily: 'Roboto',
                fontSize: 88,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  });
}
