import 'package:flutter/foundation.dart';

/// Textes de la notification de fin de minuteur, déjà traduits.
@immutable
class TimerAlertTexts {
  const TimerAlertTexts({
    required this.title,
    required this.body,
    required this.channelName,
    required this.channelDescription,
  });

  final String title;
  final String body;
  final String channelName;
  final String channelDescription;
}

/// Prévient qu'un minuteur est terminé quand l'app n'est pas à l'écran
/// (téléphone en poche, écran éteint). Programmée au moment où l'app quitte
/// l'écran, retirée dès qu'elle y revient : à l'écran, c'est l'anneau et le
/// carillon habituels qui font ce travail.
///
/// Entièrement optionnelle : sans l'autorisation, l'app fonctionne
/// exactement comme avant.
abstract class TimerAlert {
  /// Notifications ET alarmes précises autorisées. Une alarme imprécise ne
  /// servirait à rien ici : Android peut la retarder de plusieurs minutes,
  /// plus longtemps que bien des minuteurs.
  Future<bool> isAllowed();

  /// Demande ce qui manque. Android ouvre pour les alarmes une page de ses
  /// propres réglages. Renvoie `true` si tout est autorisé à la fin.
  Future<bool> requestPermission();

  /// Programme l'alerte. Renvoie `false` (sans lever d'erreur) quand elle
  /// n'a pas pu l'être.
  Future<bool> schedule({
    required DateTime at,
    required int routineId,
    required TimerAlertTexts texts,
    required bool sound,
    required bool vibrate,
  });

  /// Retire l'alerte, qu'elle soit encore programmée ou déjà affichée.
  Future<void> cancel();
}

/// Alerte inerte qui retient ce qu'on lui demande — pour les tests et les
/// captures d'écran.
class FakeTimerAlert implements TimerAlert {
  FakeTimerAlert({this.allowed = true, this.grantsOnRequest = true});

  bool allowed;

  /// Ce que répond la personne quand on lui demande l'autorisation.
  bool grantsOnRequest;
  int permissionRequests = 0;
  int cancelCount = 0;

  /// L'alerte actuellement programmée ; `null` sinon.
  DateTime? scheduledAt;
  TimerAlertTexts? lastTexts;
  int? lastRoutineId;

  @override
  Future<bool> isAllowed() async => allowed;

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    if (grantsOnRequest) allowed = true;
    return allowed;
  }

  @override
  Future<bool> schedule({
    required DateTime at,
    required int routineId,
    required TimerAlertTexts texts,
    required bool sound,
    required bool vibrate,
  }) async {
    if (!allowed) return false;
    scheduledAt = at;
    lastRoutineId = routineId;
    lastTexts = texts;
    return true;
  }

  @override
  Future<void> cancel() async {
    cancelCount++;
    scheduledAt = null;
  }
}
