import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:routine_app/data/database_helper.dart';
import 'package:routine_app/data/routine_repository.dart';

/// À appeler une fois par fichier de test (dans `setUpAll`) : bascule
/// sqflite sur son implémentation FFI en mémoire, seule à fonctionner sous
/// `flutter test` sans émulateur.
void initSqfliteFfi() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;
}

/// Un dépôt adossé à une base ":memory:" fraîche et isolée. Ne jamais
/// utiliser `DatabaseHelper.instance` (le singleton de prod) dans les
/// tests : il partagerait un état entre eux.
RoutineRepository newTestRepository() =>
    RoutineRepository(helper: DatabaseHelper.forTesting());

/// À appeler dans `setUp` avant tout écran qui touche `ActiveRunStore`
/// (via `shared_preferences`) : sans ça, le plugin réel n'a pas
/// d'implémentation sous `flutter test`.
void resetMockSharedPreferences([Map<String, Object> values = const {}]) {
  SharedPreferences.setMockInitialValues(values);
}

/// Emballe un écran dans un `MaterialApp` minimal (thème, Navigator,
/// Directionality) — condition nécessaire pour que `Scaffold`,
/// `showDialog`, `showModalBottomSheet`, etc. fonctionnent en test.
Widget wrapForTest(Widget child) => MaterialApp(home: child);

/// À appeler après toute action qui déclenche une requête `sqflite`
/// (chargement initial, sauvegarde, suppression, historique…) : attend
/// qu'elle se termine réellement, puis rejoue une frame.
///
/// Deux pièges se cumulent ici, chacun suffisant à bloquer un test :
/// - `sqflite_common_ffi` exécute ses requêtes sur un isolate
///   d'arrière-plan ; l'horloge synthétique de `tester.pump(duration)`
///   n'avance jamais le temps réel, donc les messages inter-isolate
///   n'arrivent jamais tant qu'on reste dans cette horloge simulée — d'où
///   `tester.runAsync`, qui laisse s'exécuter du vrai code asynchrone.
/// - tant que cette requête est en vol, les écrans affichent un
///   `CircularProgressIndicator` indéterminé, dont l'animation tourne en
///   boucle par conception : `tester.pumpAndSettle()` ne s'en remet
///   jamais et échoue par timeout. Ne jamais appeler `pumpAndSettle()`
///   avant d'être passé par ici.
Future<void> settleAfterDb(WidgetTester tester) async {
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 400)));
  await tester.pump();
  // Laisse une éventuelle animation de route/dialogue en cours (finie) se
  // terminer avant de rendre la main — sans risque de boucle infinie,
  // contrairement à `pumpAndSettle`.
  await tester.pump(const Duration(milliseconds: 300));
}

/// Exécute un appel direct au dépôt/aux préférences depuis le *corps* d'un
/// test (préparation de données, avant `pumpWidget`) : nécessaire pour la
/// même raison que [settleAfterDb] — un `await` "nu" dans un `testWidgets`
/// ne laisse jamais l'isolate d'arrière-plan de `sqflite_common_ffi`
/// répondre, faute de passer par `tester.runAsync`.
Future<T> real<T>(WidgetTester tester, Future<T> Function() action) async {
  final result = await tester.runAsync(action);
  return result as T;
}
