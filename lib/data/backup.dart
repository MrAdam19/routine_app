import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

import '../models/badge.dart';
import '../models/reminder.dart';
import '../models/routine.dart';
import '../models/routine_run.dart';
import '../models/routine_step.dart';
import '../services/photo_store.dart'
    show isSafePhotoName, kMaxPhotoBytes, photoExtensionOf;

/// Tout ce que la personne a créé ou accumulé dans l'app : ce qu'un fichier
/// de sauvegarde contient. Les réglages (thème, sons…) n'en font pas
/// partie : ils dépendent de l'appareil.
class BackupData {
  const BackupData({
    required this.createdAt,
    required this.routines,
    required this.runs,
    required this.badges,
    required this.photos,
  });

  final DateTime createdAt;

  /// Dans l'ordre d'affichage. Leurs `id` n'ont de sens qu'à l'intérieur de
  /// cette sauvegarde : ils relient [runs] à leur routine.
  final List<Routine> routines;
  final List<RoutineRun> runs;

  /// Clé de badge -> date de déblocage.
  final Map<String, DateTime> badges;

  /// Nom de photo -> contenu.
  final Map<String, Uint8List> photos;
}

enum BackupError {
  /// Ce fichier n'est pas une sauvegarde de Mes routines.
  notABackup,

  /// Sauvegarde faite par une version plus récente de l'app.
  newerVersion,

  /// C'en est une, mais elle est abîmée ou incohérente.
  corrupted,

  /// Au-delà des tailles raisonnables.
  tooLarge,
}

class BackupFormatException implements Exception {
  const BackupFormatException(this.error, [this.detail = '']);

  final BackupError error;
  final String detail;

  @override
  String toString() => 'BackupFormatException(${error.name}) $detail';
}

const int kBackupFormat = 1;
const int kMaxBackupBytes = 200 * 1024 * 1024;
const int _maxJsonBytes = 32 * 1024 * 1024;
const int _maxRoutines = 2000;
const int _maxStepsPerRoutine = 500;
const int _maxRuns = 200000;
const int _maxTextLength = 500;
const int _maxStepSeconds = 24 * 60 * 60;

const String _appTag = 'mes-routines';
const String _jsonName = 'sauvegarde.json';
const String _photoPrefix = 'photos/';

/// Une archive zip ordinaire : un fichier JSON lisible, et les photos à
/// côté. Rien de chiffré ni de caché — la personne peut l'ouvrir et voir
/// exactement ce qu'elle contient.
Uint8List encodeBackup(BackupData data) {
  final routineIndex = <int, int>{
    for (var i = 0; i < data.routines.length; i++)
      if (data.routines[i].id != null) data.routines[i].id!: i,
  };

  final json = <String, Object?>{
    'app': _appTag,
    'format': kBackupFormat,
    'createdAt': data.createdAt.toIso8601String(),
    'routines': [
      for (final routine in data.routines)
        {
          'name': routine.name,
          'demo': routine.isDemo,
          'icon': routine.iconCodePoint,
          'reminders': [
            for (final reminder in routine.reminders)
              {
                'minutes': reminder.minutesOfDay,
                'days': (reminder.weekdays.toList()..sort()),
              },
          ],
          'steps': [
            for (final step in routine.steps)
              {
                'label': step.label,
                'icon': step.iconCodePoint,
                'seconds': step.durationSeconds,
                'essential': step.isEssential,
                // Une photo disparue du disque n'est pas annoncée : la
                // sauvegarde serait sinon incohérente dès sa création.
                'photo': data.photos.containsKey(step.photoName)
                    ? step.photoName
                    : null,
              },
          ],
        },
    ],
    'runs': [
      for (final run in data.runs)
        {
          // `null` quand la routine a été supprimée depuis : l'historique,
          // lui, reste.
          'routine': routineIndex[run.routineId],
          'name': run.routineName,
          'startedAt': run.startedAt.toIso8601String(),
          'endedAt': run.endedAt.toIso8601String(),
          'status': run.status.name,
          'activeSeconds': run.activeSeconds,
        },
    ],
    'badges': {
      for (final entry in data.badges.entries)
        entry.key: entry.value.toIso8601String(),
    },
  };

  final archive = Archive()
    ..add(ArchiveFile.string(
      _jsonName,
      const JsonEncoder.withIndent(' ').convert(json),
    ));
  for (final entry in data.photos.entries) {
    archive.add(ArchiveFile.noCompress(
      '$_photoPrefix${entry.key}',
      entry.value.length,
      entry.value,
    ));
  }
  final bytes = ZipEncoder().encodeBytes(archive);
  // Mieux vaut le dire maintenant que le jour où il faudra la restaurer.
  if (bytes.length > kMaxBackupBytes) {
    throw const BackupFormatException(BackupError.tooLarge);
  }
  return bytes;
}

