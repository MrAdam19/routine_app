import 'package:flutter/foundation.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// Empêche l'écran de s'éteindre pendant qu'une routine est en cours — une
/// étape "se brosser les dents, 2 min" ne doit pas finir sur un écran noir.
abstract class ScreenAwake {
  Future<void> setEnabled(bool enabled);
}

class WakelockScreenAwake implements ScreenAwake {
  const WakelockScreenAwake();

  @override
  Future<void> setEnabled(bool enabled) async {
    try {
      await WakelockPlus.toggle(enable: enabled);
    } catch (error) {
      // Un confort, jamais une condition : si la plateforme refuse, la
      // routine continue simplement avec la mise en veille habituelle.
      debugPrint('Écran allumé indisponible : $error');
    }
  }
}

/// Ne fait rien, mais retient le dernier état demandé — pour les tests.
class FakeScreenAwake implements ScreenAwake {
  bool enabled = false;

  @override
  Future<void> setEnabled(bool enabled) async {
    this.enabled = enabled;
  }
}
