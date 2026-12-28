// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Mes routines';

  @override
  String get commonCancel => 'Annuler';

  @override
  String get commonDelete => 'Supprimer';

  @override
  String get commonEdit => 'Modifier';

  @override
  String get commonSave => 'Enregistrer';

  @override
  String get commonShortVersion => 'Version courte';

  @override
  String stepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count étapes',
      one: '1 étape',
      zero: 'Aucune étape',
    );
    return '$_temp0';
  }

  @override
  String routineTimersTotal(int count, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'minuteurs : $duration',
      one: 'minuteur : $duration',
    );
    return '$_temp0';
  }

  @override
  String get dayToday => 'Aujourd\'hui';

  @override
  String get dayYesterday => 'Hier';

  @override
  String get homeNewRoutine => 'Nouvelle routine';

  @override
  String get homeEmptyTitle => 'Aucune routine pour le moment';

  @override
  String get homeEmptyBody =>
      'Une routine, c\'est une suite d\'étapes affichées une à la fois. Créez la vôtre, ou repartez des exemples.';

  @override
  String get homeEmptyCreate => 'Créer une routine';

  @override
  String get homeEmptyRestoreExamples => 'Remettre les routines d\'exemple';

  @override
  String homePausedTitle(String name) {
    return 'En pause : $name';
  }

  @override
  String get homePausedSubtitle => 'Reprendre exactement où vous en étiez';

  @override
  String get homeResume => 'Reprendre';

  @override
  String get homeRestart => 'Recommencer';

  @override
  String get homeResumeOrRestartTitle => 'Cette routine est en pause';

  @override
  String homeResumeOrRestartBody(String name) {
    return 'Reprendre « $name » où vous en étiez, ou la recommencer depuis le début ?';
  }

  @override
  String get homeDuplicate => 'Dupliquer';

  @override
  String homeDuplicateName(String name) {
    return '$name (copie)';
  }

  @override
  String get homeMoveUp => 'Monter';

  @override
  String get homeMoveDown => 'Descendre';

  @override
  String get homeDeleteTitle => 'Supprimer cette routine ?';

  @override
  String homeDeleteBody(String name) {
    return '« $name » sera définitivement supprimée. L\'historique de ses passages est conservé.';
  }

  @override
  String homeRoutineMenu(String name) {
    return 'Options de « $name »';
  }

  @override
  String get homeNowTitle => 'Maintenant';

  @override
  String get homeNowStart => 'Commencer';

  @override
  String get homeOthersTitle => 'Autres routines';

  @override
  String homeStartShortVersion(String name) {
    return 'Version courte de « $name »';
  }

  @override
  String get editorTitleNew => 'Nouvelle routine';

  @override
  String get editorTitleEdit => 'Modifier la routine';

  @override
  String get editorUseTemplate => 'Partir d\'un modèle';

  @override
  String get editorRoutineIcon => 'Icône de la routine';

  @override
  String get editorNameLabel => 'Nom de la routine';

  @override
  String get editorNameRequired => 'Donnez un nom à la routine';

  @override
  String get editorStepsTitle => 'Étapes';

  @override
  String get editorStepHint => 'Nom de l\'étape';

  @override
  String get editorAddStep => 'Ajouter une étape';

  @override
  String get editorDeleteStep => 'Retirer cette étape';

  @override
  String get editorDragStep => 'Maintenir pour déplacer';

  @override
  String get editorStepIcon => 'Icône de l\'étape';

  @override
  String get editorIconChip => 'Icône';

  @override
  String get editorEssentialChip => 'Essentielle';

  @override
  String get editorEssentialHint =>
      'Les étapes essentielles forment la version courte, pour les jours difficiles.';

  @override
  String get editorPhotoChip => 'Photo';

  @override
  String get editorPhotoTitle => 'Photo de l\'étape';

  @override
  String get editorPhotoHint =>
      'Elle remplace l\'icône et reste sur cet appareil.';

  @override
  String get editorPhotoGallery => 'Choisir une photo';

  @override
  String get editorPhotoCamera => 'Prendre une photo';

  @override
  String get editorPhotoRemove => 'Retirer la photo';

  @override
  String get editorPhotoUnavailable => 'Cette photo n\'a pas pu être utilisée.';

  @override
  String get editorValidationMessage =>
      'Donnez un nom à la routine et au moins une étape.';

  @override
  String get editorDiscardTitle => 'Quitter sans enregistrer ?';

  @override
  String get editorDiscardBody => 'Vos modifications ne seront pas conservées.';

  @override
  String get editorDiscardConfirm => 'Quitter';

  @override
  String get editorDiscardKeepEditing => 'Continuer';

  @override
  String get editorTemplateReplaceTitle => 'Remplacer par le modèle ?';

  @override
  String get editorTemplateReplaceBody =>
      'Le nom et les étapes déjà saisis seront remplacés par ceux du modèle.';

  @override
  String get editorTemplateReplaceConfirm => 'Remplacer';

  @override
  String get editorReminderTitle => 'Rappels';

  @override
  String get editorReminderSwitch => 'Me le rappeler';

  @override
  String get editorReminderHint =>
      'Une notification discrète, à l\'heure choisie.';

  @override
  String get editorReminderTime => 'Heure';

  @override
  String get editorReminderAdd => 'Ajouter un rappel';

  @override
  String get editorReminderRemove => 'Retirer ce rappel';

  @override
  String get editorReminderNoDays =>
      'Aucun jour choisi : le rappel ne sera pas programmé.';

  @override
  String get editorReminderDenied =>
      'Les notifications sont désactivées pour cette appli. Le rappel est enregistré, mais ne s\'affichera qu\'une fois les notifications autorisées dans les réglages.';

  @override
  String get templatesTitle => 'Modèles';

  @override
  String get templatesHint => 'Un point de départ, à adapter librement.';

  @override
  String get durationPickerTitle => 'Durée de l\'étape';

  @override
  String get durationPickerConfirm => 'Valider';

  @override
  String get durationNoLimit => 'Pas de limite';

  @override
  String get iconPickerTitle => 'Choisir une icône';

  @override
  String iconPickerItem(int number) {
    return 'Icône $number';
  }

  @override
  String get reminderEveryDay => 'tous les jours';

  @override
  String get reminderWeekdays => 'en semaine';

  @override
  String get reminderWeekends => 'le week-end';

  @override
  String get reminderNotificationBody => 'C\'est le moment, quand vous voulez.';

  @override
  String get reminderChannelName => 'Rappels de routines';

  @override
  String get reminderChannelDescription =>
      'Notification à l\'heure choisie pour une routine.';

  @override
  String get reminderActionStart => 'Commencer';

  @override
  String get reminderActionSnooze => 'Dans 10 min';

  @override
  String timerAlertBody(String step) {
    return 'Étape en cours : $step';
  }

  @override
  String get timerAlertChannelName => 'Fin de minuteur';

  @override
  String get timerAlertChannelDescription =>
      'Prévient quand un minuteur se termine alors que l\'appli n\'est pas à l\'écran.';

  @override
  String playerStepOf(int current, int total) {
    return 'Étape $current sur $total';
  }

  @override
  String get playerNext => 'Étape suivante';

  @override
  String get playerFinish => 'Terminer';

  @override
  String get playerPrevious => 'Étape précédente';

  @override
  String get playerPause => 'Pause';

  @override
  String get playerFinishLater => 'Terminer plus tard';

  @override
  String get playerTimerDone => 'Minuteur terminé';

  @override
  String get playerAddMinute => '+ 1 min';

  @override
  String get playerSwitchToShort => 'Passer à la version courte';

  @override
  String get timerAlertOfferTitle => 'Vous prévenir la prochaine fois ?';

  @override
  String get timerAlertOfferBody =>
      'Le minuteur s\'est terminé pendant que l\'appli n\'était pas à l\'écran. Une notification peut vous prévenir, même écran éteint. Android vous demandera peut-être de l\'autoriser.';

  @override
  String get timerAlertOfferDecline => 'Non merci';

  @override
  String get timerAlertOfferAccept => 'Activer';

  @override
  String get timerAlertDenied =>
      'Android ne l\'a pas autorisé : rien ne change. Vous pourrez réessayer dans les réglages.';

  @override
  String get playerNoSteps => 'Cette routine n\'a pas encore d\'étape.';

  @override
  String get playerDoneTitle => 'Routine terminée';

  @override
  String playerDoneBody(String name) {
    return '« $name » est terminée.';
  }

  @override
  String playerDoneDuration(String duration) {
    return 'En $duration';
  }

  @override
  String get playerDoneButton => 'Revenir à mes routines';

  @override
  String get playerBadgeUnlocked => 'Nouveau badge';

  @override
  String get historyTitle => 'Historique';

  @override
  String get historyEmpty => 'Aucun passage enregistré pour le moment.';

  @override
  String get historyCompleted => 'Complétée';

  @override
  String get historyInterrupted => 'Interrompue';

  @override
  String historyStatTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'routines complétées',
      one: 'routine complétée',
      zero: 'routine complétée',
    );
    return '$_temp0';
  }

  @override
  String get historyStatWeek => 'ces 7 derniers jours';

  @override
  String get historyStatTime => 'passées en routine';

  @override
  String get badgesTitle => 'Badges';

  @override
  String badgesSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count routines complétées.',
      one: '1 routine complétée.',
      zero: 'Aucune routine complétée pour l\'instant.',
    );
    return '$_temp0';
  }

  @override
  String badgeLockedHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Après $count routines complétées.',
      one: 'Après 1 routine complétée.',
    );
    return '$_temp0';
  }

  @override
  String badgeDescription(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count routines complétées.',
      one: 'Une routine complétée.',
    );
    return '$_temp0';
  }

  @override
  String badgeTitleGeneric(int count) {
    return '$count routines';
  }

  @override
  String get badgeTitle1 => 'Premier passage';

  @override
  String get badgeTitle3 => 'Habitude qui prend';

  @override
  String get badgeTitle7 => 'Une semaine de routines';

  @override
  String get badgeTitle15 => 'Ça devient naturel';

  @override
  String get badgeTitle30 => 'Un mois de routines';

  @override
  String get badgeTitle60 => 'Solidement installé';

  @override
  String get badgeTitle100 => 'Cent routines';

  @override
  String get badgeTitle150 => 'Cent cinquante routines';

  @override
  String get badgeTitle200 => 'Deux cents routines';

  @override
  String get badgeTitle300 => 'Trois cents routines';

  @override
  String get settingsTitle => 'Réglages';

  @override
  String get settingsSectionAppearance => 'Apparence';

  @override
  String get settingsTheme => 'Thème';

  @override
  String get settingsThemeSystem => 'Système';

  @override
  String get settingsThemeLight => 'Clair';

  @override
  String get settingsThemeDark => 'Sombre';

  @override
  String get settingsLanguage => 'Langue';

  @override
  String get settingsLanguageSystem => 'Système';

  @override
  String get settingsSectionHome => 'Accueil';

  @override
  String get settingsShowSuggestion => 'Proposer une routine';

  @override
  String get settingsShowSuggestionHint =>
      'Une carte « Maintenant » en haut de l\'accueil, selon l\'heure et vos habitudes.';

  @override
  String get settingsSectionPlayer => 'Pendant une routine';

  @override
  String get settingsKeepScreenOn => 'Garder l\'écran allumé';

  @override
  String get settingsKeepScreenOnHint =>
      'L\'écran ne se met pas en veille tant qu\'une routine est affichée.';

  @override
  String get settingsShowRemainingTime => 'Afficher le temps restant';

  @override
  String get settingsShowRemainingTimeHint =>
      'Désactivé, seul l\'anneau indique le temps, sans chiffres.';

  @override
  String get settingsSound => 'Son';

  @override
  String get settingsSoundHint => 'Un carillon doux à la fin d\'un minuteur.';

  @override
  String get settingsHaptics => 'Vibrations';

  @override
  String get settingsTimerAlert => 'Fin de minuteur, écran éteint';

  @override
  String get settingsTimerAlertHint =>
      'Une notification si un minuteur se termine quand l\'appli n\'est pas à l\'écran.';

  @override
  String get settingsTimerAlertMissing =>
      'Android ne l\'autorise pas pour l\'instant. Désactivez puis réactivez ce réglage pour réessayer.';

  @override
  String get settingsSpeakSteps => 'Lire les étapes à voix haute';

  @override
  String get settingsSpeakStepsHint =>
      'Avec la voix de l\'appareil, sans connexion.';

  @override
  String get settingsSpeakStepsUnavailable =>
      'Aucune voix hors ligne n\'est installée pour cette langue. Vous pouvez en ajouter une dans les réglages Android, sous « Synthèse vocale ».';

  @override
  String get settingsCelebrations => 'Confettis';

  @override
  String get settingsCelebrationsHint => 'Uniquement au déblocage d\'un badge.';

  @override
  String get settingsSectionReminders => 'Rappels';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsNotificationsChecking => 'Vérification…';

  @override
  String get settingsNotificationsAllowed => 'Autorisées';

  @override
  String get settingsNotificationsBlocked =>
      'Non autorisées : les rappels ne peuvent pas s\'afficher.';

  @override
  String get settingsNotificationsAllow => 'Autoriser';

  @override
  String get settingsNotificationsDenied =>
      'Les notifications restent désactivées. Vous pouvez les autoriser dans les réglages Android de l\'appli.';

  @override
  String get settingsRemindersHint =>
      'Chaque rappel se règle dans la routine concernée. Il arrive à l\'heure si les alarmes sont autorisées ; sinon, Android peut le décaler, parfois de près d\'une heure.';

  @override
  String get settingsSectionBackup => 'Sauvegarde';

  @override
  String get settingsBackupSave => 'Enregistrer une sauvegarde';

  @override
  String get settingsBackupSaveHint =>
      'Un fichier avec vos routines, photos, historique et badges. Vous choisissez où le garder.';

  @override
  String get settingsBackupRestore => 'Restaurer une sauvegarde';

  @override
  String get settingsBackupRestoreHint =>
      'Remplace le contenu de l\'appli par celui du fichier.';

  @override
  String get backupSaved => 'Sauvegarde enregistrée.';

  @override
  String get backupSaveFailed => 'La sauvegarde n\'a pas pu être enregistrée.';

  @override
  String get backupConfirmTitle => 'Remplacer par cette sauvegarde ?';

  @override
  String backupConfirmBody(String date, String routines, String runs) {
    return 'Sauvegarde du $date : $routines, $runs. Tout ce qui est dans l\'appli en ce moment sera remplacé.';
  }

  @override
  String backupRoutineCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count routines',
      one: '1 routine',
      zero: 'aucune routine',
    );
    return '$_temp0';
  }

  @override
  String backupRunCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count passages',
      one: '1 passage',
      zero: 'aucun passage',
    );
    return '$_temp0';
  }

  @override
  String get backupConfirmReplace => 'Remplacer';

  @override
  String get backupRestored => 'Sauvegarde restaurée.';

  @override
  String get backupErrorNotABackup =>
      'Ce fichier n\'est pas une sauvegarde de cette appli. Rien n\'a changé.';

  @override
  String get backupErrorNewer =>
      'Cette sauvegarde vient d\'une version plus récente de l\'appli. Mettez l\'appli à jour, puis réessayez. Rien n\'a changé.';

  @override
  String get backupErrorCorrupted =>
      'Ce fichier est abîmé et ne peut pas être restauré. Rien n\'a changé.';

  @override
  String get backupErrorTooLarge =>
      'Ce fichier est trop gros pour être une sauvegarde de cette appli. Rien n\'a changé.';

  @override
  String get backupRestoreFailed =>
      'La restauration n\'a pas abouti. Rien n\'a changé.';

  @override
  String get settingsSectionAbout => 'À propos';

  @override
  String get settingsPrivacy => 'Confidentialité';

  @override
  String get settingsPrivacyHint =>
      'Aucun compte, aucune publicité. Vos routines restent sur cet appareil.';

  @override
  String get settingsVersion => 'Version';

  @override
  String get settingsLicenses => 'Licences open source';
}
