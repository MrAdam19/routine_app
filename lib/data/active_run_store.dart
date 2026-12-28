import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// L'état d'une routine mise en pause : de quoi reprendre "exactement où on
/// s'est arrêté", même si l'app a été fermée entre-temps.
///
/// Une seule routine peut être en pause à la fois — c'est suffisant pour
/// l'usage visé (on ne jongle pas entre plusieurs routines en parallèle).
class ActiveRunState {
  final int routineId;
  final String routineName;
  final int stepIndex;
  final int? remainingSeconds;
  final DateTime startedAt;

  /// Temps déjà passé dans la routine avant cette pause (pauses exclues).
  final int elapsedSeconds;

  /// Routine lancée en version courte : [stepIndex] compte alors dans les
  /// seules étapes essentielles.
  final bool shortVersion;

  /// Heure de fin du minuteur quand une alerte a été programmée pour lui :
  /// le temps continue alors de s'écouler même si Android ferme l'app.
  /// `null` = le minuteur est figé à [remainingSeconds].
  final DateTime? timerEndsAt;

  const ActiveRunState({
    required this.routineId,
    required this.routineName,
    required this.stepIndex,
    this.remainingSeconds,
    required this.startedAt,
    this.elapsedSeconds = 0,
    this.shortVersion = false,
    this.timerEndsAt,
  });

  Map<String, Object?> toJson() => {
        'routineId': routineId,
        'routineName': routineName,
        'stepIndex': stepIndex,
        'remainingSeconds': remainingSeconds,
        'startedAt': startedAt.toIso8601String(),
        'elapsedSeconds': elapsedSeconds,
        'shortVersion': shortVersion,
        'timerEndsAt': timerEndsAt?.toIso8601String(),
      };

  factory ActiveRunState.fromJson(Map<String, Object?> json) => ActiveRunState(
        routineId: json['routineId'] as int,
        routineName: json['routineName'] as String,
        stepIndex: json['stepIndex'] as int,
        remainingSeconds: json['remainingSeconds'] as int?,
        startedAt: DateTime.parse(json['startedAt'] as String),
        // Absent des états enregistrés par les versions <= 0.1.1.
        elapsedSeconds: json['elapsedSeconds'] as int? ?? 0,
        // Absents des états enregistrés par les versions <= 0.2.1.
        shortVersion: json['shortVersion'] as bool? ?? false,
        timerEndsAt: json['timerEndsAt'] == null
            ? null
            : DateTime.parse(json['timerEndsAt'] as String),
      );
}

class ActiveRunStore {
  static const _key = 'active_run_state';

  Future<void> save(ActiveRunState state) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(state.toJson()));
  }

  /// Renvoie `null` s'il n'y a rien en pause — ou si l'état enregistré est
  /// illisible (auquel cas il est effacé : mieux vaut perdre une pause que
  /// bloquer l'accueil sur une erreur de lecture à chaque lancement).
  Future<ActiveRunState?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return null;
    try {
      return ActiveRunState.fromJson(jsonDecode(raw) as Map<String, Object?>);
    } catch (_) {
      await prefs.remove(_key);
      return null;
    }
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
