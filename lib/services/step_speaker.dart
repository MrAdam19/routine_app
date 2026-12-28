import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Lit à voix haute le nom de l'étape affichée, avec la voix de synthèse de
/// l'appareil. Désactivé au départ (réglages).
abstract class StepSpeaker {
  /// Existe-t-il une voix **hors ligne** pour cette langue ?
  Future<bool> isAvailable(String languageCode);

  Future<void> speak(String text, String languageCode);

  Future<void> stop();
}

/// Région dans laquelle les textes de l'app sont écrits, quand elle change
/// nettement la prononciation : le portugais de l'app est celui du Brésil.
const Map<String, String> _textRegions = {'pt': 'br'};

/// Choisit, parmi les voix déclarées par Android, une voix de la bonne
/// langue qui fonctionne sans réseau — jamais une voix "réseau", qui
/// enverrait le nom des étapes à un serveur. `null` s'il n'y en a pas.
///
/// À langue égale, préfère la région de l'appareil ([countryCode]), pour
/// qu'un téléphone québécois ne se mette pas à parler avec une voix de
/// France quand il en a une d'ici ; à défaut, la région des textes de l'app.
@visibleForTesting
Map<String, String>? pickOfflineVoice(
  Iterable<Map<String, String>> voices, {
  required String languageCode,
  String? countryCode,
}) {
  final textLocale = '$languageCode-${_textRegions[languageCode]}';
  Map<String, String>? best;
  Map<String, String>? sameTextRegion;
  for (final voice in voices) {
    final locale = (voice['locale'] ?? '').replaceAll('_', '-').toLowerCase();
    if (locale.split('-').first != languageCode) continue;
    // Seule une voix explicitement hors ligne est acceptée.
    if (voice['network_required'] != '0') continue;
    if ((voice['features'] ?? '').contains('notInstalled')) continue;
    final sameCountry = countryCode != null &&
        locale == '$languageCode-${countryCode.toLowerCase()}';
    if (sameCountry) return voice;
    if (locale == textLocale) sameTextRegion ??= voice;
    best ??= voice;
  }
  return sameTextRegion ?? best;
}

class DeviceStepSpeaker implements StepSpeaker {
  FlutterTts? _tts;

  /// Langue pour laquelle une voix est déjà réglée sur le moteur.
  String? _readyLanguage;

  @override
  Future<bool> isAvailable(String languageCode) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return false;
    try {
      return await _prepare(languageCode);
    } catch (error) {
      debugPrint('Voix indisponible : $error');
      return false;
    }
  }

  Future<bool> _prepare(String languageCode) async {
    if (_readyLanguage == languageCode) return true;
    final tts = _tts ??= FlutterTts();
    final raw = await tts.getVoices;
    if (raw is! List) return false;
    final voice = pickOfflineVoice(
      [
        for (final entry in raw)
          if (entry is Map)
            {for (final e in entry.entries) '${e.key}': '${e.value}'},
      ],
      languageCode: languageCode,
      countryCode: PlatformDispatcher.instance.locale.countryCode,
    );
    if (voice == null) return false;
    await tts.setVoice({
      'name': voice['name'] ?? '',
      'locale': voice['locale'] ?? '',
    });
    _readyLanguage = languageCode;
    return true;
  }

  @override
  Future<void> speak(String text, String languageCode) async {
    if (!await isAvailable(languageCode)) return;
    try {
      // Interrompt l'étape précédente si elle n'avait pas fini d'être lue.
      await _tts?.stop();
      await _tts?.speak(text);
    } catch (error) {
      debugPrint('Lecture impossible : $error');
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _tts?.stop();
    } catch (error) {
      debugPrint('Arrêt de la voix impossible : $error');
    }
  }
}

/// Retient ce qui aurait été lu — pour les tests et les captures d'écran.
class FakeStepSpeaker implements StepSpeaker {
  FakeStepSpeaker({this.available = true});

  bool available;
  int stopCount = 0;
  final List<String> spoken = [];

  @override
  Future<bool> isAvailable(String languageCode) async => available;

  @override
  Future<void> speak(String text, String languageCode) async =>
      spoken.add('$languageCode:$text');

  @override
  Future<void> stop() async => stopCount++;
}
