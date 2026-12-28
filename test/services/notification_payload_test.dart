import 'package:flutter_test/flutter_test.dart';

import 'package:routine_app/services/notification_payload.dart';

void main() {
  test('aller-retour fidèle, accents et guillemets compris', () {
    const payload = NotificationPayload(
      routineId: 12,
      minutesOfDay: 450,
      title: 'Routine « du soir » "é"',
      body: 'C\'est le moment.',
      startLabel: 'Commencer',
      snoozeLabel: 'Dans 10 min',
      channelName: 'Rappels',
      channelDescription: 'Desc',
    );

    final read = NotificationPayload.fromString(payload.toString())!;

    expect(read.routineId, 12);
    expect(read.minutesOfDay, 450);
    expect(read.title, payload.title);
    expect(read.body, payload.body);
    expect(read.startLabel, payload.startLabel);
    expect(read.snoozeLabel, payload.snoozeLabel);
    expect(read.channelName, payload.channelName);
    expect(read.channelDescription, payload.channelDescription);
    expect(read.canSnooze, isTrue);
  });

  test('une notification programmée par la 0.2.1 ouvre encore sa routine', () {
    final read = NotificationPayload.fromString('routine:7')!;
    expect(read.routineId, 7);
    expect(read.minutesOfDay, isNull);
    expect(read.canSnooze, isFalse);
  });

  test('un contenu inattendu est ignoré sans erreur', () {
    for (final raw in [
      null,
      '',
      'routine:',
      'routine:abc',
      'autre',
      '[]',
      '{}',
      '{"routine":"7"}',
    ]) {
      expect(NotificationPayload.fromString(raw), isNull, reason: '$raw');
    }
    expect(
      NotificationPayload.fromString('{"routine":7,"title":3}')!.title,
      isEmpty,
    );
  });
}
