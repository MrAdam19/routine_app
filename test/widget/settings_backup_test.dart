import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:routine_app/data/active_run_store.dart';
import 'package:routine_app/data/backup.dart';
import 'package:routine_app/models/reminder.dart';
import 'package:routine_app/models/routine.dart';
import 'package:routine_app/models/routine_run.dart';
import 'package:routine_app/models/routine_step.dart';
import 'package:routine_app/screens/settings_screen.dart';

import 'test_helpers.dart';

final _jpg = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 1, 2, 3]);

/// Sauvegarde, restauration et autres réglages ajoutés par la 0.3.0.
void main() {
  setUpAll(initSqfliteFfi);

  late TestServices services;

  setUp(() {
    resetMockSharedPreferences();
    services = TestServices();
  });

  Future<void> pumpSettings(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await warmUpDatabase(tester, services.repository);
    await tester.pumpWidget(wrapForTest(SettingsScreen(services: services.app)));
    await tester.pumpAndSettle();
  }

  Future<void> fill(WidgetTester tester, TestServices target) =>
      real(tester, () async {
        target.photos.photos['photo_a.jpg'] = _jpg;
        final id = await target.repository.createRoutine(Routine(
          name: 'Matin',
          reminders: [RoutineReminder.everyDay(hour: 7)],
          steps: const [
            RoutineStep(
              routineId: 0,
              label: 'Dents',
              orderIndex: 0,
              isEssential: true,
              photoName: 'photo_a.jpg',
            ),
          ],
        ));
        await target.repository.insertRunAndCheckBadge(RoutineRun(
          routineId: id,
          routineName: 'Matin',
          startedAt: DateTime(2026, 3, 9, 8),
          endedAt: DateTime(2026, 3, 9, 8, 5),
          status: RunStatus.completed,
        ));
      });

  Future<void> tapKey(WidgetTester tester, String key) async {
    await tester.tap(find.byKey(ValueKey(key)));
    await settleAfterDb(tester);
  }

  testWidgets('sauvegarder, puis restaurer sur un autre appareil',
      (tester) async {
    await fill(tester, services);
    await pumpSettings(tester);
    await tapKey(tester, 'backup-save');

    expect(find.text('Sauvegarde enregistrée.'), findsOneWidget);
    final file =
        services.backupFiles.saved['mes-routines-2026-03-10.zip'] as Uint8List;

    // Un autre appareil, avec déjà d'autres données et une pause.
    services = TestServices();
    await real(tester, () async {
      await services.repository.createRoutine(const Routine(name: 'Ancienne'));
      await services.repository.createRoutine(const Routine(name: 'Autre'));
      await services.activeRunStore.save(ActiveRunState(
        routineId: 1,
        routineName: 'Ancienne',
        stepIndex: 0,
        startedAt: DateTime(2026),
      ));
    });
    services.backupFiles.nextOpen = file;
    await tester.pumpWidget(const SizedBox());
    await pumpSettings(tester);
    await tapKey(tester, 'backup-restore');

    expect(
      find.textContaining('10 mars 2026 : 1 routine, 1 passage'),
      findsOneWidget,
    );
    await tester.tap(find.text('Remplacer'));
    await settleAfterDb(tester);
    expect(find.text('Sauvegarde restaurée.'), findsOneWidget);

    await real(tester, () async {
      final routine = (await services.repository.getAllRoutines()).single;
      expect(routine.name, 'Matin');
      expect(routine.reminders, [RoutineReminder.everyDay(hour: 7)]);
      expect(routine.steps.single.isEssential, isTrue);
      final photo = routine.steps.single.photoName!;
      expect(services.photos.photos[photo], _jpg);
      final run = (await services.repository.getHistory()).single;
      expect(run.routineId, routine.id);
      expect(
        await services.repository.getUnlockedBadgeKeys(),
        {'routines_completed_1'},
      );
      expect(await services.activeRunStore.load(), isNull);
    });
  });

  testWidgets('annuler la confirmation ne change rien', (tester) async {
    await fill(tester, services);
    services.backupFiles.nextOpen = encodeBackup(BackupData(
      createdAt: DateTime(2026, 1, 1),
      routines: const [],
      runs: const [],
      badges: const {},
      photos: const {},
    ));
    await pumpSettings(tester);
    await tapKey(tester, 'backup-restore');
    expect(find.textContaining('aucune routine, aucun passage'), findsOneWidget);
    await tester.tap(find.text('Annuler'));
    await settleAfterDb(tester);

    final routines = await real(tester, services.repository.getAllRoutines);
    expect(routines.single.name, 'Matin');
  });

  testWidgets('un fichier étranger est refusé avec un message clair',
      (tester) async {
    await fill(tester, services);
    services.backupFiles.nextOpen = _jpg;
    await pumpSettings(tester);
    await tapKey(tester, 'backup-restore');

    expect(
      find.textContaining('n\'est pas une sauvegarde de cette appli'),
      findsOneWidget,
    );
    expect(find.byType(AlertDialog), findsNothing);
    expect(await real(tester, services.repository.countRoutines), 1);
  });

  testWidgets('ne rien choisir ne dit rien', (tester) async {
    services.backupFiles.acceptSave = false;
    await pumpSettings(tester);
    await tapKey(tester, 'backup-save');
    await tapKey(tester, 'backup-restore');
    expect(find.byType(SnackBar), findsNothing);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('un échec au milieu laisse la base intacte', (tester) async {
    await fill(tester, services);
    await real(tester, () async {
      await expectLater(
        services.repository.replaceAll(
          routines: const [Routine(id: 1, name: 'Nouvelle')],
          runs: [
            RoutineRun(
              routineId: 1,
              routineName: 'Nouvelle',
              startedAt: DateTime(2026),
              endedAt: DateTime(2026),
              status: RunStatus.completed,
            ),
          ],
          badges: _FailingBadges(),
        ),
        throwsStateError,
      );
      final routines = await services.repository.getAllRoutines();
      expect(routines.single.name, 'Matin');
      expect(routines.single.reminders, hasLength(1));
      expect(await services.repository.getHistory(), hasLength(1));
      expect(await services.repository.getUnlockedBadgeKeys(), hasLength(1));
    });
  });

  group('réglages ajoutés', () {
    bool value(WidgetTester tester, String key) =>
        tester.widget<SwitchListTile>(find.byKey(ValueKey(key))).value;

    testWidgets('"Maintenant" activé, voix et alerte désactivées au départ',
        (tester) async {
      await pumpSettings(tester);
      expect(value(tester, 'setting-suggestion'), isTrue);
      expect(value(tester, 'setting-speak'), isFalse);
      expect(value(tester, 'setting-timer-alert'), isFalse);
    });

    testWidgets('la voix demande une voix hors ligne', (tester) async {
      services.speaker.available = false;
      await pumpSettings(tester);
      await tapKey(tester, 'setting-speak');
      expect(services.settings.speakSteps, isFalse);
      expect(find.textContaining('Aucune voix hors ligne'), findsOneWidget);

      services.speaker.available = true;
      await tapKey(tester, 'setting-speak');
      expect(services.settings.speakSteps, isTrue);
    });

    testWidgets('l\'alerte demande l\'autorisation, et respecte un refus',
        (tester) async {
      services.timerAlert
        ..allowed = false
        ..grantsOnRequest = false;
      await pumpSettings(tester);
      await tapKey(tester, 'setting-timer-alert');
      expect(services.settings.timerAlertEnabled, isFalse);
      expect(find.textContaining('rien ne change'), findsOneWidget);

      services.timerAlert.grantsOnRequest = true;
      await tapKey(tester, 'setting-timer-alert');
      expect(services.settings.timerAlertEnabled, isTrue);
      expect(services.settings.timerAlertOffered, isTrue);
    });

    testWidgets('autorisation perdue depuis : le réglage le dit',
        (tester) async {
      services.timerAlert.allowed = false;
      await services.settings.setTimerAlertEnabled(true);
      await pumpSettings(tester);
      expect(
        find.textContaining('Android ne l\'autorise pas pour l\'instant'),
        findsOneWidget,
      );
    });
  });
}

/// Échoue une fois routines et passages déjà remplacés dans la transaction.
class _FailingBadges extends Fake implements Map<String, DateTime> {
  @override
  Iterable<MapEntry<String, DateTime>> get entries =>
      throw StateError('panne simulée');
}
