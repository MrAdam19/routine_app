import 'dart:convert';

import 'package:flutter/foundation.dart';

/// Ce qu'une notification transporte avec elle : de quoi rouvrir la bonne
/// routine et, pour un rappel, de quoi se reprogrammer toute seule ("Dans
/// 10 min") sans que l'app soit ouverte — donc aussi ses textes, déjà dans
/// la langue de la personne.
@immutable
class NotificationPayload {
  const NotificationPayload({
    required this.routineId,
    this.title = '',
    this.body = '',
    this.startLabel = '',
    this.snoozeLabel = '',
    this.channelName = '',
    this.channelDescription = '',
  });

  final int routineId;
  final String title;
  final String body;
  final String startLabel;
  final String snoozeLabel;
  final String channelName;
  final String channelDescription;

  /// Un report n'est possible que si les textes sont là : une notification
  /// programmée par la version 0.2.1 ne transporte que la routine.
  bool get canSnooze => title.isNotEmpty && channelName.isNotEmpty;

  /// Format des versions <= 0.2.1 : `routine:<id>`. Android garde les
  /// notifications déjà programmées à travers une mise à jour de l'app ;
  /// elles doivent continuer d'ouvrir la bonne routine.
  static const _legacyPrefix = 'routine:';

  static NotificationPayload? fromString(String? raw) {
    if (raw == null) return null;
    if (raw.startsWith(_legacyPrefix)) {
      final id = int.tryParse(raw.substring(_legacyPrefix.length));
      return id == null ? null : NotificationPayload(routineId: id);
    }
    try {
      final json = jsonDecode(raw);
      if (json is! Map<String, Object?>) return null;
      final id = json['routine'];
      if (id is! int) return null;
      String text(String key) => json[key] is String ? json[key]! as String : '';
      return NotificationPayload(
        routineId: id,
        title: text('title'),
        body: text('body'),
        startLabel: text('start'),
        snoozeLabel: text('snooze'),
        channelName: text('channel'),
        channelDescription: text('channelDescription'),
      );
    } on FormatException {
      return null;
    }
  }

  @override
  String toString() => jsonEncode({
        'routine': routineId,
        'title': title,
        'body': body,
        'start': startLabel,
        'snooze': snoozeLabel,
        'channel': channelName,
        'channelDescription': channelDescription,
      });
}
