import 'package:flutter/material.dart';

import 'data/seed_data.dart';
import 'l10n/app_localizations.dart';
import 'screens/home_screen.dart';
import 'services/app_services.dart';
import 'theme/app_theme.dart';

/// Langues de l'app, **français en premier** : quand aucune des langues
/// préférées de l'appareil n'est prise en charge (allemand, espagnol…),
/// Flutter retombe sur la première de cette liste. La liste générée
/// `AppLocalizations.supportedLocales`, elle, est triée par ordre
/// alphabétique (anglais d'abord) — d'où cette liste à part.
///
/// Les langues préférées secondaires restent respectées : un appareil
/// réglé sur "allemand, puis anglais" s'affiche en anglais.
const List<Locale> kSupportedLocales = [Locale('fr'), Locale('en')];

class RoutineApp extends StatelessWidget {
  const RoutineApp({super.key, required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) {
    // Reconstruit l'app quand un réglage change (thème, langue).
    return ListenableBuilder(
      listenable: services.settings,
      builder: (context, _) => MaterialApp(
        onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: services.settings.themeMode,
        locale: services.settings.locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: kSupportedLocales,
        home: _Bootstrap(services: services),
      ),
    );
  }
}

/// Prépare ce qui doit l'être avant d'afficher l'accueil : routines de démo
/// au tout premier lancement, initialisation des rappels, et ménage des
/// photos qui ne servent plus.
class _Bootstrap extends StatefulWidget {
  const _Bootstrap({required this.services});

  final AppServices services;

  @override
  State<_Bootstrap> createState() => _BootstrapState();
}

class _BootstrapState extends State<_Bootstrap> {
  Future<void>? _ready;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Lancé ici plutôt que dans initState : les routines de démo sont
    // écrites dans la langue de l'app, connue seulement via le contexte.
    _ready ??= _prepare(Localizations.localeOf(context).languageCode);
  }

  Future<void> _prepare(String languageCode) async {
    await seedDemoRoutinesIfNeeded(
      widget.services.repository,
      languageCode: languageCode,
    );
    await widget.services.reminders.init();
    // Au démarrage seulement : aucun éditeur n'est ouvert, donc toute photo
    // absente de la base est vraiment abandonnée.
    await widget.services.photos.deleteUnreferenced(
      await widget.services.repository.getUsedPhotoNames(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _ready,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return HomeScreen(services: widget.services);
      },
    );
  }
}