/// Relit une sauvegarde en vérifiant tout avant de rendre quoi que ce soit.
/// Le fichier vient de l'extérieur de l'app : il peut être tronqué, sans
/// rapport, ou fabriqué. Lève [BackupFormatException], jamais autre chose.
BackupData decodeBackup(Uint8List bytes) {
  if (bytes.length > kMaxBackupBytes) {
    throw const BackupFormatException(BackupError.tooLarge);
  }
  // Signature zip : écarte d'emblée une photo, un PDF, un fichier vide…
  if (bytes.length < 4 || bytes[0] != 0x50 || bytes[1] != 0x4B) {
    throw const BackupFormatException(BackupError.notABackup);
  }

  try {
    return _decode(bytes);
  } on BackupFormatException {
    rethrow;
  } catch (error) {
    // Zip tronqué, UTF-8 invalide, somme de contrôle fausse…
    throw BackupFormatException(BackupError.corrupted, '$error');
  }
}

BackupData _decode(Uint8List bytes) {
  final archive = ZipDecoder().decodeBytes(bytes);

  ArchiveFile? jsonEntry;
  final photoEntries = <String, ArchiveFile>{};
  var totalSize = 0;
  for (final file in archive) {
    if (!file.isFile) continue;
    // Taille annoncée, vérifiée avant de décompresser quoi que ce soit.
    totalSize += file.size;
    if (file.size < 0 || totalSize > kMaxBackupBytes) {
      throw const BackupFormatException(BackupError.tooLarge);
    }
    if (file.name == _jsonName) {
      jsonEntry = file;
    } else if (file.name.startsWith(_photoPrefix)) {
      photoEntries[file.name.substring(_photoPrefix.length)] = file;
    }
    // Tout autre fichier de l'archive est ignoré.
  }
  if (jsonEntry == null) {
    throw const BackupFormatException(BackupError.notABackup);
  }
  if (jsonEntry.size > _maxJsonBytes) {
    throw const BackupFormatException(BackupError.tooLarge);
  }

  final root = jsonDecode(utf8.decode(_contentOf(jsonEntry)));
  if (root is! Map<String, Object?> || root['app'] != _appTag) {
    throw const BackupFormatException(BackupError.notABackup);
  }
  final format = root['format'];
  if (format is! int || format < 1) _corrupted('format');
  if (format > kBackupFormat) {
    throw const BackupFormatException(BackupError.newerVersion);
  }

  final photos = <String, Uint8List>{};
  String? photo(Object? value) {
    if (value == null) return null;
    if (value is! String || !isSafePhotoName(value)) _corrupted('photo');
    if (photos.containsKey(value)) return value;
    final entry = photoEntries[value];
    if (entry == null) _corrupted('photo absente');
    if (entry.size > kMaxPhotoBytes) {
      throw const BackupFormatException(BackupError.tooLarge);
    }
    final content = _contentOf(entry);
    if (photoExtensionOf(content) == null) _corrupted('photo illisible');
    photos[value] = content;
    return value;
  }

  final rawRoutines = _list(root['routines'], _maxRoutines, 'routines');
  final routines = <Routine>[];
  for (var i = 0; i < rawRoutines.length; i++) {
    final raw = _map(rawRoutines[i], 'routine');
    final rawSteps = _list(raw['steps'], _maxStepsPerRoutine, 'steps');
    routines.add(Routine(
      // Rang + 1 : un identifiant propre à cette sauvegarde, jamais nul.
      id: i + 1,
      name: _text(raw['name'], 'name'),
      isDemo: raw['demo'] == true,
      orderIndex: i,
      iconCodePoint: _optionalInt(raw['icon'], 'icon'),
      reminders: [
        for (final item in _list(
          raw['reminders'],
          kMaxRemindersPerRoutine,
          'reminders',
        ))
          _reminder(_map(item, 'reminder')),
      ],
      steps: [
        for (var s = 0; s < rawSteps.length; s++)
          _step(_map(rawSteps[s], 'step'), i + 1, s, photo),
      ],
    ));
  }

  final runs = [
    for (final item in _list(root['runs'], _maxRuns, 'runs'))
      _run(_map(item, 'run'), routines.length),
  ];

  final knownBadges = {for (final badge in kBadgeCatalog) badge.key};
  final badges = <String, DateTime>{
    for (final entry in _map(root['badges'], 'badges').entries)
      // Un badge inconnu de cette version n'a pas d'écran où s'afficher.
      if (knownBadges.contains(entry.key))
        entry.key: _date(entry.value, 'badge'),
  };

  return BackupData(
    createdAt: _date(root['createdAt'], 'createdAt'),
    routines: routines,
    runs: runs,
    badges: badges,
    photos: photos,
  );
}

