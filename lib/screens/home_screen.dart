import 'dart:async';

import 'package:flutter/material.dart';

import '../data/active_run_store.dart';
import '../data/seed_data.dart';
import '../l10n/app_localizations.dart';
import '../models/routine.dart';
import '../models/routine_run.dart';
import '../services/app_services.dart';
import '../services/reminder_scheduler.dart';
import '../theme/app_theme.dart';
import '../theme/routine_icons.dart';
import '../util/formatters.dart';
import '../util/routine_suggestion.dart';
import '../widgets/icon_tile.dart';
import '../widgets/readable_padding.dart';
import 'badges_screen.dart';
import 'history_screen.dart';
import 'routine_editor_screen.dart';
import 'routine_player_screen.dart';
import 'settings_screen.dart';

enum _RoutineAction { edit, duplicate, moveUp, moveDown, delete }

enum _PausedChoice { resume, restart }

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.services});

  final AppServices services;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  List<Routine> _routines = [];
  List<RoutineRun> _recentRuns = [];

  /// La routine de la carte "Maintenant", recalculée à chaque chargement et
  /// à chaque retour dans l'app — pas à chaque affichage : elle ne doit pas
  /// changer sous le doigt.
  Routine? _suggestion;
  ActiveRunState? _pausedRun;
  bool _loading = true;
  bool _loadStarted = false;

  AppServices get _services => widget.services;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _services.reminders.launchRequest.addListener(_handleLaunchRequest);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Le premier chargement attend `didChangeDependencies` (et non
    // `initState`) : la synchronisation des rappels a besoin des textes
    // traduits, donc du `BuildContext`.
    if (!_loadStarted) {
      _loadStarted = true;
      _reload();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // L'app a pu rester ouverte depuis ce matin : "Maintenant" a changé.
    if (state == AppLifecycleState.resumed && !_loading) {
      setState(() => _suggestion = _suggest());
    }
  }

  Routine? _suggest() => suggestRoutine(
        routines: _routines,
        recentRuns: _recentRuns,
        now: _services.clock(),
      );

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _services.reminders.launchRequest.removeListener(_handleLaunchRequest);
    super.dispose();
  }

  Future<void> _reload() async {
    final routines = await _services.repository.getAllRoutines();
    final recentRuns = await _services.repository.getRunsSince(
      _services.clock().subtract(const Duration(days: kHabitDays)),
    );
    var pausedRun = await _services.activeRunStore.load();

    // Une pause qui pointe vers une routine supprimée (ou vidée de ses
    // étapes) n'est plus reprenable : on l'oublie plutôt que d'afficher un
    // bandeau "Reprendre" qui ne mènerait nulle part.
    if (pausedRun != null) {
      final target = _findRoutine(routines, pausedRun.routineId);
      if (target == null || target.steps.isEmpty) {
        await _services.activeRunStore.clear();
        pausedRun = null;
      }
    }

    if (!mounted) return;
    setState(() {
      _routines = routines;
      _recentRuns = recentRuns;
      _pausedRun = pausedRun;
      _suggestion = _suggest();
      _loading = false;
    });
    _syncReminders(routines);
    _handleLaunchRequest();
  }

  Routine? _findRoutine(List<Routine> routines, int id) {
    for (final routine in routines) {
      if (routine.id == id) return routine;
    }
    return null;
  }

  void _syncReminders(List<Routine> routines) {
    final l = AppLocalizations.of(context);
    unawaited(
      _services.reminders.sync(
        routines,
        ReminderTexts(
          body: l.reminderNotificationBody,
          startLabel: l.reminderActionStart,
          snoozeLabel: l.reminderActionSnooze,
          channelName: l.reminderChannelName,
          channelDescription: l.reminderChannelDescription,
        ),
      ),
    );
  }

  /// L'utilisateur a touché la notification d'un rappel : on ouvre
  /// directement la routine concernée (en reprenant sa pause s'il y en a
  /// une), sans lui faire chercher la bonne carte dans la liste.
  void _handleLaunchRequest() {
    if (_loading || !mounted) return;
    final routineId = _services.reminders.launchRequest.value;
    if (routineId == null) return;
    _services.reminders.clearLaunchRequest();

    final routine = _findRoutine(_routines, routineId);
    if (routine == null || routine.steps.isEmpty) return;
    // Ne s'empile pas par-dessus un autre écran déjà ouvert (éditeur,
    // routine en cours…) : on n'interrompt pas ce que la personne fait.
    if (ModalRoute.of(context)?.isCurrent != true) return;
    _openPlayer(routine, resume: _pausedRun?.routineId == routine.id);
  }

  Future<void> _openPlayer(
    Routine routine, {
    bool resume = false,
    bool shortVersion = false,
  }) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RoutinePlayerScreen(
          routine: routine,
          services: _services,
          resumeFromPause: resume,
          shortVersion: shortVersion,
        ),
      ),
    );
    await _reload();
  }

  Future<void> _startRoutine(
    Routine routine, {
    bool shortVersion = false,
  }) async {
    if (routine.steps.isEmpty) {
      await _editRoutine(routine);
      return;
    }
    if (_pausedRun?.routineId != routine.id) {
      await _openPlayer(routine, shortVersion: shortVersion);
      return;
    }

    // Cette routine est justement celle en pause : on ne devine pas, on
    // demande — recommencer effacerait la progression mise de côté.
    final l = AppLocalizations.of(context);
    final choice = await showDialog<_PausedChoice>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.homeResumeOrRestartTitle),
        content: Text(l.homeResumeOrRestartBody(routine.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(_PausedChoice.restart),
            child: Text(l.homeRestart),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(_PausedChoice.resume),
            child: Text(l.homeResume),
          ),
        ],
      ),
    );
    if (choice == null || !mounted) return;
    if (choice == _PausedChoice.restart) {
      await _services.activeRunStore.clear();
      if (!mounted) return;
    }
    await _openPlayer(
      routine,
      resume: choice == _PausedChoice.resume,
      shortVersion: shortVersion,
    );
  }

  Future<void> _editRoutine(Routine? routine) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RoutineEditorScreen(
          services: _services,
          existingRoutine: routine,
        ),
      ),
    );
    await _reload();
  }

  Future<void> _duplicate(Routine routine) async {
    final l = AppLocalizations.of(context);
    await _services.repository.duplicateRoutine(
      routine.id!,
      newName: l.homeDuplicateName(routine.name),
    );
    await _reload();
  }

  Future<void> _confirmDelete(Routine routine) async {
    final l = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.homeDeleteTitle),
        content: Text(l.homeDeleteBody(routine.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l.commonDelete),
          ),
        ],
      ),
    );
    if (confirmed != true || routine.id == null) return;
    await _services.repository.deleteRoutine(routine.id!);
    if (_pausedRun?.routineId == routine.id) {
      await _services.activeRunStore.clear();
    }
    await _reload();
  }

  /// La routine mise en avant en ce moment. Une routine en pause passe
  /// avant : une seule proposition à la fois.
  Routine? get _nowRoutine =>
      _pausedRun == null && _services.settings.showSuggestion
          ? _suggestion
          : null;

  /// Déplace une routine dans la liste affichée, dont la routine de la
  /// carte "Maintenant" est absente : elle garde sa place dans l'ordre
  /// enregistré.
  Future<void> _move(int oldIndex, int newIndex) async {
    final hidden = _nowRoutine;
    final hiddenIndex =
        _routines.indexWhere((r) => hidden != null && r.id == hidden.id);
    final visible = [..._routines];
    if (hiddenIndex >= 0) visible.removeAt(hiddenIndex);
    if (newIndex < 0 || newIndex >= visible.length || newIndex == oldIndex) {
      return;
    }
    visible.insert(newIndex, visible.removeAt(oldIndex));
    if (hiddenIndex >= 0) visible.insert(hiddenIndex, _routines[hiddenIndex]);
    setState(() => _routines = visible);
    await _services.repository.reorderRoutines([
      for (final routine in _routines)
        if (routine.id != null) routine.id!,
    ]);
  }

  Future<void> _restoreExamples() async {
    await insertDemoRoutines(
      _services.repository,
      languageCode: Localizations.localeOf(context).languageCode,
    );
    await _reload();
  }

  void _onAction(_RoutineAction action, Routine routine, int index) {
    switch (action) {
      case _RoutineAction.edit:
        _editRoutine(routine);
      case _RoutineAction.duplicate:
        _duplicate(routine);
      case _RoutineAction.moveUp:
        _move(index, index - 1);
      case _RoutineAction.moveDown:
        _move(index, index + 1);
      case _RoutineAction.delete:
        _confirmDelete(routine);
    }
  }

  Future<void> _push(Widget screen) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => screen),
    );
    // Les réglages peuvent avoir changé la langue : les textes des rappels
    // programmés doivent suivre.
    if (mounted) await _reload();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l.appTitle),
        actions: [
          IconButton(
            tooltip: l.badgesTitle,
            icon: const Icon(Icons.emoji_events_outlined),
            onPressed: () =>
                _push(BadgesScreen(repository: _services.repository)),
          ),
          IconButton(
            tooltip: l.historyTitle,
            icon: const Icon(Icons.history),
            onPressed: () =>
                _push(HistoryScreen(repository: _services.repository)),
          ),
          IconButton(
            tooltip: l.settingsTitle,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => _push(SettingsScreen(services: _services)),
          ),
        ],
      ),
      body: _buildBody(l),
      floatingActionButton: _loading || _routines.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _editRoutine(null),
              icon: const Icon(Icons.add),
              label: Text(l.homeNewRoutine),
            ),
    );
  }

  Widget _buildBody(AppLocalizations l) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_routines.isEmpty) {
      return _EmptyState(
        onCreate: () => _editRoutine(null),
        onRestoreExamples: _restoreExamples,
      );
    }

    final pausedRun = _pausedRun;
    final nowRoutine = _nowRoutine;
    final others = [
      for (final routine in _routines)
        if (routine.id != nowRoutine?.id) routine,
    ];

    // Ce qui passe avant la liste : reprendre, sinon commencer.
    Widget? highlight;
    if (pausedRun != null) {
      highlight = _PausedBanner(
        state: pausedRun,
        onResume: () {
          final routine = _findRoutine(_routines, pausedRun.routineId);
          if (routine != null) _openPlayer(routine, resume: true);
        },
      );
    } else if (nowRoutine != null) {
      highlight = _NowCard(
        key: const ValueKey('now-card'),
        routine: nowRoutine,
        onStart: () => _startRoutine(nowRoutine),
        onStartShort: () => _startRoutine(nowRoutine, shortVersion: true),
        // Son rang dans la liste ne se voit pas ici : pas de "Monter".
        onAction: (action) => _onAction(action, nowRoutine, 0),
      );
    }
    final othersTitle = nowRoutine != null && others.isNotEmpty
        ? _OthersTitle(l.homeOthersTitle)
        : null;

    Widget list({required EdgeInsets padding, List<Widget> header = const []}) {
      return ReorderableListView.builder(
        padding: padding,
        header: header.isEmpty
            ? null
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: header,
              ),
        itemCount: others.length,
        onReorderItem: _move,
        proxyDecorator: (child, index, animation) => Material(
          color: Colors.transparent,
          child: child,
        ),
        itemBuilder: (context, index) {
          final routine = others[index];
          return _RoutineCard(
            key: ValueKey('routine-${routine.id}'),
            routine: routine,
            isFirst: index == 0,
            isLast: index == others.length - 1,
            onTap: () => _startRoutine(routine),
            onTapShort: () => _startRoutine(routine, shortVersion: true),
            onAction: (action) => _onAction(action, routine, index),
          );
        },
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        // Grand écran : ce qu'on fait maintenant à gauche, le reste à
        // droite.
        if (highlight != null &&
            others.isNotEmpty &&
            constraints.maxWidth >= kTwoPaneWidth) {
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 5,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(24, 16, 12, 24),
                      child: highlight,
                    ),
                  ),
                  Expanded(
                    flex: 6,
                    child: list(
                      padding: const EdgeInsets.fromLTRB(12, 16, 24, 96),
                      header: [if (othersTitle != null) othersTitle],
                    ),
                  ),
                ],
              ),
            ),
          );
        }
        return ReadablePadding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 96),
          builder: (context, padding) => list(
            padding: padding,
            header: [
              if (highlight != null) highlight,
              if (othersTitle != null) othersTitle,
            ],
          ),
        );
      },
    );
  }
}

