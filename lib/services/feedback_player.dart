import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../data/settings_controller.dart';

/// Les signaux non visuels de l'app : un retour discret quand on avance,
/// un carillon doux quand un minuteur se termine. Aucun de ces signaux ne
/// fait jamais avancer la routine à la place de l'utilisateur.
abstract class FeedbackPlayer {
  /// L'utilisateur vient de passer à une autre étape.
  void stepChanged();

  /// Le minuteur de l'étape affichée vient d'arriver à zéro.
  void timerElapsed();

  /// La dernière étape vient d'être validée.
  void routineCompleted();

  void dispose();
}

/// Implémentation réelle : vibrations système + deux petits sons embarqués
/// (`assets/sounds/`), chacun activable séparément dans les réglages.
class DeviceFeedbackPlayer implements FeedbackPlayer {
  DeviceFeedbackPlayer(this._settings);

  final SettingsController _settings;
  AudioPlayer? _player;

  static const _timerEndSound = 'sounds/timer_end.wav';
  static const _completedSound = 'sounds/routine_done.wav';

  @override
  void stepChanged() {
    if (_settings.hapticsEnabled) HapticFeedback.lightImpact();
  }

  @override
  void timerElapsed() {
    if (_settings.hapticsEnabled) {
      // Deux impulsions espacées : assez nettes pour être senties téléphone
      // posé ou en poche, sans la brutalité d'une longue vibration d'alarme.
      HapticFeedback.heavyImpact();
      Timer(const Duration(milliseconds: 350), HapticFeedback.heavyImpact);
    }
    if (_settings.soundEnabled) unawaited(_play(_timerEndSound));
  }

  @override
  void routineCompleted() {
    if (_settings.hapticsEnabled) HapticFeedback.mediumImpact();
    if (_settings.soundEnabled) unawaited(_play(_completedSound));
  }

  Future<void> _play(String asset) async {
    try {
      final player = _player ??= await _createPlayer();
      await player.stop();
      await player.play(AssetSource(asset));
    } catch (error) {
      // Le son est un bonus : une erreur audio ne doit jamais interrompre
      // une routine en cours.
      debugPrint('Son indisponible : $error');
    }
  }

  Future<AudioPlayer> _createPlayer() async {
    final player = AudioPlayer(playerId: 'routine_feedback');
    await player.setReleaseMode(ReleaseMode.stop);
    // Volume "média" (celui que règlent les boutons de volume quand l'app
    // est au premier plan), et simple atténuation passagère d'une éventuelle
    // musique en cours au lieu de la couper.
    await player.setAudioContext(
      AudioContext(
        android: const AudioContextAndroid(
          contentType: AndroidContentType.sonification,
          usageType: AndroidUsageType.media,
          audioFocus: AndroidAudioFocus.gainTransientMayDuck,
        ),
      ),
    );
    return player;
  }

  @override
  void dispose() {
    final player = _player;
    _player = null;
    if (player != null) unawaited(player.dispose());
  }
}

/// Enregistre les signaux demandés au lieu de les jouer — pour les tests.
class FakeFeedbackPlayer implements FeedbackPlayer {
  final List<String> events = [];

  @override
  void stepChanged() => events.add('stepChanged');

  @override
  void timerElapsed() => events.add('timerElapsed');

  @override
  void routineCompleted() => events.add('routineCompleted');

  @override
  void dispose() {}
}
