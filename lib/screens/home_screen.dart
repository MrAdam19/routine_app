import 'dart:async';

import 'package:flutter/material.dart';

import '../data/active_run_store.dart';
import '../data/seed_data.dart';
import '../l10n/app_localizations.dart';
import '../models/routine.dart';
import '../services/app_services.dart';
import '../services/reminder_scheduler.dart';
import '../theme/app_theme.dart';
import '../theme/routine_icons.dart';
import '../util/formatters.dart';
import '../widgets/icon_tile.dart';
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

class _HomeScreenState extends State<HomeScreen> {
  List<Routine> _routines = [];
  ActiveRunState? _pausedRun;
  bool _loading = true;
  bool _loadStarted = false;

  AppServices get _services => widget.services;

  @override
  void initState() {
    super.initState();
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
  void dispose() {
    _services.reminders.launchRequest.removeListener(_handleLaunchRequest);
    super.dispose();
  }

  Future<void> _reload() async {
    final routines = await _services.repository.getAllRoutines();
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
      _pausedRun = pausedRun;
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

  Future<void> _openPlayer(Routine routine, {bool resume = false}) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RoutinePlayerScreen(
          routine: routine,
          services: _services,
          resumeFromPause: resume,
        ),
      ),
    );
    await _reload();
  }

  Future<void> _onRoutineTapped(Routine routine) async {
    if (routine.steps.isEmpty) {
      await _editRoutine(routine);
      return;
    }
    if (_pausedRun?.routineId != routine.id) {
      await _openPlayer(routine);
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
    await _openPlayer(routine, resume: choice == _PausedChoice.resume);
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

  Future<void> _move(int oldIndex, int newIndex) async {
    if (newIndex < 0 || newIndex >= _routines.length || newIndex == oldIndex) {
      return;
    }
    setState(() {
      final routine = _routines.removeAt(oldIndex);
      _routines.insert(newIndex, routine);
    });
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
    return ReorderableListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 96),
      header: pausedRun == null
          ? null
          : _PausedBanner(
              state: pausedRun,
              onResume: () {
                final routine = _findRoutine(_routines, pausedRun.routineId);
                if (routine != null) _openPlayer(routine, resume: true);
              },
            ),
      itemCount: _routines.length,
      onReorderItem: _move,
      proxyDecorator: (child, index, animation) => Material(
        color: Colors.transparent,
        child: child,
      ),
      itemBuilder: (context, index) {
        final routine = _routines[index];
        return _RoutineCard(
          key: ValueKey('routine-${routine.id}'),
          routine: routine,
          isFirst: index == 0,
          isLast: index == _routines.length - 1,
          onTap: () => _onRoutineTapped(routine),
          onAction: (action) => _onAction(action, routine, index),
        );
      },
    );
  }
}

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
    required this.onAction,
  });

  final Routine routine;
  final bool isFirst;
  final bool isLast;
  final VoidCallback onTap;
  final ValueChanged<_RoutineAction> onAction;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final palette = AppPalette.of(context);
    final theme = Theme.of(context);
    final reminder = routine.reminder;

    final timed = routine.totalTimedSeconds;
    final summary = timed > 0
        ? '${l.stepCount(routine.steps.length)} · ${formatDurationShort(timed)}'
        : l.stepCount(routine.steps.length);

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
                      summary,
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(color: palette.neutralStatus),
                    ),
                    if (reminder != null) ...[
                      const SizedBox(height: 4),
                      Row(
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
                              style: theme.textTheme.bodySmall
                                  ?.copyWith(color: palette.neutralStatus),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              PopupMenuButton<_RoutineAction>(
                tooltip: l.homeRoutineMenu(routine.name),
                onSelected: onAction,
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: _RoutineAction.edit,
                    child: Text(l.commonEdit),
                  ),
                  PopupMenuItem(
                    value: _RoutineAction.duplicate,
                    child: Text(l.homeDuplicate),
                  ),
                  if (!isFirst)
                    PopupMenuItem(
                      value: _RoutineAction.moveUp,
                      child: Text(l.homeMoveUp),
                    ),
                  if (!isLast)
                    PopupMenuItem(
                      value: _RoutineAction.moveDown,
                      child: Text(l.homeMoveDown),
                    ),
                  PopupMenuItem(
                    value: _RoutineAction.delete,
                    child: Text(l.commonDelete),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
