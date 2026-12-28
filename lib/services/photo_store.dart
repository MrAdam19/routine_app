import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// D'où vient la photo d'une étape.
enum PhotoOrigin { gallery, camera }

/// La photo n'a pas pu être obtenue (pas d'appareil photo, format non pris
/// en charge, disque plein…). Annuler n'est pas une erreur : voir
/// [PhotoStore.pick].
class PhotoUnavailableException implements Exception {
  const PhotoUnavailableException(this.reason);

  final String reason;

  @override
  String toString() => 'PhotoUnavailableException: $reason';
}

/// Très au-dessus d'une photo réduite par l'app ; au-delà, elle ne
/// tiendrait pas dans une sauvegarde.
const int kMaxPhotoBytes = 10 * 1024 * 1024;

/// Les seuls noms de photo acceptés, y compris depuis un fichier de
/// sauvegarde venu de l'extérieur : ni séparateur, ni point en trop, donc
/// aucun moyen de sortir du dossier des photos.
final RegExp _safePhotoName = RegExp(r'^[a-z0-9_]{1,64}\.(jpg|png|webp)$');

bool isSafePhotoName(String name) => _safePhotoName.hasMatch(name);

/// Extension d'après le contenu réel du fichier, pas d'après son nom ;
/// `null` si ce n'est pas une image que l'app sait afficher partout.
String? photoExtensionOf(Uint8List bytes) {
  bool startsWith(List<int> magic, [int offset = 0]) {
    if (bytes.length < offset + magic.length) return false;
    for (var i = 0; i < magic.length; i++) {
      if (bytes[offset + i] != magic[i]) return false;
    }
    return true;
  }

  if (startsWith(const [0xFF, 0xD8, 0xFF])) return 'jpg';
  if (startsWith(const [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A])) {
    return 'png';
  }
  // "RIFF" .... "WEBP"
  if (startsWith(const [0x52, 0x49, 0x46, 0x46]) &&
      startsWith(const [0x57, 0x45, 0x42, 0x50], 8)) {
    return 'webp';
  }
  return null;
}

/// Les photos d'étapes, copiées dans l'espace privé de l'app : la photo
/// d'origine peut être supprimée de la galerie sans que l'étape la perde.
/// En base, une étape ne garde que le nom du fichier.
abstract class PhotoStore {
  /// Laisse choisir ou prendre une photo, la copie dans l'app, et renvoie
  /// son nom — `null` si la personne annule. Lève
  /// [PhotoUnavailableException] si la photo ne peut pas être utilisée.
  Future<String?> pick(PhotoOrigin origin);

  /// L'image à afficher, ou `null` si [name] est nul ou si le fichier
  /// n'existe plus : l'appelant retombe alors sur l'icône de l'étape.
  ImageProvider? imageFor(String? name);

  Future<Uint8List?> read(String name);

  /// Écrit une photo sous un nom donné (restauration d'une sauvegarde).
  Future<void> write(String name, Uint8List bytes);

  /// Supprime les photos qui ne figurent pas dans [used]. À n'appeler
  /// qu'au démarrage : une photo choisie dans un éditeur encore ouvert
  /// n'est référencée nulle part tant que la routine n'est pas enregistrée.
  Future<void> deleteUnreferenced(Set<String> used);
}

class DevicePhotoStore implements PhotoStore {
  DevicePhotoStore(this._directory, {ImagePicker? picker})
      : _picker = picker ?? ImagePicker();

  /// Ouvre le dossier des photos dans l'espace privé de l'app.
  static Future<DevicePhotoStore> open() async {
    final support = await getApplicationSupportDirectory();
    return DevicePhotoStore(Directory(p.join(support.path, 'photos')));
  }

  /// Largement de quoi remplir le disque du lecteur sur tout écran, pour
  /// quelques centaines de Ko par photo.
  static const double _maxSide = 1080;
  static const int _quality = 85;

  final Directory _directory;
  final ImagePicker _picker;
  final Random _random = Random();

