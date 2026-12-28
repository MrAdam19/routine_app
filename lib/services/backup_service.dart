import 'dart:typed_data';

import '../data/backup.dart';
import '../models/routine.dart';
import 'app_services.dart';

/// Assemble une sauvegarde à partir de l'app, et la remet en place.
class BackupService {
  const BackupService(this._services);

  final AppServices _services;

  /// Contenu du fichier de sauvegarde. Peut lever [BackupFormatException]
  /// si l'ensemble dépasse la taille raisonnable.
  Future<Uint8List> create() async {
    final repository = _services.repository;
    final photos = <String, Uint8List>{};
    for (final name in await repository.getUsedPhotoNames()) {
      final bytes = await _services.photos.read(name);
      if (bytes != null) photos[name] = bytes;
    }
    return encodeBackup(
      BackupData(
        createdAt: _services.clock(),
        routines: await repository.getAllRoutines(),
        runs: await repository.getHistory(limit: null),
        badges: await repository.getUnlockedBadges(),
        photos: photos,
      ),
    );
  }

  /// "mes-routines-2026-12-27.zip"
  String get fileName {
    final now = _services.clock();
    String two(int n) => n.toString().padLeft(2, '0');
    return 'mes-routines-${now.year}-${two(now.month)}-${two(now.day)}.zip';
  }

  /// Remplace le contenu de l'app par [data], déjà vérifié par
  /// [decodeBackup]. En cas d'échec, l'app garde ce qu'elle avait.
  Future<void> restore(BackupData data) async {
    // Les photos d'abord, sous des noms neufs : aucune photo actuelle n'est
    // écrasée, donc si la suite échoue il ne reste que des fichiers en trop,
    // effacés au prochain démarrage.
    final stamp = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
    final newNames = <String, String>{};
    var index = 0;
    for (final entry in data.photos.entries) {
      final extension = entry.key.split('.').last;
      final name = 'photo_${stamp}_r${index++}.$extension';
      await _services.photos.write(name, entry.value);
      newNames[entry.key] = name;
    }

    await _services.repository.replaceAll(
      routines: [
        for (final routine in data.routines) _withNewPhotos(routine, newNames),
      ],
      runs: data.runs,
      badges: data.badges,
    );

    // La routine en pause n'existe plus sous le même identifiant.
    await _services.activeRunStore.clear();
    await _services.timerAlert.cancel();
  }

  Routine _withNewPhotos(Routine routine, Map<String, String> newNames) {
    return routine.copyWith(
      steps: [
        for (final step in routine.steps)
          step.photoName == null
              ? step
              : step.copyWith(
                  photoName: newNames[step.photoName],
                  clearPhoto: !newNames.containsKey(step.photoName),
                ),
      ],
    );
  }
}