Uint8List _contentOf(ArchiveFile file) {
  final content = file.readBytes();
  // La taille annoncée doit être la vraie, et le contenu intact.
  if (content == null || content.length != file.size) {
    _corrupted('contenu de ${file.name}');
  }
  if (file.crc32 != null && getCrc32(content) != file.crc32) {
    _corrupted('somme de contrôle de ${file.name}');
  }
  return content;
}

RoutineReminder _reminder(Map<String, Object?> raw) {
  final minutes = raw['minutes'];
  if (minutes is! int || minutes < 0 || minutes >= 24 * 60) {
    _corrupted('minutes');
  }
  final days = <int>{};
  for (final day in _list(raw['days'], 7, 'days')) {
    if (day is! int || day < DateTime.monday || day > DateTime.sunday) {
      _corrupted('days');
    }
    days.add(day);
  }
  if (days.isEmpty) _corrupted('days');
  return RoutineReminder(minutesOfDay: minutes, weekdays: days);
}

RoutineStep _step(
  Map<String, Object?> raw,
  int routineId,
  int index,
  String? Function(Object?) photo,
) {
  final seconds = _optionalInt(raw['seconds'], 'seconds');
  if (seconds != null && (seconds < 0 || seconds > _maxStepSeconds)) {
    _corrupted('seconds');
  }
  return RoutineStep(
    routineId: routineId,
    label: _text(raw['label'], 'label'),
    iconCodePoint: _optionalInt(raw['icon'], 'icon'),
    durationSeconds: seconds,
    isEssential: raw['essential'] == true,
    photoName: photo(raw['photo']),
    orderIndex: index,
  );
}

RoutineRun _run(Map<String, Object?> raw, int routineCount) {
  final index = _optionalInt(raw['routine'], 'routine');
  if (index != null && (index < 0 || index >= routineCount)) {
    _corrupted('routine');
  }
  final active = _optionalInt(raw['activeSeconds'], 'activeSeconds');
  if (active != null && active < 0) _corrupted('activeSeconds');
  final status = RunStatus.values.asNameMap()[raw['status']];
  if (status == null) _corrupted('status');
  return RoutineRun(
    // 0 = routine supprimée avant la sauvegarde.
    routineId: index == null ? 0 : index + 1,
    routineName: _text(raw['name'], 'name'),
    startedAt: _date(raw['startedAt'], 'startedAt'),
    endedAt: _date(raw['endedAt'], 'endedAt'),
    status: status,
    activeSeconds: active,
  );
}

Never _corrupted(String detail) =>
    throw BackupFormatException(BackupError.corrupted, detail);

Map<String, Object?> _map(Object? value, String what) =>
    value is Map<String, Object?> ? value : _corrupted(what);

List<Object?> _list(Object? value, int max, String what) {
  if (value is! List<Object?>) _corrupted(what);
  if (value.length > max) {
    throw BackupFormatException(BackupError.tooLarge, what);
  }
  return value;
}

String _text(Object? value, String what) {
  if (value is! String || value.trim().isEmpty) _corrupted(what);
  if (value.length > _maxTextLength) _corrupted(what);
  return value;
}

int? _optionalInt(Object? value, String what) {
  if (value == null) return null;
  return value is int ? value : _corrupted(what);
}

DateTime _date(Object? value, String what) {
  final date = value is String ? DateTime.tryParse(value) : null;
  return date ?? _corrupted(what);
}
