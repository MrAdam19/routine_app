import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

import '../data/backup.dart' show kMaxBackupBytes;

/// Le fichier choisi est trop gros pour être une sauvegarde de l'app.
class BackupFileTooLargeException implements Exception {
  const BackupFileTooLargeException();
}

/// Enregistre et ouvre un fichier là où la personne le décide, avec le
/// sélecteur d'Android. L'app n'a accès qu'au fichier désigné : aucune
/// permission de stockage.
abstract class BackupFiles {
  /// Renvoie `false` si la personne annule.
  Future<bool> save(String fileName, Uint8List bytes);

  /// Contenu du fichier choisi, ou `null` si la personne annule.
  Future<Uint8List?> open();
}

class DeviceBackupFiles implements BackupFiles {
  const DeviceBackupFiles();

  @override
  Future<bool> save(String fileName, Uint8List bytes) async {
    final saved = await FilePicker.saveFile(
      fileName: fileName,
      bytes: bytes,
      mimeType: 'application/zip',
    );
    return saved != null;
  }

  @override
  Future<Uint8List?> open() async {
    // Tout type de fichier : selon l'endroit (messagerie, clé USB, Drive…),
    // Android ne reconnaît pas toujours un .zip. Le contenu est vérifié
    // ensuite par `decodeBackup`.
    final file = await FilePicker.pickFile();
    if (file == null) return null;
    if ((await file.length() ?? 0) > kMaxBackupBytes) {
      throw const BackupFileTooLargeException();
    }
    // Lu par morceaux : la taille annoncée peut manquer ou être fausse, et
    // un fichier démesuré ne doit pas remplir la mémoire.
    final content = BytesBuilder(copy: false);
    await for (final chunk in file.readAsByteStream()) {
      content.add(chunk);
      if (content.length > kMaxBackupBytes) {
        throw const BackupFileTooLargeException();
      }
    }
    return content.takeBytes();
  }
}

/// Fichiers simulés — pour les tests et les captures d'écran.
class FakeBackupFiles implements BackupFiles {
  /// Prochain fichier "choisi" ; `null` = la personne annule.
  Uint8List? nextOpen;
  bool acceptSave = true;
  final Map<String, Uint8List> saved = {};

  @override
  Future<bool> save(String fileName, Uint8List bytes) async {
    if (acceptSave) saved[fileName] = bytes;
    return acceptSave;
  }

  @override
  Future<Uint8List?> open() async => nextOpen;
}
