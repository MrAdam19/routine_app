// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appTitle => 'Le mie routine';

  @override
  String get commonCancel => 'Annulla';

  @override
  String get commonDelete => 'Elimina';

  @override
  String get commonEdit => 'Modifica';

  @override
  String get commonSave => 'Salva';

  @override
  String get commonShortVersion => 'Versione breve';

  @override
  String stepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count passaggi',
      one: '1 passaggio',
      zero: 'Nessun passaggio',
    );
    return '$_temp0';
  }

  @override
  String routineTimersTotal(int count, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'timer: $duration',
      one: 'timer: $duration',
    );
    return '$_temp0';
  }

  @override
  String get dayToday => 'Oggi';

  @override
  String get dayYesterday => 'Ieri';

  @override
  String get homeNewRoutine => 'Nuova routine';

  @override
  String get homeEmptyTitle => 'Ancora nessuna routine';

  @override
  String get homeEmptyBody =>
      'Una routine è una serie di passaggi mostrati uno alla volta. Crea la tua o riparti dagli esempi.';

  @override
  String get homeEmptyCreate => 'Crea una routine';

  @override
  String get homeEmptyRestoreExamples => 'Ripristina le routine di esempio';

  @override
  String homePausedTitle(String name) {
    return 'In pausa: $name';
  }

  @override
  String get homePausedSubtitle => 'Riprendi esattamente da dove eri';

  @override
  String get homeResume => 'Riprendi';

  @override
  String get homeRestart => 'Ricomincia';

  @override
  String get homeResumeOrRestartTitle => 'Questa routine è in pausa';

  @override
  String homeResumeOrRestartBody(String name) {
    return 'Vuoi riprendere «$name» da dove eri o ricominciarla dall\'inizio?';
  }

  @override
  String get homeDuplicate => 'Duplica';

  @override
  String homeDuplicateName(String name) {
    return '$name (copia)';
  }

  @override
  String get homeMoveUp => 'Sposta su';

  @override
  String get homeMoveDown => 'Sposta giù';

  @override
  String get homeDeleteTitle => 'Eliminare questa routine?';

  @override
  String homeDeleteBody(String name) {
    return '«$name» verrà eliminata definitivamente. La cronologia delle sue sessioni viene conservata.';
  }

  @override
  String homeRoutineMenu(String name) {
    return 'Opzioni di «$name»';
  }

  @override
  String get homeNowTitle => 'Adesso';

  @override
  String get homeNowStart => 'Inizia';

  @override
  String get homeOthersTitle => 'Altre routine';

  @override
  String homeStartShortVersion(String name) {
    return 'Versione breve di «$name»';
  }

  @override
  String get editorTitleNew => 'Nuova routine';

  @override
  String get editorTitleEdit => 'Modifica la routine';

  @override
  String get editorUseTemplate => 'Parti da un modello';

  @override
  String get editorRoutineIcon => 'Icona della routine';

  @override
  String get editorNameLabel => 'Nome della routine';

  @override
  String get editorNameRequired => 'Dai un nome alla routine';

  @override
  String get editorStepsTitle => 'Passaggi';

  @override
  String get editorStepHint => 'Nome del passaggio';

  @override
  String get editorAddStep => 'Aggiungi un passaggio';

  @override
  String get editorDeleteStep => 'Rimuovi questo passaggio';

  @override
  String get editorDragStep => 'Tieni premuto per spostare';

  @override
  String get editorStepIcon => 'Icona del passaggio';

  @override
  String get editorIconChip => 'Icona';

  @override
  String get editorEssentialChip => 'Essenziale';

  @override
  String get editorEssentialHint =>
      'I passaggi essenziali formano la versione breve, per i giorni difficili.';

  @override
  String get editorPhotoChip => 'Foto';

  @override
  String get editorPhotoTitle => 'Foto del passaggio';

  @override
  String get editorPhotoHint =>
      'Sostituisce l\'icona e resta su questo dispositivo.';

  @override
  String get editorPhotoGallery => 'Scegli una foto';

  @override
  String get editorPhotoCamera => 'Scatta una foto';

  @override
  String get editorPhotoRemove => 'Rimuovi la foto';

  @override
  String get editorPhotoUnavailable =>
      'Non è stato possibile usare questa foto.';

  @override
  String get editorValidationMessage =>
      'Dai un nome alla routine e almeno un passaggio.';

  @override
  String get editorDiscardTitle => 'Uscire senza salvare?';

  @override
  String get editorDiscardBody => 'Le modifiche non verranno conservate.';

  @override
  String get editorDiscardConfirm => 'Esci';

  @override
  String get editorDiscardKeepEditing => 'Continua a modificare';

  @override
  String get editorTemplateReplaceTitle => 'Sostituire con il modello?';

  @override
  String get editorTemplateReplaceBody =>
      'Il nome e i passaggi già inseriti verranno sostituiti da quelli del modello.';

  @override
  String get editorTemplateReplaceConfirm => 'Sostituisci';

  @override
  String get editorReminderTitle => 'Promemoria';

  @override
  String get editorReminderSwitch => 'Ricordamelo';

  @override
  String get editorReminderHint => 'Una notifica discreta, all\'ora scelta.';

  @override
  String get editorReminderTime => 'Ora';

  @override
  String get editorReminderAdd => 'Aggiungi un promemoria';

  @override
  String get editorReminderRemove => 'Rimuovi questo promemoria';

  @override
  String get editorReminderNoDays =>
      'Nessun giorno scelto: il promemoria non verrà programmato.';

  @override
  String get editorReminderDenied =>
      'Le notifiche sono disattivate per questa app. Il promemoria è salvato, ma comparirà solo quando consentirai le notifiche nelle impostazioni.';

  @override
  String get templatesTitle => 'Modelli';

  @override
  String get templatesHint => 'Un punto di partenza, da adattare liberamente.';

  @override
  String get durationPickerTitle => 'Durata del passaggio';

  @override
  String get durationPickerConfirm => 'Conferma';

  @override
  String get durationNoLimit => 'Nessun limite';

  @override
  String get iconPickerTitle => 'Scegli un\'icona';

  @override
  String iconPickerItem(int number) {
    return 'Icona $number';
  }

  @override
  String get reminderEveryDay => 'tutti i giorni';

  @override
  String get reminderWeekdays => 'dal lunedì al venerdì';

  @override
  String get reminderWeekends => 'nel fine settimana';

  @override
  String get reminderNotificationBody => 'È il momento, quando vuoi.';

  @override
  String get reminderChannelName => 'Promemoria delle routine';

  @override
  String get reminderChannelDescription =>
      'Notifica all\'ora scelta per una routine.';

  @override
  String get reminderActionStart => 'Inizia';

  @override
  String get reminderActionSnooze => 'Tra 10 min';

  @override
  String timerAlertBody(String step) {
    return 'Passaggio in corso: $step';
  }

  @override
  String get timerAlertChannelName => 'Fine del timer';

  @override
  String get timerAlertChannelDescription =>
      'Avvisa quando un timer finisce mentre l\'app non è sullo schermo.';

  @override
  String playerStepOf(int current, int total) {
    return 'Passaggio $current di $total';
  }

  @override
  String get playerNext => 'Avanti';

  @override
  String get playerFinish => 'Termina';

  @override
  String get playerPrevious => 'Passaggio precedente';

  @override
  String get playerPause => 'Pausa';

  @override
  String get playerFinishLater => 'Finisci in un altro momento';

  @override
  String get playerTimerDone => 'Timer terminato';

  @override
  String get playerAddMinute => '+ 1 min';

  @override
  String get playerSwitchToShort => 'Passa alla versione breve';

  @override
  String get timerAlertOfferTitle => 'Vuoi un avviso la prossima volta?';

  @override
  String get timerAlertOfferBody =>
      'Il timer è finito mentre l\'app non era sullo schermo. Una notifica può avvisarti, anche a schermo spento. Android potrebbe chiederti di autorizzarla.';

  @override
  String get timerAlertOfferDecline => 'No, grazie';

  @override
  String get timerAlertOfferAccept => 'Attiva';

  @override
  String get timerAlertDenied =>
      'Android non l\'ha autorizzato: non cambia nulla. Puoi riprovare nelle impostazioni.';

  @override
  String get playerNoSteps => 'Questa routine non ha ancora passaggi.';

  @override
  String get playerDoneTitle => 'Routine terminata';

  @override
  String playerDoneBody(String name) {
    return '«$name» è terminata.';
  }

  @override
  String playerDoneDuration(String duration) {
    return 'In $duration';
  }

  @override
  String get playerDoneButton => 'Torna alle mie routine';

  @override
  String get playerBadgeUnlocked => 'Nuovo badge';

  @override
  String get historyTitle => 'Cronologia';

  @override
  String get historyEmpty => 'Ancora nessuna sessione registrata.';

  @override
  String get historyCompleted => 'Completata';

  @override
  String get historyInterrupted => 'Interrotta';

  @override
  String historyStatTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'routine completate',
      one: 'routine completata',
    );
    return '$_temp0';
  }

  @override
  String get historyStatWeek => 'negli ultimi 7 giorni';

  @override
  String get historyStatTime => 'di tempo nelle routine';

  @override
  String get badgesTitle => 'Badge';

  @override
  String badgesSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count routine completate.',
      one: '1 routine completata.',
      zero: 'Ancora nessuna routine completata.',
    );
    return '$_temp0';
  }

  @override
  String badgeLockedHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dopo $count routine completate.',
      one: 'Dopo 1 routine completata.',
    );
    return '$_temp0';
  }

  @override
  String badgeDescription(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count routine completate.',
      one: 'Una routine completata.',
    );
    return '$_temp0';
  }

  @override
  String badgeTitleGeneric(int count) {
    return '$count routine';
  }

  @override
  String get badgeTitle1 => 'La prima volta';

  @override
  String get badgeTitle3 => 'Un\'abitudine che nasce';

  @override
  String get badgeTitle7 => 'Una settimana di routine';

  @override
  String get badgeTitle15 => 'Diventa naturale';

  @override
  String get badgeTitle30 => 'Un mese di routine';

  @override
  String get badgeTitle60 => 'Ben consolidata';

  @override
  String get badgeTitle100 => 'Cento routine';

  @override
  String get badgeTitle150 => 'Centocinquanta routine';

  @override
  String get badgeTitle200 => 'Duecento routine';

  @override
  String get badgeTitle300 => 'Trecento routine';

  @override
  String get settingsTitle => 'Impostazioni';

  @override
  String get settingsSectionAppearance => 'Aspetto';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get settingsThemeSystem => 'Sistema';

  @override
  String get settingsThemeLight => 'Chiaro';

  @override
  String get settingsThemeDark => 'Scuro';

  @override
  String get settingsLanguage => 'Lingua';

  @override
  String get settingsLanguageSystem => 'Sistema';

  @override
  String get settingsSectionHome => 'Schermata iniziale';

  @override
  String get settingsShowSuggestion => 'Proponi una routine';

  @override
  String get settingsShowSuggestionHint =>
      'Una scheda «Adesso» in cima alla schermata iniziale, in base all\'ora e alle tue abitudini.';

  @override
  String get settingsSectionPlayer => 'Durante una routine';

  @override
  String get settingsKeepScreenOn => 'Tieni lo schermo acceso';

  @override
  String get settingsKeepScreenOnHint =>
      'Lo schermo non si spegne mentre è visualizzata una routine.';

  @override
  String get settingsShowRemainingTime => 'Mostra il tempo rimanente';

  @override
  String get settingsShowRemainingTimeHint =>
      'Se disattivato, solo l\'anello indica il tempo, senza numeri.';

  @override
  String get settingsSound => 'Suono';

  @override
  String get settingsSoundHint => 'Un suono delicato alla fine di un timer.';

  @override
  String get settingsHaptics => 'Vibrazione';

  @override
  String get settingsTimerAlert => 'Fine del timer, schermo spento';

  @override
  String get settingsTimerAlertHint =>
      'Una notifica se un timer finisce quando l\'app non è sullo schermo.';

  @override
  String get settingsTimerAlertMissing =>
      'Per ora Android non lo consente. Disattiva e riattiva questa impostazione per riprovare.';

  @override
  String get settingsSpeakSteps => 'Leggi i passaggi ad alta voce';

  @override
  String get settingsSpeakStepsHint =>
      'Con la voce del dispositivo, senza connessione.';

  @override
  String get settingsSpeakStepsUnavailable =>
      'Nessuna voce offline è installata per questa lingua. Puoi aggiungerne una nelle impostazioni di Android, in «Sintesi vocale».';

  @override
  String get settingsCelebrations => 'Coriandoli';

  @override
  String get settingsCelebrationsHint => 'Solo quando ottieni un badge.';

  @override
  String get settingsSectionReminders => 'Promemoria';

  @override
  String get settingsNotifications => 'Notifiche';

  @override
  String get settingsNotificationsChecking => 'Verifica in corso…';

  @override
  String get settingsNotificationsAllowed => 'Consentite';

  @override
  String get settingsNotificationsBlocked =>
      'Non consentite: i promemoria non possono essere mostrati.';

  @override
  String get settingsNotificationsAllow => 'Consenti';

  @override
  String get settingsNotificationsDenied =>
      'Le notifiche restano disattivate. Puoi consentirle nelle impostazioni Android dell\'app.';

  @override
  String get settingsRemindersHint =>
      'Ogni promemoria si imposta nella sua routine. Arriva puntuale se le sveglie sono consentite; altrimenti Android può spostarlo, a volte di quasi un\'ora.';

  @override
  String get settingsSectionBackup => 'Backup';

  @override
  String get settingsBackupSave => 'Salva un backup';

  @override
  String get settingsBackupSaveHint =>
      'Un file con le tue routine, le foto, la cronologia e i badge. Scegli tu dove conservarlo.';

  @override
  String get settingsBackupRestore => 'Ripristina un backup';

  @override
  String get settingsBackupRestoreHint =>
      'Sostituisce il contenuto dell\'app con quello del file.';

  @override
  String get backupSaved => 'Backup salvato.';

  @override
  String get backupSaveFailed => 'Non è stato possibile salvare il backup.';

  @override
  String get backupConfirmTitle => 'Sostituire con questo backup?';

  @override
  String backupConfirmBody(String date, String routines, String runs) {
    return 'Backup del $date: $routines, $runs. Tutto ciò che si trova ora nell\'app verrà sostituito.';
  }

  @override
  String backupRoutineCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count routine',
      one: '1 routine',
      zero: 'nessuna routine',
    );
    return '$_temp0';
  }

  @override
  String backupRunCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessioni',
      one: '1 sessione',
      zero: 'nessuna sessione',
    );
    return '$_temp0';
  }

  @override
  String get backupConfirmReplace => 'Sostituisci';

  @override
  String get backupRestored => 'Backup ripristinato.';

  @override
  String get backupErrorNotABackup =>
      'Questo file non è un backup di questa app. Non è cambiato nulla.';

  @override
  String get backupErrorNewer =>
      'Questo backup proviene da una versione più recente dell\'app. Aggiorna l\'app, poi riprova. Non è cambiato nulla.';

  @override
  String get backupErrorCorrupted =>
      'Questo file è danneggiato e non può essere ripristinato. Non è cambiato nulla.';

  @override
  String get backupErrorTooLarge =>
      'Questo file è troppo grande per essere un backup di questa app. Non è cambiato nulla.';

  @override
  String get backupRestoreFailed =>
      'Non è stato possibile ripristinare il backup. Non è cambiato nulla.';

  @override
  String get settingsSectionAbout => 'Informazioni';

  @override
  String get settingsPrivacy => 'Privacy';

  @override
  String get settingsPrivacyHint =>
      'Nessun account, nessuna pubblicità. Le tue routine restano su questo dispositivo.';

  @override
  String get settingsVersion => 'Versione';

  @override
  String get settingsLicenses => 'Licenze open source';
}
