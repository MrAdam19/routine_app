import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../app_info.dart';
import '../data/backup.dart';
import '../l10n/app_localizations.dart';
import '../services/app_services.dart';
import '../services/backup_files.dart';
import '../services/backup_service.dart';
import '../theme/app_theme.dart';
import '../widgets/readable_padding.dart';

/// Réglages : peu nombreux, chacun avec un effet immédiat et une valeur par
/// défaut raisonnable — l'app doit rester utilisable sans jamais venir ici.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.services});

  final AppServices services;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool? _notificationsAllowed;
  bool? _timerAlertAllowed;

  /// Une sauvegarde ou une restauration est en cours.
  bool _backupBusy = false;

  AppServices get _services => widget.services;

  @override
  void initState() {
    super.initState();
    _refreshPermission();
  }

  Future<void> _refreshPermission() async {
    final allowed = await widget.services.reminders.hasPermission();
    final timerAllowed = await _services.timerAlert.isAllowed();
    if (!mounted) return;
    setState(() {
      _notificationsAllowed = allowed;
      _timerAlertAllowed = timerAllowed;
    });
  }

  void _showMessage(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _setTimerAlert(bool enabled) async {
    final l = AppLocalizations.of(context);
    if (!enabled) {
      await _services.settings.setTimerAlertEnabled(false);
      return;
    }
    // Choisi ici en connaissance de cause : inutile de le proposer encore
    // pendant une routine.
    await _services.settings.setTimerAlertOffered(true);
    final allowed = await _services.timerAlert.requestPermission();
    if (allowed) {
      await _services.settings.setTimerAlertEnabled(true);
    } else {
      _showMessage(l.timerAlertDenied);
    }
    if (mounted) await _refreshPermission();
  }

  Future<void> _setSpeakSteps(bool enabled) async {
    final l = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    if (enabled && !await _services.speaker.isAvailable(language)) {
      _showMessage(l.settingsSpeakStepsUnavailable);
      return;
    }
    await _services.settings.setSpeakSteps(enabled);
  }

  /// Une seule opération de sauvegarde à la fois.
  Future<void> _whileBusy(Future<void> Function() action) async {
    if (_backupBusy) return;
    setState(() => _backupBusy = true);
    try {
      await action();
    } finally {
      if (mounted) setState(() => _backupBusy = false);
    }
  }

  Future<void> _saveBackup() => _whileBusy(() async {
        final l = AppLocalizations.of(context);
        final backup = BackupService(_services);
        try {
          final bytes = await backup.create();
          final saved =
              await _services.backupFiles.save(backup.fileName, bytes);
          if (saved) _showMessage(l.backupSaved);
        } catch (error) {
          debugPrint('Sauvegarde impossible : $error');
          _showMessage(l.backupSaveFailed);
        }
      });

  Future<void> _restoreBackup() => _whileBusy(() async {
        final l = AppLocalizations.of(context);
        final BackupData data;
        try {
          final Uint8List? bytes = await _services.backupFiles.open();
          if (bytes == null) return;
          data = decodeBackup(bytes);
        } on BackupFileTooLargeException {
          _showMessage(l.backupErrorTooLarge);
          return;
        } on BackupFormatException catch (error) {
          debugPrint('$error');
          _showMessage(
            switch (error.error) {
              BackupError.notABackup => l.backupErrorNotABackup,
              BackupError.newerVersion => l.backupErrorNewer,
              BackupError.corrupted => l.backupErrorCorrupted,
              BackupError.tooLarge => l.backupErrorTooLarge,
            },
          );
          return;
        } catch (error) {
          debugPrint('Lecture du fichier impossible : $error');
          _showMessage(l.backupRestoreFailed);
          return;
        }

        if (!mounted || !await _confirmRestore(data)) return;
        try {
          await BackupService(_services).restore(data);
          _showMessage(l.backupRestored);
        } catch (error) {
          debugPrint('Restauration impossible : $error');
          _showMessage(l.backupRestoreFailed);
        }
      });

  Future<bool> _confirmRestore(BackupData data) async {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.backupConfirmTitle),
        content: Text(
          l.backupConfirmBody(
            DateFormat.yMMMMd(locale).format(data.createdAt),
            l.backupRoutineCount(data.routines.length),
            l.backupRunCount(data.runs.length),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l.backupConfirmReplace),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l.commonCancel),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  Future<void> _requestPermission() async {
    final allowed = await widget.services.reminders.requestPermission();
    if (!mounted) return;
    setState(() => _notificationsAllowed = allowed);
    if (!allowed) {
      final l = AppLocalizations.of(context);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l.settingsNotificationsDenied)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final settings = widget.services.settings;

    return Scaffold(
      appBar: AppBar(title: Text(l.settingsTitle)),
      body: ListenableBuilder(
        listenable: settings,
        builder: (context, _) => ReadablePadding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 32),
          builder: (context, padding) => ListView(
            padding: padding,
            children: [
              _SectionTitle(l.settingsSectionAppearance),
              Card(
                child: Column(
                  children: [
                    _ChoiceTile<ThemeMode>(
                      title: l.settingsTheme,
                      value: settings.themeMode,
                      options: {
                        ThemeMode.system: l.settingsThemeSystem,
                        ThemeMode.light: l.settingsThemeLight,
                        ThemeMode.dark: l.settingsThemeDark,
                      },
                      onChanged: settings.setThemeMode,
                    ),
                    const Divider(),
                    _ChoiceTile<String>(
                      title: l.settingsLanguage,
                      value: settings.locale?.languageCode ?? '',
                      options: {
                        '': l.settingsLanguageSystem,
                        'fr': 'Français',
                        'en': 'English',
                      },
                      onChanged: (code) => settings
                          .setLocale(code.isEmpty ? null : Locale(code)),
                    ),
                  ],
                ),
              ),
              _SectionTitle(l.settingsSectionHome),
              Card(
                child: SwitchListTile(
                  key: const ValueKey('setting-suggestion'),
                  title: Text(l.settingsShowSuggestion),
                  subtitle: Text(l.settingsShowSuggestionHint),
                  value: settings.showSuggestion,
                  onChanged: settings.setShowSuggestion,
                ),
              ),
              _SectionTitle(l.settingsSectionPlayer),
              Card(
                child: Column(
                  children: [
                    SwitchListTile(
                      title: Text(l.settingsKeepScreenOn),
                      subtitle: Text(l.settingsKeepScreenOnHint),
                      value: settings.keepScreenOn,
                      onChanged: settings.setKeepScreenOn,
                    ),
                    const Divider(),
                    SwitchListTile(
                      title: Text(l.settingsShowRemainingTime),
                      subtitle: Text(l.settingsShowRemainingTimeHint),
                      value: settings.showRemainingTime,
                      onChanged: settings.setShowRemainingTime,
                    ),
                    const Divider(),
                    SwitchListTile(
                      title: Text(l.settingsSound),
                      subtitle: Text(l.settingsSoundHint),
                      value: settings.soundEnabled,
                      onChanged: settings.setSoundEnabled,
                    ),
                    const Divider(),
                    SwitchListTile(
                      title: Text(l.settingsHaptics),
                      value: settings.hapticsEnabled,
                      onChanged: settings.setHapticsEnabled,
                    ),
                    const Divider(),
                    SwitchListTile(
                      key: const ValueKey('setting-timer-alert'),
                      title: Text(l.settingsTimerAlert),
                      subtitle: Text(
                        settings.timerAlertEnabled &&
                                _timerAlertAllowed == false
                            ? l.settingsTimerAlertMissing
                            : l.settingsTimerAlertHint,
                      ),
                      value: settings.timerAlertEnabled,
                      onChanged: _setTimerAlert,
                    ),
                    const Divider(),
                    SwitchListTile(
                      key: const ValueKey('setting-speak'),
                      title: Text(l.settingsSpeakSteps),
                      subtitle: Text(l.settingsSpeakStepsHint),
                      value: settings.speakSteps,
                      onChanged: _setSpeakSteps,
                    ),
                    const Divider(),
                    SwitchListTile(
                      title: Text(l.settingsCelebrations),
                      subtitle: Text(l.settingsCelebrationsHint),
                      value: settings.celebrationsEnabled,
                      onChanged: settings.setCelebrationsEnabled,
                    ),
                  ],
                ),
              ),
              _SectionTitle(l.settingsSectionReminders),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.notifications_none),
                      title: Text(l.settingsNotifications),
                      subtitle: Text(
                        switch (_notificationsAllowed) {
                          null => l.settingsNotificationsChecking,
                          true => l.settingsNotificationsAllowed,
                          false => l.settingsNotificationsBlocked,
                        },
                      ),
                      trailing: _notificationsAllowed == false
                          ? TextButton(
                              onPressed: _requestPermission,
                              child: Text(l.settingsNotificationsAllow),
                            )
                          : null,
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      child: Text(
                        l.settingsRemindersHint,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppPalette.of(context).neutralStatus,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
              _SectionTitle(l.settingsSectionBackup),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      key: const ValueKey('backup-save'),
                      enabled: !_backupBusy,
                      leading: const Icon(Icons.save_alt_outlined),
                      title: Text(l.settingsBackupSave),
                      subtitle: Text(l.settingsBackupSaveHint),
                      onTap: _saveBackup,
                    ),
                    const Divider(),
                    ListTile(
                      key: const ValueKey('backup-restore'),
                      enabled: !_backupBusy,
                      leading: const Icon(Icons.settings_backup_restore),
                      title: Text(l.settingsBackupRestore),
                      subtitle: Text(l.settingsBackupRestoreHint),
                      onTap: _restoreBackup,
                    ),
                  ],
                ),
              ),
              _SectionTitle(l.settingsSectionAbout),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.lock_outline),
                      title: Text(l.settingsPrivacy),
                      subtitle: Text(l.settingsPrivacyHint),
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.info_outline),
                      title: Text(l.settingsVersion),
                      subtitle: const Text(kAppVersion),
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.description_outlined),
                      title: Text(l.settingsLicenses),
                      onTap: () => showLicensePage(
                        context: context,
                        applicationName: l.appTitle,
                        applicationVersion: kAppVersion,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 6),
      child: Semantics(
        header: true,
        child: Text(text, style: Theme.of(context).textTheme.titleMedium),
      ),
    );
  }
}

/// Un réglage à choix unique : le titre, puis les options côte à côte.
class _ChoiceTile<T> extends StatelessWidget {
  const _ChoiceTile({
    required this.title,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String title;
  final T value;
  final Map<T, String> options;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final entry in options.entries)
                ChoiceChip(
                  label: Text(entry.value),
                  selected: entry.key == value,
                  showCheckmark: false,
                  onSelected: (_) => onChanged(entry.key),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
