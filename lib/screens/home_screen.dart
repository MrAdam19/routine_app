import 'package:flutter/material.dart';

import '../data/active_run_store.dart';
import '../data/routine_repository.dart';
import '../models/routine.dart';
import '../services/purchase_service.dart';
import 'history_screen.dart';
import 'routine_editor_screen.dart';
import 'routine_player_screen.dart';

const int kFreeRoutineLimit = 3;

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.repository,
    required this.purchaseService,
    required this.activeRunStore,
  });

  final RoutineRepository repository;
  final PurchaseService purchaseService;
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
    widget.purchaseService.addListener(_onPurchaseChanged);
    _reload();
  }

  @override
  void dispose() {
    widget.purchaseService.removeListener(_onPurchaseChanged);
    super.dispose();
  }

  void _onPurchaseChanged() {
    if (mounted) setState(() {});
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
          purchaseService: widget.purchaseService,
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
    final unlocked = widget.purchaseService.isUnlocked;
    if (!unlocked && _routines.length >= kFreeRoutineLimit) {
      await _showPaywall();
      return;
    }
    await _editRoutine(null);
  }

  Future<void> _showPaywall() async {
    await showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (context) {
        final product = widget.purchaseService.product;
        final priceLabel = product?.price ?? '5\$';
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Débloquer routines illimitées',
                style: Theme.of(context).textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              const Text(
                'Les 3 routines de démo restent gratuites pour toujours. '
                'Un achat unique — pas d\'abonnement — débloque un nombre '
                'illimité de routines et la personnalisation des icônes.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: widget.purchaseService.product == null
                    ? null
                    : () async {
                        await widget.purchaseService.buy();
                        if (context.mounted) Navigator.of(context).pop();
                      },
                child: Text('Débloquer — $priceLabel'),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () async {
                  await widget.purchaseService.restorePurchases();
                },
                child: const Text('Restaurer un achat déjà effectué'),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes routines'),
        actions: [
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
