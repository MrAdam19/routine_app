import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:routine_app/data/backup.dart';
import 'package:routine_app/models/reminder.dart';
import 'package:routine_app/models/routine.dart';
import 'package:routine_app/models/routine_run.dart';
import 'package:routine_app/models/routine_step.dart';

final _jpg = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 1, 2, 3]);

BackupData _sample() => BackupData(
      createdAt: DateTime(2026, 12, 27, 21, 30),
      routines: [
        Routine(
          id: 42,
          name: 'Matin « é »',
          iconCodePoint: 0xe123,
          isDemo: true,
          reminders: [
            RoutineReminder(minutesOfDay: 450, weekdays: const {1, 5}),
            RoutineReminder.everyDay(hour: 20),
          ],
          steps: const [
            RoutineStep(
              routineId: 42,
              label: 'Dents',
              orderIndex: 0,
              durationSeconds: 120,
              iconCodePoint: 0xe456,
              isEssential: true,
              photoName: 'photo_a.jpg',
            ),
            RoutineStep(
              routineId: 42,
              label: 'Photo perdue',
              orderIndex: 1,
              photoName: 'photo_perdue.jpg',
            ),
          ],
        ),
        const Routine(id: 7, name: 'Vide'),
      ],
      runs: [
        RoutineRun(
          routineId: 7,
          routineName: 'Vide',
          startedAt: DateTime(2026, 12, 1, 8),
          endedAt: DateTime(2026, 12, 1, 8, 5),
          status: RunStatus.completed,
          activeSeconds: 240,
        ),
        RoutineRun(
          routineId: 99, // supprimée depuis
          routineName: 'Ancienne',
          startedAt: DateTime(2026, 11, 1, 8),
          endedAt: DateTime(2026, 11, 1, 8, 5),
          status: RunStatus.interrupted,
        ),
      ],
      badges: {'routines_completed_1': DateTime(2026, 12, 1, 8, 5)},
      photos: {'photo_a.jpg': _jpg},
    );

/// Reconstruit l'archive en modifiant son JSON.
Uint8List _tamper(
  void Function(Map<String, Object?> json) change, {
  Map<String, List<int>> photos = const {},
}) {
  final archive = ZipDecoder().decodeBytes(encodeBackup(_sample()));
  final json = jsonDecode(
    utf8.decode(archive.findFile('sauvegarde.json')!.content),
  ) as Map<String, Object?>;
  change(json);
  final result = Archive()
    ..add(ArchiveFile.string('sauvegarde.json', jsonEncode(json)))
    ..add(ArchiveFile.bytes('photos/photo_a.jpg', _jpg));
  photos.forEach((name, bytes) => result.add(ArchiveFile.bytes(name, bytes)));
  return ZipEncoder().encodeBytes(result);
}

Matcher _fails(BackupError error) => throwsA(
      isA<BackupFormatException>().having((e) => e.error, 'error', error),
    );