class _OthersTitle extends StatelessWidget {
  const _OthersTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 16, 8, 4),
      child: Semantics(
        header: true,
        child: Text(
          text,
          style: Theme.of(context)
              .textTheme
              .titleSmall
              ?.copyWith(color: AppPalette.of(context).neutralStatus),
        ),
      ),
    );
  }
}

/// La seule routine proposée en ce moment, avec un bouton pour la lancer
/// sans rien avoir à choisir.
class _NowCard extends StatelessWidget {
  const _NowCard({
    super.key,
    required this.routine,
    required this.onStart,
    required this.onStartShort,
    required this.onAction,
  });

  final Routine routine;
  final VoidCallback onStart;
  final VoidCallback onStartShort;
  final ValueChanged<_RoutineAction> onAction;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final palette = AppPalette.of(context);
    final theme = Theme.of(context);

    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: theme.colorScheme.primary, width: 1.5),
      ),
      child: InkWell(
        onTap: onStart,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 8, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        l.homeNowTitle,
                        style: theme.textTheme.titleMedium
                            ?.copyWith(color: theme.colorScheme.primary),
                      ),
                    ),
                  ),
                  _RoutineMenu(routine: routine, onSelected: onAction),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  IconTile(
                    icon: iconForCodePoint(
                      routine.iconCodePoint,
                      fallback: kDefaultRoutineIcon,
                    ),
                    size: 64,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(routine.name, style: theme.textTheme.headlineSmall),
                        const SizedBox(height: 2),
                        Text(
                          _summaryOf(l, routine),
                          style: theme.textTheme.bodyMedium
                              ?.copyWith(color: palette.neutralStatus),
                        ),
                        _ReminderLine(routine: routine),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ElevatedButton(
                      key: const ValueKey('now-start'),
                      onPressed: onStart,
                      child: Text(l.homeNowStart),
                    ),
                    if (routine.hasShortVersion) ...[
                      const SizedBox(height: 8),
                      OutlinedButton(
                        key: const ValueKey('now-start-short'),
                        onPressed: onStartShort,
                        child: Text(l.commonShortVersion),
                      ),
                    ],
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

String _summaryOf(AppLocalizations l, Routine routine) => formatRoutineSummary(
      l,
      stepCount: routine.steps.length,
      timedStepCount: routine.timedStepCount,
      timedSeconds: routine.totalTimedSeconds,
    );

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onCreate, required this.onRestoreExamples});

  final VoidCallback onCreate;
  final VoidCallback onRestoreExamples;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const IconTile(icon: Icons.list_alt_outlined, size: 96),
            const SizedBox(height: 24),
            Text(
              l.homeEmptyTitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(l.homeEmptyBody, textAlign: TextAlign.center),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onCreate,
              icon: const Icon(Icons.add),
              label: Text(l.homeEmptyCreate),
            ),
            const SizedBox(height: 4),
            TextButton(
              onPressed: onRestoreExamples,
              child: Text(l.homeEmptyRestoreExamples),
            ),
          ],
        ),
      ),
    );
  }
}