  @override
  Future<String?> pick(PhotoOrigin origin) async {
    try {
      final file = await _picker.pickImage(
        source: switch (origin) {
          PhotoOrigin.gallery => ImageSource.gallery,
          PhotoOrigin.camera => ImageSource.camera,
        },
        maxWidth: _maxSide,
        maxHeight: _maxSide,
        imageQuality: _quality,
        // Pas besoin du lieu ni de l'appareil : seule l'image compte.
        requestFullMetadata: false,
      );
      if (file == null) return null;

      final bytes = await file.readAsBytes();
      // La copie de travail laissée dans le cache ne sert plus.
      unawaited(File(file.path).delete().then((_) {}, onError: (_) {}));
      final extension = photoExtensionOf(bytes);
      if (extension == null) {
        throw const PhotoUnavailableException('format non pris en charge');
      }
      if (bytes.length > kMaxPhotoBytes) {
        throw const PhotoUnavailableException('photo trop lourde');
      }
      final name = _newName(extension);
      await write(name, bytes);
      return name;
    } on PhotoUnavailableException {
      rethrow;
    } catch (error) {
      throw PhotoUnavailableException('$error');
    }
  }

  /// Un nom neuf à chaque photo, jamais réutilisé : deux étapes qui portent
  /// le même nom de photo montrent donc forcément la même image, y compris
  /// après une restauration.
  String _newName(String extension) {
    final time = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
    final salt = _random.nextInt(1 << 32).toRadixString(36);
    return 'photo_${time}_$salt.$extension';
  }

  File _file(String name) {
    if (!isSafePhotoName(name)) {
      throw ArgumentError.value(name, 'name', 'nom de photo non autorisé');
    }
    return File(p.join(_directory.path, name));
  }

  @override
  ImageProvider? imageFor(String? name) {
    if (name == null || !isSafePhotoName(name)) return null;
    final file = _file(name);
    return file.existsSync() ? FileImage(file) : null;
  }

  @override
  Future<Uint8List?> read(String name) async {
    if (!isSafePhotoName(name)) return null;
    final file = _file(name);
    return await file.exists() ? file.readAsBytes() : null;
  }

  @override
  Future<void> write(String name, Uint8List bytes) async {
    final file = _file(name);
    await _directory.create(recursive: true);
    // Écrit à côté puis renomme : une coupure au milieu ne laisse jamais
    // une photo à moitié écrite sous son vrai nom.
    final partial = File('${file.path}.tmp');
    await partial.writeAsBytes(bytes, flush: true);
    await partial.rename(file.path);
  }

  @override
  Future<void> deleteUnreferenced(Set<String> used) async {
    try {
      if (!await _directory.exists()) return;
      await for (final entity in _directory.list()) {
        if (entity is File && !used.contains(p.basename(entity.path))) {
          await entity.delete();
        }
      }
    } catch (error) {
      // Du ménage : un échec coûte un peu de place, rien d'autre.
      debugPrint('Nettoyage des photos impossible : $error');
    }
  }
}

/// Photos en mémoire — pour les tests et les captures d'écran.
class FakePhotoStore implements PhotoStore {
  final Map<String, Uint8List> photos = {};
  final List<PhotoOrigin> requests = [];

  /// Nom renvoyé par le prochain [pick] ; `null` = la personne annule.
  String? nextPick;
  bool failNextPick = false;

  @override
  Future<String?> pick(PhotoOrigin origin) async {
    requests.add(origin);
    if (failNextPick) {
      failNextPick = false;
      throw const PhotoUnavailableException('simulée');
    }
    return nextPick;
  }

  @override
  ImageProvider? imageFor(String? name) {
    final bytes = photos[name];
    return bytes == null ? null : MemoryImage(bytes);
  }

  @override
  Future<Uint8List?> read(String name) async => photos[name];

  @override
  Future<void> write(String name, Uint8List bytes) async =>
      photos[name] = bytes;

  @override
  Future<void> deleteUnreferenced(Set<String> used) async =>
      photos.removeWhere((name, _) => !used.contains(name));
}
