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
  String get editorReminderTitle => 'Rappel';

  @override
  String get editorReminderSwitch => 'Me le rappeler';

  @override
  String get editorReminderHint =>
      'Une notification discrète, à l\'heure choisie.';

  @override
  String get editorReminderTime => 'Heure';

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
      'Chaque rappel se règle dans la routine concernée. Un rappel peut arriver avec quelques minutes d\'écart.';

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