void main() {
  test('aller-retour complet', () {
    final read = decodeBackup(encodeBackup(_sample()));

    expect(read.createdAt, DateTime(2026, 12, 27, 21, 30));
    expect(read.routines.map((r) => r.name), ['Matin « é »', 'Vide']);
    final morning = read.routines.first;
    expect(morning.isDemo, isTrue);
    expect(morning.iconCodePoint, 0xe123);
    expect(morning.reminders, _sample().routines.first.reminders);
    expect(morning.steps.map((s) => s.label), ['Dents', 'Photo perdue']);
    expect(morning.steps.first.durationSeconds, 120);
    expect(morning.steps.first.iconCodePoint, 0xe456);
    expect(morning.steps.first.isEssential, isTrue);
    expect(morning.steps.first.photoName, 'photo_a.jpg');
    // Photo introuvable au moment de la sauvegarde : l'étape garde son
    // icône.
    expect(morning.steps.last.photoName, isNull);
    expect(read.photos, {'photo_a.jpg': _jpg});
    expect(read.badges, _sample().badges);

    // Chaque passage retrouve sa routine ; celui d'une routine supprimée
    // reste dans l'historique sans en désigner une autre.
    expect(read.runs.first.routineId, read.routines.last.id);
    expect(read.runs.first.activeSeconds, 240);
    expect(read.runs.last.routineId, 0);
    expect(read.runs.last.status, RunStatus.interrupted);
    expect(read.runs.last.activeSeconds, isNull);
  });

  test('une app vide se sauvegarde aussi', () {
    final read = decodeBackup(encodeBackup(BackupData(
      createdAt: DateTime(2026),
      routines: const [],
      runs: const [],
      badges: const {},
      photos: const {},
    )));
    expect(read.routines, isEmpty);
    expect(read.runs, isEmpty);
  });

  test('un fichier sans rapport est reconnu comme tel', () {
    expect(() => decodeBackup(Uint8List(0)), _fails(BackupError.notABackup));
    expect(() => decodeBackup(_jpg), _fails(BackupError.notABackup));
    final otherZip = ZipEncoder().encodeBytes(
      Archive()..add(ArchiveFile.string('lisez-moi.txt', 'bonjour')),
    );
    expect(() => decodeBackup(otherZip), _fails(BackupError.notABackup));
    expect(
      () => decodeBackup(_tamper((json) => json['app'] = 'autre')),
      _fails(BackupError.notABackup),
    );
  });

  test('tronqué ou abîmé à n\'importe quel endroit : refusé proprement', () {
    final whole = encodeBackup(_sample());
    for (var length = 4; length < whole.length; length += 7) {
      expect(
        () => decodeBackup(Uint8List.sublistView(whole, 0, length)),
        throwsA(isA<BackupFormatException>()),
        reason: '$length octets sur ${whole.length}',
      );
    }
    // Un octet changé dans la photo : la somme de contrôle le voit.
    final damaged = Uint8List.fromList(whole);
    final at = _indexOf(damaged, _jpg);
    damaged[at + 5] ^= 0xFF;
    expect(() => decodeBackup(damaged), _fails(BackupError.corrupted));
  });

  test('version future', () {
    expect(
      () => decodeBackup(_tamper((json) => json['format'] = 2)),
      _fails(BackupError.newerVersion),
    );
  });

  test('contenu incohérent ou piégé : refusé en bloc', () {
    Map<String, Object?> routine(Map<String, Object?> json) =>
        (json['routines']! as List).first as Map<String, Object?>;
    Map<String, Object?> step(Map<String, Object?> json) =>
        (routine(json)['steps']! as List).first as Map<String, Object?>;
    Map<String, Object?> reminder(Map<String, Object?> json) =>
        (routine(json)['reminders']! as List).first as Map<String, Object?>;
    Map<String, Object?> run(Map<String, Object?> json) =>
        (json['runs']! as List).first as Map<String, Object?>;

    final changes = <String, void Function(Map<String, Object?>)>{
      'format absent': (j) => j.remove('format'),
      'routines absentes': (j) => j.remove('routines'),
      'nom vide': (j) => routine(j)['name'] = ' ',
      'nom démesuré': (j) => routine(j)['name'] = 'a' * 501,
      'durée négative': (j) => step(j)['seconds'] = -1,
      'durée de texte': (j) => step(j)['seconds'] = '60',
      'heure impossible': (j) => reminder(j)['minutes'] = 1440,
      'jour impossible': (j) => reminder(j)['days'] = [0],
      'aucun jour': (j) => reminder(j)['days'] = <int>[],
      'photo hors du dossier': (j) => step(j)['photo'] = '../x.jpg',
      'photo absente': (j) => step(j)['photo'] = 'photo_b.jpg',
      'photo qui n\'en est pas une': (j) => step(j)['photo'] = 'faux.jpg',
      'passage sans routine valable': (j) => run(j)['routine'] = 2,
      'statut inconnu': (j) => run(j)['status'] = 'failed',
      'date illisible': (j) => run(j)['endedAt'] = 'hier',
    };
    for (final entry in changes.entries) {
      expect(
        () => decodeBackup(_tamper(
          entry.value,
          photos: {
            'photos/faux.jpg': utf8.encode('texte'),
            'photos/../x.jpg': _jpg,
          },
        )),
        _fails(BackupError.corrupted),
        reason: entry.key,
      );
    }
  });

  test('trop de routines', () {
    expect(
      () => decodeBackup(_tamper((json) {
        final first = (json['routines']! as List).first;
        json['routines'] = List.filled(2001, first);
      })),
      _fails(BackupError.tooLarge),
    );
  });

  test('un badge inconnu de cette version est laissé de côté', () {
    final read = decodeBackup(_tamper(
      (json) => (json['badges']! as Map)['inconnu'] = '2026-01-01T00:00:00',
    ));
    expect(read.badges.keys, isNot(contains('inconnu')));
  });
}

int _indexOf(Uint8List haystack, Uint8List needle) {
  for (var i = 0; i <= haystack.length - needle.length; i++) {
    var j = 0;
    while (j < needle.length && haystack[i + j] == needle[j]) {
      j++;
    }
    if (j == needle.length) return i;
  }
  throw StateError('introuvable');
}
