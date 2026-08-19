import 'package:flutter/material.dart';

import '../data/active_run_store.dart';
import '../data/routine_repository.dart';
import '../models/routine.dart';
import 'badges_screen.dart';
import 'history_screen.dart';
import 'routine_editor_screen.dart';
import 'routine_player_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.repository,
    required this.activeRunStore,
  });

  final RoutineRepository repository;
  final ActiveRunStore activeRunStore;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Routine> _routines = [];
  ActiveRunState? _pausedRun;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    setState(() => _loading = true);
    final routines = await widget.repository.getAllRoutines();
    final pausedRun = await widget.activeRunStore.load();
    if (!mounted) return;
    setState(() {
      _routines = routines;
      _pausedRun = pausedRun;
      _loading = false;
    });
  }

  Future<void> _openRoutine(Routine routine, {bool resume = false}) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => RoutinePlayerScreen(
          routine: routine,
          repository: widget.repository,
          activeRunStore: widget.activeRunStore,
          resumeFromPause: resume,
        ),
      ),
    );
    _reload();
  }

  Future<void> _editRoutine(Routine? routine) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => RoutineEditorScreen(
          repository: widget.repository,
          existingRoutine: routine,
        ),
      ),
    );
    _reload();
  }

  Future<void> _confirmDelete(Routine routine) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer cette routine ?'),
        content: Text('« ${routine.name} » sera définitivement supprimée.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirmed == true && routine.id != null) {
      await widget.repository.deleteRoutine(routine.id!);
      _reload();
    }
  }

  Future<void> _onAddPressed() async {
    await _editRoutine(null);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes routines'),
        actions: [
          IconButton(
            tooltip: 'Badges',
            icon: const Icon(Icons.emoji_events_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => BadgesScreen(repository: widget.repository),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Historique',
            icon: const Icon(Icons.history),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => HistoryScreen(repository: widget.repository),
              ),
            ),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _reload,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                children: [
                  if (_pausedRun != null) _PausedBanner(
                    state: _pausedRun!,
                    onResume: () {
                      final routine = _routines.firstWhere(
                        (r) => r.id == _pausedRun!.routineId,
                        orElse: () => Routine(id: _pausedRun!.routineId, name: _pausedRun!.routineName),
                      );
                      _openRoutine(routine, resume: true);
                    },
                  ),
                  if (_routines.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(top: 64),
                      child: Text(
                        'Aucune routine pour le moment.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  for (final routine in _routines)
                    _RoutineCard(
                      routine: routine,
                      onTap: () => _openRoutine(routine),
                      onEdit: () => _editRoutine(routine),
                      onDelete: () => _confirmDelete(routine),
                    ),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _onAddPressed,
        icon: const Icon(Icons.add),
        label: const Text('Nouvelle routine'),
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
    return Card(
      color: Theme.of(context).colorScheme.primaryContainer,
      child: ListTile(
        leading: const Icon(Icons.pause_circle_outline),
        title: Text('En pause : ${state.routineName}'),
        subtitle: const Text('Reprendre exactement où vous en étiez'),
        trailing: FilledButton(
          onPressed: onResume,
          child: const Text('Reprendre'),
        ),
      ),
    );
  }
}

class _RoutineCard extends StatelessWidget {
  const _RoutineCard({
    required this.routine,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  final Routine routine;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: onTap,
        title: Text(routine.name),
        subtitle: Text('${routine.steps.length} étape(s)'),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'edit') onEdit();
            if (value == 'delete') onDelete();
          },
          itemBuilder: (context) => const [
            PopupMenuItem(value: 'edit', child: Text('Modifier')),
            PopupMenuItem(value: 'delete', child: Text('Supprimer')),
          ],
        ),
      ),
    );
  }
}