class _PausedBanner extends StatelessWidget {
  const _PausedBanner({required this.state, required this.onResume});

  final ActiveRunState state;
  final VoidCallback onResume;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Card(
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
        child: Row(
          children: [
            Icon(Icons.pause_circle_outline, color: scheme.onPrimaryContainer),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l.homePausedTitle(state.routineName),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: scheme.onPrimaryContainer,
                        ),
                  ),
                  Text(
                    l.homePausedSubtitle,
                    style: TextStyle(color: scheme.onPrimaryContainer),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(
              onPressed: onResume,
              child: Text(l.homeResume),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoutineCard extends StatelessWidget {
  const _RoutineCard({
    super.key,
    required this.routine,
    required this.isFirst,
    required this.isLast,
    required this.onTap,
    required this.onTapShort,
    required this.onAction,
  });

  final Routine routine;
  final bool isFirst;
  final bool isLast;
  final VoidCallback onTap;
  final VoidCallback onTapShort;
  final ValueChanged<_RoutineAction> onAction;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final palette = AppPalette.of(context);
    final theme = Theme.of(context);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
          child: Row(
            children: [
              IconTile(
                icon: iconForCodePoint(
                  routine.iconCodePoint,
                  fallback: kDefaultRoutineIcon,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(routine.name, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      _summaryOf(l, routine),
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(color: palette.neutralStatus),
                    ),
                    _ReminderLine(routine: routine),
                    if (routine.hasShortVersion)
                      Semantics(
                        label: l.homeStartShortVersion(routine.name),
                        button: true,
                        excludeSemantics: true,
                        onTap: onTapShort,
                        child: TextButton(
                          key: ValueKey('short-${routine.id}'),
                          onPressed: onTapShort,
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                          ),
                          child: Text(l.commonShortVersion),
                        ),
                      ),
                  ],
                ),
              ),
              _RoutineMenu(
                routine: routine,
                canMoveUp: !isFirst,
                canMoveDown: !isLast,
                onSelected: onAction,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Le ou les rappels d'une routine, une ligne chacun ; rien s'il n'y en a
/// pas.
class _ReminderLine extends StatelessWidget {
  const _ReminderLine({required this.routine});

  final Routine routine;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final style = Theme.of(context)
        .textTheme
        .bodySmall
        ?.copyWith(color: palette.neutralStatus);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final reminder in routine.reminders)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              children: [
                Icon(
                  Icons.notifications_none,
                  size: 16,
                  color: palette.neutralStatus,
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    formatReminderSummary(context, reminder),
                    style: style,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _RoutineMenu extends StatelessWidget {
  const _RoutineMenu({
    required this.routine,
    required this.onSelected,
    this.canMoveUp = false,
    this.canMoveDown = false,
  });

  final Routine routine;
  final ValueChanged<_RoutineAction> onSelected;
  final bool canMoveUp;
  final bool canMoveDown;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return PopupMenuButton<_RoutineAction>(
      tooltip: l.homeRoutineMenu(routine.name),
      onSelected: onSelected,
      itemBuilder: (context) => [
        PopupMenuItem(value: _RoutineAction.edit, child: Text(l.commonEdit)),
        PopupMenuItem(
          value: _RoutineAction.duplicate,
          child: Text(l.homeDuplicate),
        ),
        if (canMoveUp)
          PopupMenuItem(
            value: _RoutineAction.moveUp,
            child: Text(l.homeMoveUp),
          ),
        if (canMoveDown)
          PopupMenuItem(
            value: _RoutineAction.moveDown,
            child: Text(l.homeMoveDown),
          ),
        PopupMenuItem(
          value: _RoutineAction.delete,
          child: Text(l.commonDelete),
        ),
      ],
    );
  }
}
