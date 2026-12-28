import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';
import 'app_localizations_nl.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('it'),
    Locale('nl'),
    Locale('pt')
  ];

  /// No description provided for @appTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mes routines'**
  String get appTitle;

  /// No description provided for @commonCancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get commonCancel;

  /// No description provided for @commonDelete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get commonDelete;

  /// No description provided for @commonEdit.
  ///
  /// In fr, this message translates to:
  /// **'Modifier'**
  String get commonEdit;

  /// No description provided for @commonSave.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get commonSave;

  /// No description provided for @commonShortVersion.
  ///
  /// In fr, this message translates to:
  /// **'Version courte'**
  String get commonShortVersion;

  /// No description provided for @stepCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucune étape} =1{1 étape} other{{count} étapes}}'**
  String stepCount(int count);

  /// Après le nombre d'étapes, quand seules certaines étapes ont un minuteur : somme de ces minuteurs (count = nombre d'étapes minutées). Ne pas présenter comme la durée de la routine.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{minuteur : {duration}} other{minuteurs : {duration}}}'**
  String routineTimersTotal(int count, String duration);

  /// No description provided for @dayToday.
  ///
  /// In fr, this message translates to:
  /// **'Aujourd\'hui'**
  String get dayToday;

  /// No description provided for @dayYesterday.
  ///
  /// In fr, this message translates to:
  /// **'Hier'**
  String get dayYesterday;

  /// No description provided for @homeNewRoutine.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle routine'**
  String get homeNewRoutine;

  /// No description provided for @homeEmptyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucune routine pour le moment'**
  String get homeEmptyTitle;

  /// No description provided for @homeEmptyBody.
  ///
  /// In fr, this message translates to:
  /// **'Une routine, c\'est une suite d\'étapes affichées une à la fois. Créez la vôtre, ou repartez des exemples.'**
  String get homeEmptyBody;

  /// No description provided for @homeEmptyCreate.
  ///
  /// In fr, this message translates to:
  /// **'Créer une routine'**
  String get homeEmptyCreate;

  /// No description provided for @homeEmptyRestoreExamples.
  ///
  /// In fr, this message translates to:
  /// **'Remettre les routines d\'exemple'**
  String get homeEmptyRestoreExamples;

  /// No description provided for @homePausedTitle.
  ///
  /// In fr, this message translates to:
  /// **'En pause : {name}'**
  String homePausedTitle(String name);

  /// No description provided for @homePausedSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Reprendre exactement où vous en étiez'**
  String get homePausedSubtitle;

  /// No description provided for @homeResume.
  ///
  /// In fr, this message translates to:
  /// **'Reprendre'**
  String get homeResume;

  /// No description provided for @homeRestart.
  ///
  /// In fr, this message translates to:
  /// **'Recommencer'**
  String get homeRestart;

  /// No description provided for @homeResumeOrRestartTitle.
  ///
  /// In fr, this message translates to:
  /// **'Cette routine est en pause'**
  String get homeResumeOrRestartTitle;

  /// No description provided for @homeResumeOrRestartBody.
  ///
  /// In fr, this message translates to:
  /// **'Reprendre « {name} » où vous en étiez, ou la recommencer depuis le début ?'**
  String homeResumeOrRestartBody(String name);

  /// No description provided for @homeDuplicate.
  ///
  /// In fr, this message translates to:
  /// **'Dupliquer'**
  String get homeDuplicate;

  /// No description provided for @homeDuplicateName.
  ///
  /// In fr, this message translates to:
  /// **'{name} (copie)'**
  String homeDuplicateName(String name);

  /// No description provided for @homeMoveUp.
  ///
  /// In fr, this message translates to:
  /// **'Monter'**
  String get homeMoveUp;

  /// No description provided for @homeMoveDown.
  ///
  /// In fr, this message translates to:
  /// **'Descendre'**
  String get homeMoveDown;

  /// No description provided for @homeDeleteTitle.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer cette routine ?'**
  String get homeDeleteTitle;

  /// No description provided for @homeDeleteBody.
  ///
  /// In fr, this message translates to:
  /// **'« {name} » sera définitivement supprimée. L\'historique de ses passages est conservé.'**
  String homeDeleteBody(String name);

  /// No description provided for @homeRoutineMenu.
  ///
  /// In fr, this message translates to:
  /// **'Options de « {name} »'**
  String homeRoutineMenu(String name);

  /// No description provided for @homeNowTitle.
  ///
  /// In fr, this message translates to:
  /// **'Maintenant'**
  String get homeNowTitle;

  /// No description provided for @homeNowStart.
  ///
  /// In fr, this message translates to:
  /// **'Commencer'**
  String get homeNowStart;

  /// No description provided for @homeOthersTitle.
  ///
  /// In fr, this message translates to:
  /// **'Autres routines'**
  String get homeOthersTitle;

  /// No description provided for @homeStartShortVersion.
  ///
  /// In fr, this message translates to:
  /// **'Version courte de « {name} »'**
  String homeStartShortVersion(String name);

  /// No description provided for @editorTitleNew.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle routine'**
  String get editorTitleNew;

  /// No description provided for @editorTitleEdit.
  ///
  /// In fr, this message translates to:
  /// **'Modifier la routine'**
  String get editorTitleEdit;

  /// No description provided for @editorUseTemplate.
  ///
  /// In fr, this message translates to:
  /// **'Partir d\'un modèle'**
  String get editorUseTemplate;

  /// No description provided for @editorRoutineIcon.
  ///
  /// In fr, this message translates to:
  /// **'Icône de la routine'**
  String get editorRoutineIcon;

  /// No description provided for @editorNameLabel.
  ///
  /// In fr, this message translates to:
  /// **'Nom de la routine'**
  String get editorNameLabel;

  /// No description provided for @editorNameRequired.
  ///
  /// In fr, this message translates to:
  /// **'Donnez un nom à la routine'**
  String get editorNameRequired;

  /// No description provided for @editorStepsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Étapes'**
  String get editorStepsTitle;

  /// No description provided for @editorStepHint.
  ///
  /// In fr, this message translates to:
  /// **'Nom de l\'étape'**
  String get editorStepHint;

  /// No description provided for @editorAddStep.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une étape'**
  String get editorAddStep;

  /// No description provided for @editorDeleteStep.
  ///
  /// In fr, this message translates to:
  /// **'Retirer cette étape'**
  String get editorDeleteStep;

  /// No description provided for @editorDragStep.
  ///
  /// In fr, this message translates to:
  /// **'Maintenir pour déplacer'**
  String get editorDragStep;

  /// No description provided for @editorStepIcon.
  ///
  /// In fr, this message translates to:
  /// **'Icône de l\'étape'**
  String get editorStepIcon;

  /// No description provided for @editorIconChip.
  ///
  /// In fr, this message translates to:
  /// **'Icône'**
  String get editorIconChip;

  /// No description provided for @editorEssentialChip.
  ///
  /// In fr, this message translates to:
  /// **'Essentielle'**
  String get editorEssentialChip;

  /// No description provided for @editorEssentialHint.
  ///
  /// In fr, this message translates to:
  /// **'Les étapes essentielles forment la version courte, pour les jours difficiles.'**
  String get editorEssentialHint;

  /// No description provided for @editorPhotoChip.
  ///
  /// In fr, this message translates to:
  /// **'Photo'**
  String get editorPhotoChip;

  /// No description provided for @editorPhotoTitle.
  ///
  /// In fr, this message translates to:
  /// **'Photo de l\'étape'**
  String get editorPhotoTitle;

  /// No description provided for @editorPhotoHint.
  ///
  /// In fr, this message translates to:
  /// **'Elle remplace l\'icône et reste sur cet appareil.'**
  String get editorPhotoHint;

  /// No description provided for @editorPhotoGallery.
  ///
  /// In fr, this message translates to:
  /// **'Choisir une photo'**
  String get editorPhotoGallery;

  /// No description provided for @editorPhotoCamera.
  ///
  /// In fr, this message translates to:
  /// **'Prendre une photo'**
  String get editorPhotoCamera;

  /// No description provided for @editorPhotoRemove.
  ///
  /// In fr, this message translates to:
  /// **'Retirer la photo'**
  String get editorPhotoRemove;

  /// No description provided for @editorPhotoUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Cette photo n\'a pas pu être utilisée.'**
  String get editorPhotoUnavailable;

  /// No description provided for @editorValidationMessage.
  ///
  /// In fr, this message translates to:
  /// **'Donnez un nom à la routine et au moins une étape.'**
  String get editorValidationMessage;

  /// No description provided for @editorDiscardTitle.
  ///
  /// In fr, this message translates to:
  /// **'Quitter sans enregistrer ?'**
  String get editorDiscardTitle;

  /// No description provided for @editorDiscardBody.
  ///
  /// In fr, this message translates to:
  /// **'Vos modifications ne seront pas conservées.'**
  String get editorDiscardBody;

  /// No description provided for @editorDiscardConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Quitter'**
  String get editorDiscardConfirm;

  /// No description provided for @editorDiscardKeepEditing.
  ///
  /// In fr, this message translates to:
  /// **'Continuer'**
  String get editorDiscardKeepEditing;

  /// No description provided for @editorTemplateReplaceTitle.
  ///
  /// In fr, this message translates to:
  /// **'Remplacer par le modèle ?'**
  String get editorTemplateReplaceTitle;

  /// No description provided for @editorTemplateReplaceBody.
  ///
  /// In fr, this message translates to:
  /// **'Le nom et les étapes déjà saisis seront remplacés par ceux du modèle.'**
  String get editorTemplateReplaceBody;

  /// No description provided for @editorTemplateReplaceConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Remplacer'**
  String get editorTemplateReplaceConfirm;

  /// No description provided for @editorReminderTitle.
  ///
  /// In fr, this message translates to:
  /// **'Rappels'**
  String get editorReminderTitle;

  /// No description provided for @editorReminderSwitch.
  ///
  /// In fr, this message translates to:
  /// **'Me le rappeler'**
  String get editorReminderSwitch;

  /// No description provided for @editorReminderHint.
  ///
  /// In fr, this message translates to:
  /// **'Une notification discrète, à l\'heure choisie.'**
  String get editorReminderHint;

  /// No description provided for @editorReminderTime.
  ///
  /// In fr, this message translates to:
  /// **'Heure'**
  String get editorReminderTime;

  /// No description provided for @editorReminderAdd.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un rappel'**
  String get editorReminderAdd;

  /// No description provided for @editorReminderRemove.
  ///
  /// In fr, this message translates to:
  /// **'Retirer ce rappel'**
  String get editorReminderRemove;

  /// No description provided for @editorReminderNoDays.
  ///
  /// In fr, this message translates to:
  /// **'Aucun jour choisi : le rappel ne sera pas programmé.'**
  String get editorReminderNoDays;

  /// No description provided for @editorReminderDenied.
  ///
  /// In fr, this message translates to:
  /// **'Les notifications sont désactivées pour cette appli. Le rappel est enregistré, mais ne s\'affichera qu\'une fois les notifications autorisées dans les réglages.'**
  String get editorReminderDenied;

  /// No description provided for @templatesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Modèles'**
  String get templatesTitle;

  /// No description provided for @templatesHint.
  ///
  /// In fr, this message translates to:
  /// **'Un point de départ, à adapter librement.'**
  String get templatesHint;

  /// No description provided for @durationPickerTitle.
  ///
  /// In fr, this message translates to:
  /// **'Durée de l\'étape'**
  String get durationPickerTitle;

  /// No description provided for @durationPickerConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Valider'**
  String get durationPickerConfirm;

  /// No description provided for @durationNoLimit.
  ///
  /// In fr, this message translates to:
  /// **'Pas de limite'**
  String get durationNoLimit;

  /// No description provided for @iconPickerTitle.
  ///
  /// In fr, this message translates to:
  /// **'Choisir une icône'**
  String get iconPickerTitle;

  /// No description provided for @iconPickerItem.
  ///
  /// In fr, this message translates to:
  /// **'Icône {number}'**
  String iconPickerItem(int number);

  /// No description provided for @reminderEveryDay.
  ///
  /// In fr, this message translates to:
  /// **'tous les jours'**
  String get reminderEveryDay;

  /// No description provided for @reminderWeekdays.
  ///
  /// In fr, this message translates to:
  /// **'en semaine'**
  String get reminderWeekdays;

  /// No description provided for @reminderWeekends.
  ///
  /// In fr, this message translates to:
  /// **'le week-end'**
  String get reminderWeekends;

  /// No description provided for @reminderNotificationBody.
  ///
  /// In fr, this message translates to:
  /// **'C\'est le moment, quand vous voulez.'**
  String get reminderNotificationBody;

  /// No description provided for @reminderChannelName.
  ///
  /// In fr, this message translates to:
  /// **'Rappels de routines'**
  String get reminderChannelName;

  /// No description provided for @reminderChannelDescription.
  ///
  /// In fr, this message translates to:
  /// **'Notification à l\'heure choisie pour une routine.'**
  String get reminderChannelDescription;

  /// No description provided for @reminderActionStart.
  ///
  /// In fr, this message translates to:
  /// **'Commencer'**
  String get reminderActionStart;

  /// No description provided for @reminderActionSnooze.
  ///
  /// In fr, this message translates to:
  /// **'Dans 10 min'**
  String get reminderActionSnooze;

  /// No description provided for @timerAlertBody.
  ///
  /// In fr, this message translates to:
  /// **'Étape en cours : {step}'**
  String timerAlertBody(String step);

  /// No description provided for @timerAlertChannelName.
  ///
  /// In fr, this message translates to:
  /// **'Fin de minuteur'**
  String get timerAlertChannelName;

  /// No description provided for @timerAlertChannelDescription.
  ///
  /// In fr, this message translates to:
  /// **'Prévient quand un minuteur se termine alors que l\'appli n\'est pas à l\'écran.'**
  String get timerAlertChannelDescription;

  /// No description provided for @playerStepOf.
  ///
  /// In fr, this message translates to:
  /// **'Étape {current} sur {total}'**
  String playerStepOf(int current, int total);

  /// No description provided for @playerNext.
  ///
  /// In fr, this message translates to:
  /// **'Étape suivante'**
  String get playerNext;

  /// No description provided for @playerFinish.
  ///
  /// In fr, this message translates to:
  /// **'Terminer'**
  String get playerFinish;

  /// No description provided for @playerPrevious.
  ///
  /// In fr, this message translates to:
  /// **'Étape précédente'**
  String get playerPrevious;

  /// No description provided for @playerPause.
  ///
  /// In fr, this message translates to:
  /// **'Pause'**
  String get playerPause;

  /// No description provided for @playerFinishLater.
  ///
  /// In fr, this message translates to:
  /// **'Terminer plus tard'**
  String get playerFinishLater;

  /// No description provided for @playerTimerDone.
  ///
  /// In fr, this message translates to:
  /// **'Minuteur terminé'**
  String get playerTimerDone;

  /// No description provided for @playerAddMinute.
  ///
  /// In fr, this message translates to:
  /// **'+ 1 min'**
  String get playerAddMinute;

  /// No description provided for @playerSwitchToShort.
  ///
  /// In fr, this message translates to:
  /// **'Passer à la version courte'**
  String get playerSwitchToShort;

  /// No description provided for @timerAlertOfferTitle.
  ///
  /// In fr, this message translates to:
  /// **'Vous prévenir la prochaine fois ?'**
  String get timerAlertOfferTitle;

  /// No description provided for @timerAlertOfferBody.
  ///
  /// In fr, this message translates to:
  /// **'Le minuteur s\'est terminé pendant que l\'appli n\'était pas à l\'écran. Une notification peut vous prévenir, même écran éteint. Android vous demandera peut-être de l\'autoriser.'**
  String get timerAlertOfferBody;

  /// No description provided for @timerAlertOfferDecline.
  ///
  /// In fr, this message translates to:
  /// **'Non merci'**
  String get timerAlertOfferDecline;

  /// No description provided for @timerAlertOfferAccept.
  ///
  /// In fr, this message translates to:
  /// **'Activer'**
  String get timerAlertOfferAccept;

  /// No description provided for @timerAlertDenied.
  ///
  /// In fr, this message translates to:
  /// **'Android ne l\'a pas autorisé : rien ne change. Vous pourrez réessayer dans les réglages.'**
  String get timerAlertDenied;

  /// No description provided for @playerNoSteps.
  ///
  /// In fr, this message translates to:
  /// **'Cette routine n\'a pas encore d\'étape.'**
  String get playerNoSteps;

  /// No description provided for @playerDoneTitle.
  ///
  /// In fr, this message translates to:
  /// **'Routine terminée'**
  String get playerDoneTitle;

  /// No description provided for @playerDoneBody.
  ///
  /// In fr, this message translates to:
  /// **'« {name} » est terminée.'**
  String playerDoneBody(String name);

  /// No description provided for @playerDoneDuration.
  ///
  /// In fr, this message translates to:
  /// **'En {duration}'**
  String playerDoneDuration(String duration);

  /// No description provided for @playerDoneButton.
  ///
  /// In fr, this message translates to:
  /// **'Revenir à mes routines'**
  String get playerDoneButton;

  /// No description provided for @playerBadgeUnlocked.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau badge'**
  String get playerBadgeUnlocked;

  /// No description provided for @historyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Historique'**
  String get historyTitle;

  /// No description provided for @historyEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun passage enregistré pour le moment.'**
  String get historyEmpty;

  /// No description provided for @historyCompleted.
  ///
  /// In fr, this message translates to:
  /// **'Complétée'**
  String get historyCompleted;

  /// No description provided for @historyInterrupted.
  ///
  /// In fr, this message translates to:
  /// **'Interrompue'**
  String get historyInterrupted;

  /// No description provided for @historyStatTotal.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{routine complétée} =1{routine complétée} other{routines complétées}}'**
  String historyStatTotal(int count);

  /// No description provided for @historyStatWeek.
  ///
  /// In fr, this message translates to:
  /// **'ces 7 derniers jours'**
  String get historyStatWeek;

  /// No description provided for @historyStatTime.
  ///
  /// In fr, this message translates to:
  /// **'passées en routine'**
  String get historyStatTime;

  /// No description provided for @badgesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Badges'**
  String get badgesTitle;

  /// No description provided for @badgesSummary.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucune routine complétée pour l\'instant.} =1{1 routine complétée.} other{{count} routines complétées.}}'**
  String badgesSummary(int count);

  /// No description provided for @badgeLockedHint.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Après 1 routine complétée.} other{Après {count} routines complétées.}}'**
  String badgeLockedHint(int count);

  /// No description provided for @badgeDescription.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Une routine complétée.} other{{count} routines complétées.}}'**
  String badgeDescription(int count);

  /// No description provided for @badgeTitleGeneric.
  ///
  /// In fr, this message translates to:
  /// **'{count} routines'**
  String badgeTitleGeneric(int count);

  /// No description provided for @badgeTitle1.
  ///
  /// In fr, this message translates to:
  /// **'Premier passage'**
  String get badgeTitle1;

  /// No description provided for @badgeTitle3.
  ///
  /// In fr, this message translates to:
  /// **'Habitude qui prend'**
  String get badgeTitle3;

  /// No description provided for @badgeTitle7.
  ///
  /// In fr, this message translates to:
  /// **'Une semaine de routines'**
  String get badgeTitle7;

  /// No description provided for @badgeTitle15.
  ///
  /// In fr, this message translates to:
  /// **'Ça devient naturel'**
  String get badgeTitle15;

  /// No description provided for @badgeTitle30.
  ///
  /// In fr, this message translates to:
  /// **'Un mois de routines'**
  String get badgeTitle30;

  /// No description provided for @badgeTitle60.
  ///
  /// In fr, this message translates to:
  /// **'Solidement installé'**
  String get badgeTitle60;

  /// No description provided for @badgeTitle100.
  ///
  /// In fr, this message translates to:
  /// **'Cent routines'**
  String get badgeTitle100;

  /// No description provided for @badgeTitle150.
  ///
  /// In fr, this message translates to:
  /// **'Cent cinquante routines'**
  String get badgeTitle150;

  /// No description provided for @badgeTitle200.
  ///
  /// In fr, this message translates to:
  /// **'Deux cents routines'**
  String get badgeTitle200;

  /// No description provided for @badgeTitle300.
  ///
  /// In fr, this message translates to:
  /// **'Trois cents routines'**
  String get badgeTitle300;

  /// No description provided for @settingsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Réglages'**
  String get settingsTitle;

  /// No description provided for @settingsSectionAppearance.
  ///
  /// In fr, this message translates to:
  /// **'Apparence'**
  String get settingsSectionAppearance;

  /// No description provided for @settingsTheme.
  ///
  /// In fr, this message translates to:
  /// **'Thème'**
  String get settingsTheme;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In fr, this message translates to:
  /// **'Système'**
  String get settingsThemeSystem;

  /// No description provided for @settingsThemeLight.
  ///
  /// In fr, this message translates to:
  /// **'Clair'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In fr, this message translates to:
  /// **'Sombre'**
  String get settingsThemeDark;

  /// No description provided for @settingsLanguage.
  ///
  /// In fr, this message translates to:
  /// **'Langue'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageSystem.
  ///
  /// In fr, this message translates to:
  /// **'Système'**
  String get settingsLanguageSystem;

  /// No description provided for @settingsSectionHome.
  ///
  /// In fr, this message translates to:
  /// **'Accueil'**
  String get settingsSectionHome;

  /// No description provided for @settingsShowSuggestion.
  ///
  /// In fr, this message translates to:
  /// **'Proposer une routine'**
  String get settingsShowSuggestion;

  /// No description provided for @settingsShowSuggestionHint.
  ///
  /// In fr, this message translates to:
  /// **'Une carte « Maintenant » en haut de l\'accueil, selon l\'heure et vos habitudes.'**
  String get settingsShowSuggestionHint;

  /// No description provided for @settingsSectionPlayer.
  ///
  /// In fr, this message translates to:
  /// **'Pendant une routine'**
  String get settingsSectionPlayer;

  /// No description provided for @settingsKeepScreenOn.
  ///
  /// In fr, this message translates to:
  /// **'Garder l\'écran allumé'**
  String get settingsKeepScreenOn;

  /// No description provided for @settingsKeepScreenOnHint.
  ///
  /// In fr, this message translates to:
  /// **'L\'écran ne se met pas en veille tant qu\'une routine est affichée.'**
  String get settingsKeepScreenOnHint;

  /// No description provided for @settingsShowRemainingTime.
  ///
  /// In fr, this message translates to:
  /// **'Afficher le temps restant'**
  String get settingsShowRemainingTime;

  /// No description provided for @settingsShowRemainingTimeHint.
  ///
  /// In fr, this message translates to:
  /// **'Désactivé, seul l\'anneau indique le temps, sans chiffres.'**
  String get settingsShowRemainingTimeHint;

  /// No description provided for @settingsSound.
  ///
  /// In fr, this message translates to:
  /// **'Son'**
  String get settingsSound;

  /// No description provided for @settingsSoundHint.
  ///
  /// In fr, this message translates to:
  /// **'Un carillon doux à la fin d\'un minuteur.'**
  String get settingsSoundHint;

  /// No description provided for @settingsHaptics.
  ///
  /// In fr, this message translates to:
  /// **'Vibrations'**
  String get settingsHaptics;

  /// No description provided for @settingsTimerAlert.
  ///
  /// In fr, this message translates to:
  /// **'Fin de minuteur, écran éteint'**
  String get settingsTimerAlert;

  /// No description provided for @settingsTimerAlertHint.
  ///
  /// In fr, this message translates to:
  /// **'Une notification si un minuteur se termine quand l\'appli n\'est pas à l\'écran.'**
  String get settingsTimerAlertHint;

  /// No description provided for @settingsTimerAlertMissing.
  ///
  /// In fr, this message translates to:
  /// **'Android ne l\'autorise pas pour l\'instant. Désactivez puis réactivez ce réglage pour réessayer.'**
  String get settingsTimerAlertMissing;

  /// No description provided for @settingsSpeakSteps.
  ///
  /// In fr, this message translates to:
  /// **'Lire les étapes à voix haute'**
  String get settingsSpeakSteps;

  /// No description provided for @settingsSpeakStepsHint.
  ///
  /// In fr, this message translates to:
  /// **'Avec la voix de l\'appareil, sans connexion.'**
  String get settingsSpeakStepsHint;

  /// No description provided for @settingsSpeakStepsUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Aucune voix hors ligne n\'est installée pour cette langue. Vous pouvez en ajouter une dans les réglages Android, sous « Synthèse vocale ».'**
  String get settingsSpeakStepsUnavailable;

  /// No description provided for @settingsCelebrations.
  ///
  /// In fr, this message translates to:
  /// **'Confettis'**
  String get settingsCelebrations;

  /// No description provided for @settingsCelebrationsHint.
  ///
  /// In fr, this message translates to:
  /// **'Uniquement au déblocage d\'un badge.'**
  String get settingsCelebrationsHint;

  /// No description provided for @settingsSectionReminders.
  ///
  /// In fr, this message translates to:
  /// **'Rappels'**
  String get settingsSectionReminders;

  /// No description provided for @settingsNotifications.
  ///
  /// In fr, this message translates to:
  /// **'Notifications'**
  String get settingsNotifications;

  /// No description provided for @settingsNotificationsChecking.
  ///
  /// In fr, this message translates to:
  /// **'Vérification…'**
  String get settingsNotificationsChecking;

  /// No description provided for @settingsNotificationsAllowed.
  ///
  /// In fr, this message translates to:
  /// **'Autorisées'**
  String get settingsNotificationsAllowed;

  /// No description provided for @settingsNotificationsBlocked.
  ///
  /// In fr, this message translates to:
  /// **'Non autorisées : les rappels ne peuvent pas s\'afficher.'**
  String get settingsNotificationsBlocked;

  /// No description provided for @settingsNotificationsAllow.
  ///
  /// In fr, this message translates to:
  /// **'Autoriser'**
  String get settingsNotificationsAllow;

  /// No description provided for @settingsNotificationsDenied.
  ///
  /// In fr, this message translates to:
  /// **'Les notifications restent désactivées. Vous pouvez les autoriser dans les réglages Android de l\'appli.'**
  String get settingsNotificationsDenied;

  /// No description provided for @settingsRemindersHint.
  ///
  /// In fr, this message translates to:
  /// **'Chaque rappel se règle dans la routine concernée. Il arrive à l\'heure si les alarmes sont autorisées ; sinon, Android peut le décaler, parfois de près d\'une heure.'**
  String get settingsRemindersHint;

  /// No description provided for @settingsSectionBackup.
  ///
  /// In fr, this message translates to:
  /// **'Sauvegarde'**
  String get settingsSectionBackup;

  /// No description provided for @settingsBackupSave.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer une sauvegarde'**
  String get settingsBackupSave;

  /// No description provided for @settingsBackupSaveHint.
  ///
  /// In fr, this message translates to:
  /// **'Un fichier avec vos routines, photos, historique et badges. Vous choisissez où le garder.'**
  String get settingsBackupSaveHint;

  /// No description provided for @settingsBackupRestore.
  ///
  /// In fr, this message translates to:
  /// **'Restaurer une sauvegarde'**
  String get settingsBackupRestore;

  /// No description provided for @settingsBackupRestoreHint.
  ///
  /// In fr, this message translates to:
  /// **'Remplace le contenu de l\'appli par celui du fichier.'**
  String get settingsBackupRestoreHint;

  /// No description provided for @backupSaved.
  ///
  /// In fr, this message translates to:
  /// **'Sauvegarde enregistrée.'**
  String get backupSaved;

  /// No description provided for @backupSaveFailed.
  ///
  /// In fr, this message translates to:
  /// **'La sauvegarde n\'a pas pu être enregistrée.'**
  String get backupSaveFailed;

  /// No description provided for @backupConfirmTitle.
  ///
  /// In fr, this message translates to:
  /// **'Remplacer par cette sauvegarde ?'**
  String get backupConfirmTitle;

  /// No description provided for @backupConfirmBody.
  ///
  /// In fr, this message translates to:
  /// **'Sauvegarde du {date} : {routines}, {runs}. Tout ce qui est dans l\'appli en ce moment sera remplacé.'**
  String backupConfirmBody(String date, String routines, String runs);

  /// No description provided for @backupRoutineCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{aucune routine} =1{1 routine} other{{count} routines}}'**
  String backupRoutineCount(int count);

  /// No description provided for @backupRunCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{aucun passage} =1{1 passage} other{{count} passages}}'**
  String backupRunCount(int count);

  /// No description provided for @backupConfirmReplace.
  ///
  /// In fr, this message translates to:
  /// **'Remplacer'**
  String get backupConfirmReplace;

  /// No description provided for @backupRestored.
  ///
  /// In fr, this message translates to:
  /// **'Sauvegarde restaurée.'**
  String get backupRestored;

  /// No description provided for @backupErrorNotABackup.
  ///
  /// In fr, this message translates to:
  /// **'Ce fichier n\'est pas une sauvegarde de cette appli. Rien n\'a changé.'**
  String get backupErrorNotABackup;

  /// No description provided for @backupErrorNewer.
  ///
  /// In fr, this message translates to:
  /// **'Cette sauvegarde vient d\'une version plus récente de l\'appli. Mettez l\'appli à jour, puis réessayez. Rien n\'a changé.'**
  String get backupErrorNewer;

  /// No description provided for @backupErrorCorrupted.
  ///
  /// In fr, this message translates to:
  /// **'Ce fichier est abîmé et ne peut pas être restauré. Rien n\'a changé.'**
  String get backupErrorCorrupted;

  /// No description provided for @backupErrorTooLarge.
  ///
  /// In fr, this message translates to:
  /// **'Ce fichier est trop gros pour être une sauvegarde de cette appli. Rien n\'a changé.'**
  String get backupErrorTooLarge;

  /// No description provided for @backupRestoreFailed.
  ///
  /// In fr, this message translates to:
  /// **'La restauration n\'a pas abouti. Rien n\'a changé.'**
  String get backupRestoreFailed;

  /// No description provided for @settingsSectionAbout.
  ///
  /// In fr, this message translates to:
  /// **'À propos'**
  String get settingsSectionAbout;

  /// No description provided for @settingsPrivacy.
  ///
  /// In fr, this message translates to:
  /// **'Confidentialité'**
  String get settingsPrivacy;

  /// No description provided for @settingsPrivacyHint.
  ///
  /// In fr, this message translates to:
  /// **'Aucun compte, aucune publicité. Vos routines restent sur cet appareil.'**
  String get settingsPrivacyHint;

  /// No description provided for @settingsVersion.
  ///
  /// In fr, this message translates to:
  /// **'Version'**
  String get settingsVersion;

  /// No description provided for @settingsLicenses.
  ///
  /// In fr, this message translates to:
  /// **'Licences open source'**
  String get settingsLicenses;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
        'de',
        'en',
        'es',
        'fr',
        'it',
        'nl',
        'pt'
      ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'it':
      return AppLocalizationsIt();
    case 'nl':
      return AppLocalizationsNl();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
