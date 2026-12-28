// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Dutch Flemish (`nl`).
class AppLocalizationsNl extends AppLocalizations {
  AppLocalizationsNl([String locale = 'nl']) : super(locale);

  @override
  String get appTitle => 'Mijn routines';

  @override
  String get commonCancel => 'Annuleren';

  @override
  String get commonDelete => 'Verwijderen';

  @override
  String get commonEdit => 'Bewerken';

  @override
  String get commonSave => 'Opslaan';

  @override
  String get commonShortVersion => 'Korte versie';

  @override
  String stepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stappen',
      one: '1 stap',
      zero: 'Geen stappen',
    );
    return '$_temp0';
  }

  @override
  String routineTimersTotal(int count, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'timers: $duration',
      one: 'timer: $duration',
    );
    return '$_temp0';
  }

  @override
  String get dayToday => 'Vandaag';

  @override
  String get dayYesterday => 'Gisteren';

  @override
  String get homeNewRoutine => 'Nieuwe routine';

  @override
  String get homeEmptyTitle => 'Nog geen routines';

  @override
  String get homeEmptyBody =>
      'Een routine is een reeks stappen die je één voor één ziet. Maak je eigen routine of begin opnieuw met de voorbeelden.';

  @override
  String get homeEmptyCreate => 'Een routine maken';

  @override
  String get homeEmptyRestoreExamples => 'Voorbeeldroutines terugzetten';

  @override
  String homePausedTitle(String name) {
    return 'Gepauzeerd: $name';
  }

  @override
  String get homePausedSubtitle => 'Ga precies verder waar je was';

  @override
  String get homeResume => 'Verdergaan';

  @override
  String get homeRestart => 'Opnieuw beginnen';

  @override
  String get homeResumeOrRestartTitle => 'Deze routine is gepauzeerd';

  @override
  String homeResumeOrRestartBody(String name) {
    return 'Wil je verdergaan met ‘$name’ waar je was, of helemaal opnieuw beginnen?';
  }

  @override
  String get homeDuplicate => 'Dupliceren';

  @override
  String homeDuplicateName(String name) {
    return '$name (kopie)';
  }

  @override
  String get homeMoveUp => 'Omhoog';

  @override
  String get homeMoveDown => 'Omlaag';

  @override
  String get homeDeleteTitle => 'Deze routine verwijderen?';

  @override
  String homeDeleteBody(String name) {
    return '‘$name’ wordt definitief verwijderd. De geschiedenis van de sessies blijft bewaard.';
  }

  @override
  String homeRoutineMenu(String name) {
    return 'Opties voor ‘$name’';
  }

  @override
  String get homeNowTitle => 'Nu';

  @override
  String get homeNowStart => 'Beginnen';

  @override
  String get homeOthersTitle => 'Andere routines';

  @override
  String homeStartShortVersion(String name) {
    return 'Korte versie van ‘$name’';
  }

  @override
  String get editorTitleNew => 'Nieuwe routine';

  @override
  String get editorTitleEdit => 'Routine bewerken';

  @override
  String get editorUseTemplate => 'Beginnen met een sjabloon';

  @override
  String get editorRoutineIcon => 'Pictogram van de routine';

  @override
  String get editorNameLabel => 'Naam van de routine';

  @override
  String get editorNameRequired => 'Geef de routine een naam';

  @override
  String get editorStepsTitle => 'Stappen';

  @override
  String get editorStepHint => 'Naam van de stap';

  @override
  String get editorAddStep => 'Stap toevoegen';

  @override
  String get editorDeleteStep => 'Deze stap verwijderen';

  @override
  String get editorDragStep => 'Vasthouden om te verplaatsen';

  @override
  String get editorStepIcon => 'Pictogram van de stap';

  @override
  String get editorIconChip => 'Pictogram';

  @override
  String get editorEssentialChip => 'Essentieel';

  @override
  String get editorEssentialHint =>
      'De essentiële stappen vormen de korte versie, voor moeilijke dagen.';

  @override
  String get editorPhotoChip => 'Foto';

  @override
  String get editorPhotoTitle => 'Foto van de stap';

  @override
  String get editorPhotoHint =>
      'De foto vervangt het pictogram en blijft op dit apparaat.';

  @override
  String get editorPhotoGallery => 'Een foto kiezen';

  @override
  String get editorPhotoCamera => 'Een foto maken';

  @override
  String get editorPhotoRemove => 'Foto verwijderen';

  @override
  String get editorPhotoUnavailable => 'Deze foto kon niet worden gebruikt.';

  @override
  String get editorValidationMessage =>
      'Geef de routine een naam en minstens één stap.';

  @override
  String get editorDiscardTitle => 'Sluiten zonder op te slaan?';

  @override
  String get editorDiscardBody => 'Je wijzigingen worden niet bewaard.';

  @override
  String get editorDiscardConfirm => 'Sluiten';

  @override
  String get editorDiscardKeepEditing => 'Verder bewerken';

  @override
  String get editorTemplateReplaceTitle => 'Vervangen door het sjabloon?';

  @override
  String get editorTemplateReplaceBody =>
      'De naam en stappen die je al hebt ingevuld, worden vervangen door die van het sjabloon.';

  @override
  String get editorTemplateReplaceConfirm => 'Vervangen';

  @override
  String get editorReminderTitle => 'Herinneringen';

  @override
  String get editorReminderSwitch => 'Herinner me eraan';

  @override
  String get editorReminderHint =>
      'Een rustige melding op het gekozen tijdstip.';

  @override
  String get editorReminderTime => 'Tijd';

  @override
  String get editorReminderAdd => 'Herinnering toevoegen';

  @override
  String get editorReminderRemove => 'Deze herinnering verwijderen';

  @override
  String get editorReminderNoDays =>
      'Geen dag gekozen: de herinnering wordt niet ingepland.';

  @override
  String get editorReminderDenied =>
      'Meldingen staan uit voor deze app. De herinnering is opgeslagen, maar verschijnt pas als je meldingen toestaat in de instellingen.';

  @override
  String get templatesTitle => 'Sjablonen';

  @override
  String get templatesHint => 'Een beginpunt dat je vrij kunt aanpassen.';

  @override
  String get durationPickerTitle => 'Duur van de stap';

  @override
  String get durationPickerConfirm => 'Bevestigen';

  @override
  String get durationNoLimit => 'Geen limiet';

  @override
  String get iconPickerTitle => 'Een pictogram kiezen';

  @override
  String iconPickerItem(int number) {
    return 'Pictogram $number';
  }

  @override
  String get reminderEveryDay => 'elke dag';

  @override
  String get reminderWeekdays => 'maandag t/m vrijdag';

  @override
  String get reminderWeekends => 'in het weekend';

  @override
  String get reminderNotificationBody => 'Het is tijd, wanneer jij wilt.';

  @override
  String get reminderChannelName => 'Herinneringen voor routines';

  @override
  String get reminderChannelDescription =>
      'Melding op het gekozen tijdstip van een routine.';

  @override
  String get reminderActionStart => 'Beginnen';

  @override
  String get reminderActionSnooze => 'Over 10 min';

  @override
  String timerAlertBody(String step) {
    return 'Huidige stap: $step';
  }

  @override
  String get timerAlertChannelName => 'Einde van de timer';

  @override
  String get timerAlertChannelDescription =>
      'Laat het weten als een timer afloopt terwijl de app niet op het scherm staat.';

  @override
  String playerStepOf(int current, int total) {
    return 'Stap $current van $total';
  }

  @override
  String get playerNext => 'Volgende stap';

  @override
  String get playerFinish => 'Afronden';

  @override
  String get playerPrevious => 'Vorige stap';

  @override
  String get playerPause => 'Pauze';

  @override
  String get playerFinishLater => 'Op een ander moment afmaken';

  @override
  String get playerTimerDone => 'Timer afgelopen';

  @override
  String get playerAddMinute => '+ 1 min';

  @override
  String get playerSwitchToShort => 'Naar de korte versie';

  @override
  String get timerAlertOfferTitle => 'Volgende keer een seintje?';

  @override
  String get timerAlertOfferBody =>
      'De timer is afgelopen terwijl de app niet op het scherm stond. Een melding kan je een seintje geven, ook als het scherm uit is. Android vraagt je misschien om toestemming.';

  @override
  String get timerAlertOfferDecline => 'Nee, bedankt';

  @override
  String get timerAlertOfferAccept => 'Aanzetten';

  @override
  String get timerAlertDenied =>
      'Android heeft het niet toegestaan: er verandert niets. Je kunt het opnieuw proberen in de instellingen.';

  @override
  String get playerNoSteps => 'Deze routine heeft nog geen stappen.';

  @override
  String get playerDoneTitle => 'Routine afgerond';

  @override
  String playerDoneBody(String name) {
    return '‘$name’ is afgerond.';
  }

  @override
  String playerDoneDuration(String duration) {
    return 'In $duration';
  }

  @override
  String get playerDoneButton => 'Terug naar mijn routines';

  @override
  String get playerBadgeUnlocked => 'Nieuwe badge';

  @override
  String get historyTitle => 'Geschiedenis';

  @override
  String get historyEmpty => 'Nog geen sessies opgeslagen.';

  @override
  String get historyCompleted => 'Afgerond';

  @override
  String get historyInterrupted => 'Onderbroken';

  @override
  String historyStatTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'routines afgerond',
      one: 'routine afgerond',
    );
    return '$_temp0';
  }

  @override
  String get historyStatWeek => 'in de afgelopen 7 dagen';

  @override
  String get historyStatTime => 'aan routines besteed';

  @override
  String get badgesTitle => 'Badges';

  @override
  String badgesSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count routines afgerond.',
      one: '1 routine afgerond.',
      zero: 'Nog geen routines afgerond.',
    );
    return '$_temp0';
  }

  @override
  String badgeLockedHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Na $count afgeronde routines.',
      one: 'Na 1 afgeronde routine.',
    );
    return '$_temp0';
  }

  @override
  String badgeDescription(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count routines afgerond.',
      one: 'Eén routine afgerond.',
    );
    return '$_temp0';
  }

  @override
  String badgeTitleGeneric(int count) {
    return '$count routines';
  }

  @override
  String get badgeTitle1 => 'De eerste keer';

  @override
  String get badgeTitle3 => 'Een gewoonte in de maak';

  @override
  String get badgeTitle7 => 'Een week routines';

  @override
  String get badgeTitle15 => 'Het gaat vanzelf';

  @override
  String get badgeTitle30 => 'Een maand routines';

  @override
  String get badgeTitle60 => 'Stevig verankerd';

  @override
  String get badgeTitle100 => 'Honderd routines';

  @override
  String get badgeTitle150 => 'Honderdvijftig routines';

  @override
  String get badgeTitle200 => 'Tweehonderd routines';

  @override
  String get badgeTitle300 => 'Driehonderd routines';

  @override
  String get settingsTitle => 'Instellingen';

  @override
  String get settingsSectionAppearance => 'Weergave';

  @override
  String get settingsTheme => 'Thema';

  @override
  String get settingsThemeSystem => 'Systeem';

  @override
  String get settingsThemeLight => 'Licht';

  @override
  String get settingsThemeDark => 'Donker';

  @override
  String get settingsLanguage => 'Taal';

  @override
  String get settingsLanguageSystem => 'Systeem';

  @override
  String get settingsSectionHome => 'Startscherm';

  @override
  String get settingsShowSuggestion => 'Een routine voorstellen';

  @override
  String get settingsShowSuggestionHint =>
      'Een kaart ‘Nu’ boven aan het startscherm, op basis van de tijd en je gewoonten.';

  @override
  String get settingsSectionPlayer => 'Tijdens een routine';

  @override
  String get settingsKeepScreenOn => 'Scherm aan houden';

  @override
  String get settingsKeepScreenOnHint =>
      'Het scherm gaat niet uit zolang er een routine te zien is.';

  @override
  String get settingsShowRemainingTime => 'Resterende tijd tonen';

  @override
  String get settingsShowRemainingTimeHint =>
      'Als dit uit staat, geeft alleen de ring de tijd aan, zonder cijfers.';

  @override
  String get settingsSound => 'Geluid';

  @override
  String get settingsSoundHint => 'Een zacht geluid als een timer afloopt.';

  @override
  String get settingsHaptics => 'Trillen';

  @override
  String get settingsTimerAlert => 'Einde timer, scherm uit';

  @override
  String get settingsTimerAlertHint =>
      'Een melding als een timer afloopt terwijl de app niet op het scherm staat.';

  @override
  String get settingsTimerAlertMissing =>
      'Android staat het nu niet toe. Zet deze instelling uit en weer aan om het opnieuw te proberen.';

  @override
  String get settingsSpeakSteps => 'Stappen voorlezen';

  @override
  String get settingsSpeakStepsHint =>
      'Met de stem van het apparaat, zonder verbinding.';

  @override
  String get settingsSpeakStepsUnavailable =>
      'Er is geen offline stem geïnstalleerd voor deze taal. Je kunt er een toevoegen in de Android-instellingen, onder ‘Tekst-naar-spraak’.';

  @override
  String get settingsCelebrations => 'Confetti';

  @override
  String get settingsCelebrationsHint => 'Alleen als je een badge krijgt.';

  @override
  String get settingsSectionReminders => 'Herinneringen';

  @override
  String get settingsNotifications => 'Meldingen';

  @override
  String get settingsNotificationsChecking => 'Controleren…';

  @override
  String get settingsNotificationsAllowed => 'Toegestaan';

  @override
  String get settingsNotificationsBlocked =>
      'Niet toegestaan: herinneringen kunnen niet verschijnen.';

  @override
  String get settingsNotificationsAllow => 'Toestaan';

  @override
  String get settingsNotificationsDenied =>
      'Meldingen blijven uit. Je kunt ze toestaan in de Android-instellingen van de app.';

  @override
  String get settingsRemindersHint =>
      'Elke herinnering stel je in bij de routine zelf. Die komt op tijd als wekkers zijn toegestaan; anders kan Android de herinnering verschuiven, soms met bijna een uur.';

  @override
  String get settingsSectionBackup => 'Back-up';

  @override
  String get settingsBackupSave => 'Een back-up opslaan';

  @override
  String get settingsBackupSaveHint =>
      'Een bestand met je routines, foto\'s, geschiedenis en badges. Jij kiest waar je het bewaart.';

  @override
  String get settingsBackupRestore => 'Een back-up terugzetten';

  @override
  String get settingsBackupRestoreHint =>
      'Vervangt de inhoud van de app door die van het bestand.';

  @override
  String get backupSaved => 'Back-up opgeslagen.';

  @override
  String get backupSaveFailed => 'De back-up kon niet worden opgeslagen.';

  @override
  String get backupConfirmTitle => 'Vervangen door deze back-up?';

  @override
  String backupConfirmBody(String date, String routines, String runs) {
    return 'Back-up van $date: $routines, $runs. Alles wat nu in de app staat, wordt vervangen.';
  }

  @override
  String backupRoutineCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count routines',
      one: '1 routine',
      zero: 'geen routines',
    );
    return '$_temp0';
  }

  @override
  String backupRunCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessies',
      one: '1 sessie',
      zero: 'geen sessies',
    );
    return '$_temp0';
  }

  @override
  String get backupConfirmReplace => 'Vervangen';

  @override
  String get backupRestored => 'Back-up teruggezet.';

  @override
  String get backupErrorNotABackup =>
      'Dit bestand is geen back-up van deze app. Er is niets veranderd.';

  @override
  String get backupErrorNewer =>
      'Deze back-up komt uit een nieuwere versie van de app. Werk de app bij en probeer het opnieuw. Er is niets veranderd.';

  @override
  String get backupErrorCorrupted =>
      'Dit bestand is beschadigd en kan niet worden teruggezet. Er is niets veranderd.';

  @override
  String get backupErrorTooLarge =>
      'Dit bestand is te groot om een back-up van deze app te zijn. Er is niets veranderd.';

  @override
  String get backupRestoreFailed =>
      'De back-up kon niet worden teruggezet. Er is niets veranderd.';

  @override
  String get settingsSectionAbout => 'Over deze app';

  @override
  String get settingsPrivacy => 'Privacy';

  @override
  String get settingsPrivacyHint =>
      'Geen account, geen advertenties. Je routines blijven op dit apparaat.';

  @override
  String get settingsVersion => 'Versie';

  @override
  String get settingsLicenses => 'Opensourcelicenties';
}
