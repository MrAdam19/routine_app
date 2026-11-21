// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'My Routines';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonSave => 'Save';

  @override
  String stepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count steps',
      one: '1 step',
      zero: 'No steps',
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
  String get dayToday => 'Today';

  @override
  String get dayYesterday => 'Yesterday';

  @override
  String get homeNewRoutine => 'New routine';

  @override
  String get homeEmptyTitle => 'No routines yet';

  @override
  String get homeEmptyBody =>
      'A routine is a series of steps shown one at a time. Create your own, or start again from the examples.';

  @override
  String get homeEmptyCreate => 'Create a routine';

  @override
  String get homeEmptyRestoreExamples => 'Bring back the example routines';

  @override
  String homePausedTitle(String name) {
    return 'Paused: $name';
  }

  @override
  String get homePausedSubtitle => 'Pick up exactly where you left off';

  @override
  String get homeResume => 'Resume';

  @override
  String get homeRestart => 'Start over';

  @override
  String get homeResumeOrRestartTitle => 'This routine is paused';

  @override
  String homeResumeOrRestartBody(String name) {
    return 'Resume “$name” where you left off, or start it over from the beginning?';
  }

  @override
  String get homeDuplicate => 'Duplicate';

  @override
  String homeDuplicateName(String name) {
    return '$name (copy)';
  }

  @override
  String get homeMoveUp => 'Move up';

  @override
  String get homeMoveDown => 'Move down';

  @override
  String get homeDeleteTitle => 'Delete this routine?';

  @override
  String homeDeleteBody(String name) {
    return '“$name” will be permanently deleted. The history of its past runs is kept.';
  }

  @override
  String homeRoutineMenu(String name) {
    return 'Options for “$name”';
  }

  @override
  String get editorTitleNew => 'New routine';

  @override
  String get editorTitleEdit => 'Edit routine';

  @override
  String get editorUseTemplate => 'Start from a template';

  @override
  String get editorRoutineIcon => 'Routine icon';

  @override
  String get editorNameLabel => 'Routine name';

  @override
  String get editorNameRequired => 'Give the routine a name';

  @override
  String get editorStepsTitle => 'Steps';

  @override
  String get editorStepHint => 'Step name';

  @override
  String get editorAddStep => 'Add a step';

  @override
  String get editorDeleteStep => 'Remove this step';

  @override
  String get editorDragStep => 'Hold to move';

  @override
  String get editorStepIcon => 'Step icon';

  @override
  String get editorIconChip => 'Icon';

  @override
  String get editorValidationMessage =>
      'Give the routine a name and at least one step.';

  @override
  String get editorDiscardTitle => 'Leave without saving?';

  @override
  String get editorDiscardBody => 'Your changes will not be kept.';

  @override
  String get editorDiscardConfirm => 'Leave';

  @override
  String get editorDiscardKeepEditing => 'Keep editing';

  @override
  String get editorTemplateReplaceTitle => 'Replace with the template?';

  @override
  String get editorTemplateReplaceBody =>
      'The name and steps you have entered will be replaced by the template\'s.';

  @override
  String get editorTemplateReplaceConfirm => 'Replace';

  @override
  String get editorReminderTitle => 'Reminder';

  @override
  String get editorReminderSwitch => 'Remind me';

  @override
  String get editorReminderHint =>
      'A quiet notification at the time you choose.';

  @override
  String get editorReminderTime => 'Time';

  @override
  String get editorReminderNoDays =>
      'No day selected: the reminder will not be scheduled.';

  @override
  String get editorReminderDenied =>
      'Notifications are turned off for this app. The reminder is saved, but will only show once notifications are allowed in settings.';

  @override
  String get templatesTitle => 'Templates';

  @override
  String get templatesHint => 'A starting point, yours to adapt.';

  @override
  String get durationPickerTitle => 'Step duration';

  @override
  String get durationPickerConfirm => 'Confirm';

  @override
  String get durationNoLimit => 'No limit';

  @override
  String get iconPickerTitle => 'Choose an icon';

  @override
  String iconPickerItem(int number) {
    return 'Icon $number';
  }

  @override
  String get reminderEveryDay => 'every day';

  @override
  String get reminderWeekdays => 'weekdays';

  @override
  String get reminderWeekends => 'weekends';

  @override
  String get reminderNotificationBody => 'It\'s time, whenever you\'re ready.';

  @override
  String get reminderChannelName => 'Routine reminders';

  @override
  String get reminderChannelDescription =>
      'Notification at the time chosen for a routine.';

  @override
  String playerStepOf(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get playerNext => 'Next step';

  @override
  String get playerFinish => 'Finish';

  @override
  String get playerPrevious => 'Previous step';

  @override
  String get playerPause => 'Pause';

  @override
  String get playerFinishLater => 'Finish later';

  @override
  String get playerTimerDone => 'Timer finished';

  @override
  String get playerAddMinute => '+ 1 min';

  @override
  String get playerNoSteps => 'This routine has no steps yet.';

  @override
  String get playerDoneTitle => 'Routine finished';

  @override
  String playerDoneBody(String name) {
    return '“$name” is done.';
  }

  @override
  String playerDoneDuration(String duration) {
    return 'In $duration';
  }

  @override
  String get playerDoneButton => 'Back to my routines';

  @override
  String get playerBadgeUnlocked => 'New badge';

  @override
  String get historyTitle => 'History';

  @override
  String get historyEmpty => 'No runs recorded yet.';

  @override
  String get historyCompleted => 'Completed';

  @override
  String get historyInterrupted => 'Interrupted';

  @override
  String historyStatTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'routines completed',
      one: 'routine completed',
    );
    return '$_temp0';
  }

  @override
  String get historyStatWeek => 'in the last 7 days';

  @override
  String get historyStatTime => 'spent in routines';

  @override
  String get badgesTitle => 'Badges';

  @override
  String badgesSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count routines completed.',
      one: '1 routine completed.',
      zero: 'No routines completed yet.',
    );
    return '$_temp0';
  }

  @override
  String badgeLockedHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'After $count completed routines.',
      one: 'After 1 completed routine.',
    );
    return '$_temp0';
  }

  @override
  String badgeDescription(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count routines completed.',
      one: 'One routine completed.',
    );
    return '$_temp0';
  }

  @override
  String badgeTitleGeneric(int count) {
    return '$count routines';
  }

  @override
  String get badgeTitle1 => 'First run';

  @override
  String get badgeTitle3 => 'A habit taking shape';

  @override
  String get badgeTitle7 => 'A week of routines';

  @override
  String get badgeTitle15 => 'Becoming natural';

  @override
  String get badgeTitle30 => 'A month of routines';

  @override
  String get badgeTitle60 => 'Firmly settled';

  @override
  String get badgeTitle100 => 'One hundred routines';

  @override
  String get badgeTitle150 => 'One hundred and fifty routines';

  @override
  String get badgeTitle200 => 'Two hundred routines';

  @override
  String get badgeTitle300 => 'Three hundred routines';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSectionAppearance => 'Appearance';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageSystem => 'System';

  @override
  String get settingsSectionPlayer => 'During a routine';

  @override
  String get settingsKeepScreenOn => 'Keep the screen on';

  @override
  String get settingsKeepScreenOnHint =>
      'The screen stays awake while a routine is showing.';

  @override
  String get settingsShowRemainingTime => 'Show remaining time';

  @override
  String get settingsShowRemainingTimeHint =>
      'When off, only the ring shows the time, with no numbers.';

  @override
  String get settingsSound => 'Sound';

  @override
  String get settingsSoundHint => 'A soft chime when a timer ends.';

  @override
  String get settingsHaptics => 'Vibration';

  @override
  String get settingsCelebrations => 'Confetti';

  @override
  String get settingsCelebrationsHint => 'Only when a badge is unlocked.';

  @override
  String get settingsSectionReminders => 'Reminders';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsNotificationsChecking => 'Checking…';

  @override
  String get settingsNotificationsAllowed => 'Allowed';

  @override
  String get settingsNotificationsBlocked =>
      'Not allowed: reminders cannot be shown.';

  @override
  String get settingsNotificationsAllow => 'Allow';

  @override
  String get settingsNotificationsDenied =>
      'Notifications are still off. You can allow them in the app\'s Android settings.';

  @override
  String get settingsRemindersHint =>
      'Each reminder is set in its own routine. A reminder may arrive a few minutes off.';

  @override
  String get settingsSectionAbout => 'About';

  @override
  String get settingsPrivacy => 'Privacy';

  @override
  String get settingsPrivacyHint =>
      'No account, no ads. Your routines stay on this device.';

  @override
  String get settingsVersion => 'Version';

  @override
  String get settingsLicenses => 'Open-source licences';
}
