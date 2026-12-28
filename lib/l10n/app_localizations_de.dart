// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Meine Routinen';

  @override
  String get commonCancel => 'Abbrechen';

  @override
  String get commonDelete => 'Löschen';

  @override
  String get commonEdit => 'Bearbeiten';

  @override
  String get commonSave => 'Speichern';

  @override
  String get commonShortVersion => 'Kurzversion';

  @override
  String stepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Schritte',
      one: '1 Schritt',
      zero: 'Keine Schritte',
    );
    return '$_temp0';
  }

  @override
  String routineTimersTotal(int count, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Timer: $duration',
      one: 'Timer: $duration',
    );
    return '$_temp0';
  }

  @override
  String get dayToday => 'Heute';

  @override
  String get dayYesterday => 'Gestern';

  @override
  String get homeNewRoutine => 'Neue Routine';

  @override
  String get homeEmptyTitle => 'Noch keine Routinen';

  @override
  String get homeEmptyBody =>
      'Eine Routine ist eine Reihe von Schritten, die einzeln angezeigt werden. Erstelle deine eigene oder beginne wieder mit den Beispielen.';

  @override
  String get homeEmptyCreate => 'Routine erstellen';

  @override
  String get homeEmptyRestoreExamples => 'Beispielroutinen zurückholen';

  @override
  String homePausedTitle(String name) {
    return 'Pausiert: $name';
  }

  @override
  String get homePausedSubtitle =>
      'Genau da weitermachen, wo du aufgehört hast';

  @override
  String get homeResume => 'Fortsetzen';

  @override
  String get homeRestart => 'Neu beginnen';

  @override
  String get homeResumeOrRestartTitle => 'Diese Routine ist pausiert';

  @override
  String homeResumeOrRestartBody(String name) {
    return '„$name“ an der letzten Stelle fortsetzen oder von vorn beginnen?';
  }

  @override
  String get homeDuplicate => 'Duplizieren';

  @override
  String homeDuplicateName(String name) {
    return '$name (Kopie)';
  }

  @override
  String get homeMoveUp => 'Nach oben';

  @override
  String get homeMoveDown => 'Nach unten';

  @override
  String get homeDeleteTitle => 'Diese Routine löschen?';

  @override
  String homeDeleteBody(String name) {
    return '„$name“ wird endgültig gelöscht. Der Verlauf ihrer Durchgänge bleibt erhalten.';
  }

  @override
  String homeRoutineMenu(String name) {
    return 'Optionen für „$name“';
  }

  @override
  String get homeNowTitle => 'Jetzt';

  @override
  String get homeNowStart => 'Starten';

  @override
  String get homeOthersTitle => 'Weitere Routinen';

  @override
  String homeStartShortVersion(String name) {
    return 'Kurzversion von „$name“';
  }

  @override
  String get editorTitleNew => 'Neue Routine';

  @override
  String get editorTitleEdit => 'Routine bearbeiten';

  @override
  String get editorUseTemplate => 'Mit einer Vorlage beginnen';

  @override
  String get editorRoutineIcon => 'Symbol der Routine';

  @override
  String get editorNameLabel => 'Name der Routine';

  @override
  String get editorNameRequired => 'Gib der Routine einen Namen';

  @override
  String get editorStepsTitle => 'Schritte';

  @override
  String get editorStepHint => 'Name des Schritts';

  @override
  String get editorAddStep => 'Schritt hinzufügen';

  @override
  String get editorDeleteStep => 'Diesen Schritt entfernen';

  @override
  String get editorDragStep => 'Zum Verschieben gedrückt halten';

  @override
  String get editorStepIcon => 'Symbol des Schritts';

  @override
  String get editorIconChip => 'Symbol';

  @override
  String get editorEssentialChip => 'Wesentlich';

  @override
  String get editorEssentialHint =>
      'Die wesentlichen Schritte bilden die Kurzversion für schwierige Tage.';

  @override
  String get editorPhotoChip => 'Foto';

  @override
  String get editorPhotoTitle => 'Foto des Schritts';

  @override
  String get editorPhotoHint =>
      'Es ersetzt das Symbol und bleibt auf diesem Gerät.';

  @override
  String get editorPhotoGallery => 'Foto auswählen';

  @override
  String get editorPhotoCamera => 'Foto aufnehmen';

  @override
  String get editorPhotoRemove => 'Foto entfernen';

  @override
  String get editorPhotoUnavailable =>
      'Dieses Foto konnte nicht verwendet werden.';

  @override
  String get editorValidationMessage =>
      'Gib der Routine einen Namen und mindestens einen Schritt.';

  @override
  String get editorDiscardTitle => 'Ohne Speichern verlassen?';

  @override
  String get editorDiscardBody => 'Deine Änderungen werden nicht übernommen.';

  @override
  String get editorDiscardConfirm => 'Verlassen';

  @override
  String get editorDiscardKeepEditing => 'Weiter bearbeiten';

  @override
  String get editorTemplateReplaceTitle => 'Durch die Vorlage ersetzen?';

  @override
  String get editorTemplateReplaceBody =>
      'Der Name und die Schritte, die du schon eingegeben hast, werden durch die der Vorlage ersetzt.';

  @override
  String get editorTemplateReplaceConfirm => 'Ersetzen';

  @override
  String get editorReminderTitle => 'Erinnerungen';

  @override
  String get editorReminderSwitch => 'Erinnere mich';

  @override
  String get editorReminderHint =>
      'Eine dezente Benachrichtigung zur gewählten Uhrzeit.';

  @override
  String get editorReminderTime => 'Uhrzeit';

  @override
  String get editorReminderAdd => 'Erinnerung hinzufügen';

  @override
  String get editorReminderRemove => 'Diese Erinnerung entfernen';

  @override
  String get editorReminderNoDays =>
      'Kein Tag ausgewählt: Die Erinnerung wird nicht geplant.';

  @override
  String get editorReminderDenied =>
      'Benachrichtigungen sind für diese App ausgeschaltet. Die Erinnerung ist gespeichert, erscheint aber erst, wenn du Benachrichtigungen in den Einstellungen erlaubst.';

  @override
  String get templatesTitle => 'Vorlagen';

  @override
  String get templatesHint => 'Ein Ausgangspunkt, den du frei anpassen kannst.';

  @override
  String get durationPickerTitle => 'Dauer des Schritts';

  @override
  String get durationPickerConfirm => 'Übernehmen';

  @override
  String get durationNoLimit => 'Ohne Zeitlimit';

  @override
  String get iconPickerTitle => 'Symbol auswählen';

  @override
  String iconPickerItem(int number) {
    return 'Symbol $number';
  }

  @override
  String get reminderEveryDay => 'jeden Tag';

  @override
  String get reminderWeekdays => 'Montag bis Freitag';

  @override
  String get reminderWeekends => 'am Wochenende';

  @override
  String get reminderNotificationBody =>
      'Jetzt wäre ein guter Moment – wann immer du möchtest.';

  @override
  String get reminderChannelName => 'Erinnerungen an Routinen';

  @override
  String get reminderChannelDescription =>
      'Benachrichtigung zur gewählten Uhrzeit einer Routine.';

  @override
  String get reminderActionStart => 'Starten';

  @override
  String get reminderActionSnooze => 'In 10 min';

  @override
  String timerAlertBody(String step) {
    return 'Aktueller Schritt: $step';
  }

  @override
  String get timerAlertChannelName => 'Timer-Ende';

  @override
  String get timerAlertChannelDescription =>
      'Meldet sich, wenn ein Timer endet, während die App nicht auf dem Bildschirm ist.';

  @override
  String playerStepOf(int current, int total) {
    return 'Schritt $current von $total';
  }

  @override
  String get playerNext => 'Nächster Schritt';

  @override
  String get playerFinish => 'Abschließen';

  @override
  String get playerPrevious => 'Vorheriger Schritt';

  @override
  String get playerPause => 'Pause';

  @override
  String get playerFinishLater => 'Ein andermal beenden';

  @override
  String get playerTimerDone => 'Timer beendet';

  @override
  String get playerAddMinute => '+ 1 min';

  @override
  String get playerSwitchToShort => 'Zur Kurzversion wechseln';

  @override
  String get timerAlertOfferTitle => 'Beim nächsten Mal Bescheid geben?';

  @override
  String get timerAlertOfferBody =>
      'Der Timer ist abgelaufen, während die App nicht auf dem Bildschirm war. Eine Benachrichtigung kann dir Bescheid geben, auch bei ausgeschaltetem Bildschirm. Android bittet dich vielleicht um Erlaubnis.';

  @override
  String get timerAlertOfferDecline => 'Nein danke';

  @override
  String get timerAlertOfferAccept => 'Einschalten';

  @override
  String get timerAlertDenied =>
      'Android hat es nicht erlaubt, es ändert sich also nichts. Du kannst es in den Einstellungen noch einmal versuchen.';

  @override
  String get playerNoSteps => 'Diese Routine hat noch keine Schritte.';

  @override
  String get playerDoneTitle => 'Routine abgeschlossen';

  @override
  String playerDoneBody(String name) {
    return '„$name“ ist abgeschlossen.';
  }

  @override
  String playerDoneDuration(String duration) {
    return 'In $duration';
  }

  @override
  String get playerDoneButton => 'Zurück zu meinen Routinen';

  @override
  String get playerBadgeUnlocked => 'Neues Abzeichen';

  @override
  String get historyTitle => 'Verlauf';

  @override
  String get historyEmpty => 'Noch keine Durchgänge gespeichert.';

  @override
  String get historyCompleted => 'Abgeschlossen';

  @override
  String get historyInterrupted => 'Unterbrochen';

  @override
  String historyStatTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Routinen abgeschlossen',
      one: 'Routine abgeschlossen',
    );
    return '$_temp0';
  }

  @override
  String get historyStatWeek => 'in den letzten 7 Tagen';

  @override
  String get historyStatTime => 'mit Routinen verbracht';

  @override
  String get badgesTitle => 'Abzeichen';

  @override
  String badgesSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Routinen abgeschlossen.',
      one: '1 Routine abgeschlossen.',
      zero: 'Noch keine Routine abgeschlossen.',
    );
    return '$_temp0';
  }

  @override
  String badgeLockedHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nach $count abgeschlossenen Routinen.',
      one: 'Nach 1 abgeschlossenen Routine.',
    );
    return '$_temp0';
  }

  @override
  String badgeDescription(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Routinen abgeschlossen.',
      one: 'Eine Routine abgeschlossen.',
    );
    return '$_temp0';
  }

  @override
  String badgeTitleGeneric(int count) {
    return '$count Routinen';
  }

  @override
  String get badgeTitle1 => 'Der erste Durchgang';

  @override
  String get badgeTitle3 => 'Eine Gewohnheit entsteht';

  @override
  String get badgeTitle7 => 'Eine Woche Routinen';

  @override
  String get badgeTitle15 => 'Es wird selbstverständlich';

  @override
  String get badgeTitle30 => 'Ein Monat Routinen';

  @override
  String get badgeTitle60 => 'Fest verankert';

  @override
  String get badgeTitle100 => 'Hundert Routinen';

  @override
  String get badgeTitle150 => 'Hundertfünfzig Routinen';

  @override
  String get badgeTitle200 => 'Zweihundert Routinen';

  @override
  String get badgeTitle300 => 'Dreihundert Routinen';

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get settingsSectionAppearance => 'Darstellung';

  @override
  String get settingsTheme => 'Design';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get settingsThemeLight => 'Hell';

  @override
  String get settingsThemeDark => 'Dunkel';

  @override
  String get settingsLanguage => 'Sprache';

  @override
  String get settingsLanguageSystem => 'System';

  @override
  String get settingsSectionHome => 'Startseite';

  @override
  String get settingsShowSuggestion => 'Eine Routine vorschlagen';

  @override
  String get settingsShowSuggestionHint =>
      'Eine Karte „Jetzt“ oben auf der Startseite, passend zur Uhrzeit und zu deinen Gewohnheiten.';

  @override
  String get settingsSectionPlayer => 'Während einer Routine';

  @override
  String get settingsKeepScreenOn => 'Bildschirm anlassen';

  @override
  String get settingsKeepScreenOnHint =>
      'Der Bildschirm bleibt an, solange eine Routine angezeigt wird.';

  @override
  String get settingsShowRemainingTime => 'Restzeit anzeigen';

  @override
  String get settingsShowRemainingTimeHint =>
      'Wenn ausgeschaltet, zeigt nur der Ring die Zeit an, ohne Zahlen.';

  @override
  String get settingsSound => 'Ton';

  @override
  String get settingsSoundHint => 'Ein sanfter Klang am Ende eines Timers.';

  @override
  String get settingsHaptics => 'Vibration';

  @override
  String get settingsTimerAlert => 'Timer-Ende, Bildschirm aus';

  @override
  String get settingsTimerAlertHint =>
      'Eine Benachrichtigung, wenn ein Timer endet, während die App nicht auf dem Bildschirm ist.';

  @override
  String get settingsTimerAlertMissing =>
      'Android erlaubt es im Moment nicht. Schalte diese Einstellung aus und wieder ein, um es noch einmal zu versuchen.';

  @override
  String get settingsSpeakSteps => 'Schritte vorlesen';

  @override
  String get settingsSpeakStepsHint =>
      'Mit der Stimme des Geräts, ohne Internetverbindung.';

  @override
  String get settingsSpeakStepsUnavailable =>
      'Für diese Sprache ist keine Offline-Stimme installiert. Du kannst in den Android-Einstellungen unter „Text-in-Sprache-Ausgabe“ eine hinzufügen.';

  @override
  String get settingsCelebrations => 'Konfetti';

  @override
  String get settingsCelebrationsHint => 'Nur wenn du ein Abzeichen erhältst.';

  @override
  String get settingsSectionReminders => 'Erinnerungen';

  @override
  String get settingsNotifications => 'Benachrichtigungen';

  @override
  String get settingsNotificationsChecking => 'Wird geprüft …';

  @override
  String get settingsNotificationsAllowed => 'Erlaubt';

  @override
  String get settingsNotificationsBlocked =>
      'Nicht erlaubt: Erinnerungen können nicht angezeigt werden.';

  @override
  String get settingsNotificationsAllow => 'Erlauben';

  @override
  String get settingsNotificationsDenied =>
      'Benachrichtigungen bleiben ausgeschaltet. Du kannst sie in den Android-Einstellungen der App erlauben.';

  @override
  String get settingsRemindersHint =>
      'Jede Erinnerung wird in ihrer Routine eingestellt. Sie kommt pünktlich, wenn Wecker erlaubt sind; sonst kann Android sie verschieben, manchmal um fast eine Stunde.';

  @override
  String get settingsSectionBackup => 'Sicherung';

  @override
  String get settingsBackupSave => 'Sicherung speichern';

  @override
  String get settingsBackupSaveHint =>
      'Eine Datei mit deinen Routinen, Fotos, deinem Verlauf und deinen Abzeichen. Du bestimmst, wo sie aufbewahrt wird.';

  @override
  String get settingsBackupRestore => 'Sicherung wiederherstellen';

  @override
  String get settingsBackupRestoreHint =>
      'Ersetzt den Inhalt der App durch den Inhalt der Datei.';

  @override
  String get backupSaved => 'Sicherung gespeichert.';

  @override
  String get backupSaveFailed =>
      'Die Sicherung konnte nicht gespeichert werden.';

  @override
  String get backupConfirmTitle => 'Durch diese Sicherung ersetzen?';

  @override
  String backupConfirmBody(String date, String routines, String runs) {
    return 'Sicherung vom $date: $routines, $runs. Alles, was gerade in der App ist, wird ersetzt.';
  }

  @override
  String backupRoutineCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Routinen',
      one: '1 Routine',
      zero: 'keine Routinen',
    );
    return '$_temp0';
  }

  @override
  String backupRunCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Durchgänge',
      one: '1 Durchgang',
      zero: 'keine Durchgänge',
    );
    return '$_temp0';
  }

  @override
  String get backupConfirmReplace => 'Ersetzen';

  @override
  String get backupRestored => 'Sicherung wiederhergestellt.';

  @override
  String get backupErrorNotABackup =>
      'Diese Datei ist keine Sicherung dieser App. Es wurde nichts geändert.';

  @override
  String get backupErrorNewer =>
      'Diese Sicherung stammt aus einer neueren Version der App. Aktualisiere die App und versuche es dann noch einmal. Es wurde nichts geändert.';

  @override
  String get backupErrorCorrupted =>
      'Diese Datei ist beschädigt und kann nicht wiederhergestellt werden. Es wurde nichts geändert.';

  @override
  String get backupErrorTooLarge =>
      'Diese Datei ist zu groß für eine Sicherung dieser App. Es wurde nichts geändert.';

  @override
  String get backupRestoreFailed =>
      'Die Sicherung konnte nicht wiederhergestellt werden. Es wurde nichts geändert.';

  @override
  String get settingsSectionAbout => 'Über die App';

  @override
  String get settingsPrivacy => 'Datenschutz';

  @override
  String get settingsPrivacyHint =>
      'Kein Konto, keine Werbung. Deine Routinen bleiben auf diesem Gerät.';

  @override
  String get settingsVersion => 'Version';

  @override
  String get settingsLicenses => 'Open-Source-Lizenzen';
}
