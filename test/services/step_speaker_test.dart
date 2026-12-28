import 'package:flutter_test/flutter_test.dart';

import 'package:routine_app/services/step_speaker.dart';

Map<String, String> _voice(
  String name,
  String locale, {
  String network = '0',
  String features = '',
}) =>
    {
      'name': name,
      'locale': locale,
      'network_required': network,
      'features': features,
    };

void main() {
  test('jamais une voix qui passe par le réseau', () {
    final voices = [
      _voice('reseau', 'fr-CA', network: '1'),
      {'name': 'inconnue', 'locale': 'fr-CA'},
    ];
    expect(pickOfflineVoice(voices, languageCode: 'fr'), isNull);
    expect(
      pickOfflineVoice(
        [...voices, _voice('locale', 'fr-FR')],
        languageCode: 'fr',
        countryCode: 'CA',
      )!['name'],
      'locale',
    );
  });

  test('ni une voix pas encore téléchargée, ni une autre langue', () {
    expect(
      pickOfflineVoice(
        [
          _voice('absente', 'fr-CA', features: 'a\tnotInstalled'),
          _voice('anglaise', 'en-US'),
          _voice('frison', 'fry-NL'),
        ],
        languageCode: 'fr',
      ),
      isNull,
    );
  });

  test('préfère la région de l\'appareil', () {
    final voices = [_voice('france', 'fr-FR'), _voice('quebec', 'fr_CA')];
    expect(
      pickOfflineVoice(voices, languageCode: 'fr', countryCode: 'CA')!['name'],
      'quebec',
    );
    expect(
      pickOfflineVoice(voices, languageCode: 'fr', countryCode: 'CH')!['name'],
      'france',
    );
  });

  test('portugais : une voix du Brésil, comme les textes, sauf au Portugal',
      () {
    final voices = [_voice('portugal', 'pt-PT'), _voice('bresil', 'pt-BR')];
    String? pick(String? country) => pickOfflineVoice(
          voices,
          languageCode: 'pt',
          countryCode: country,
        )!['name'];

    expect(pick('CA'), 'bresil');
    expect(pick(null), 'bresil');
    expect(pick('PT'), 'portugal');
    expect(
      pickOfflineVoice([voices.first], languageCode: 'pt')!['name'],
      'portugal',
    );
  });
}
