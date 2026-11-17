import 'package:flutter/material.dart';

import '../app_info.dart';
import '../l10n/app_localizations.dart';
import '../services/app_services.dart';
import '../theme/app_theme.dart';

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

  @override
  void initState() {
    super.initState();
    _refreshPermission();
  }

  Future<void> _refreshPermission() async {
    final allowed = await widget.services.reminders.hasPermission();
    if (mounted) setState(() => _notificationsAllowed = allowed);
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
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 32),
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
                    onChanged: (code) =>
                        settings.setLocale(code.isEmpty ? null : Locale(code)),
                  ),
                ],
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
