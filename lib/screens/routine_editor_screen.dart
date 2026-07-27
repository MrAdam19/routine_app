import 'package:flutter/material.dart';

import '../data/routine_repository.dart';
import '../models/routine.dart';
import '../models/routine_step.dart';
import '../services/purchase_service.dart';
import '../theme/routine_icons.dart';

/// Valeur de retour spéciale du dialogue de durée : "pas de limite".
const int _noLimitSentinel = -1;

class RoutineEditorScreen extends StatefulWidget {
  const RoutineEditorScreen({
    super.key,
    required this.repository,
    required this.purchaseService,
    this.existingRoutine,
  });

  final RoutineRepository repository;
  final PurchaseService purchaseService;
  final Routine? existingRoutine;

  @override
  State<RoutineEditorScreen> createState() => _RoutineEditorScreenState();
}

class _EditableStep {
  _EditableStep({
    this.id,
    required String label,
    this.iconCodePoint,
    this.durationSeconds,
  }) : labelController = TextEditingController(text: label);

  final int? id;
  final TextEditingController labelController;
  int? iconCodePoint;
  int? durationSeconds;
}

class _RoutineEditorScreenState extends State<RoutineEditorScreen> {
  late final TextEditingController _nameController;
  late final List<_EditableStep> _steps;
  bool _saving = false;

  bool get _isNew => widget.existingRoutine == null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingRoutine;
    _nameController = TextEditingController(text: existing?.name ?? '');
    _steps = existing == null
        ? [_EditableStep(label: '')]
        : existing.steps
            .map((s) => _EditableStep(
                  id: s.id,
                  label: s.label,
                  iconCodePoint: s.iconCodePoint,
                  durationSeconds: s.durationSeconds,
                ))
            .toList();
  }

  @override
  void dispose() {
    _nameController.dispose();
    for (final step in _steps) {
      step.labelController.dispose();
    }
    super.dispose();
  }

  void _addStep() {
    setState(() => _steps.add(_EditableStep(label: '')));
  }

  void _removeStep(int index) {
    setState(() {
      final removed = _steps.removeAt(index);
      removed.labelController.dispose();
    });
  }

  void _reorderSteps(int oldIndex, int newIndex) {
    setState(() {
      final step = _steps.removeAt(oldIndex);
      _steps.insert(newIndex, step);
    });
  }

  Future<void> _pickIcon(_EditableStep step) async {
    if (!widget.purchaseService.isUnlocked) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('La personnalisation des icônes fait partie du déblocage complet.'),
        ),
      );
      return;
    }
    final chosen = await showModalBottomSheet<IconData>(
      context: context,
      showDragHandle: true,
      builder: (context) => GridView.count(
        crossAxisCount: 5,
        padding: const EdgeInsets.all(16),
        children: [
          for (final icon in kRoutineIconChoices)
            IconButton(
              icon: Icon(icon),
              onPressed: () => Navigator.of(context).pop(icon),
            ),
        ],
      ),
    );
    if (chosen != null) {
      setState(() => step.iconCodePoint = chosen.codePoint);
    }
  }

  Future<void> _pickDuration(_EditableStep step) async {
    int seconds = step.durationSeconds ?? 60;
    final result = await showDialog<int>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Durée de l\'étape'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _formatDuration(seconds),
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              Slider(
                value: seconds.toDouble(),
                min: 15,
                max: 1800,
                divisions: ((1800 - 15) / 15).round(),
                label: _formatDuration(seconds),
                onChanged: (value) {
                  setDialogState(() => seconds = value.round());
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(_noLimitSentinel),
              child: const Text('Pas de limite'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(seconds),
              child: const Text('Valider'),
            ),
          ],
        ),
      ),
    );
    if (result == null) return;
    setState(() {
      step.durationSeconds = result == _noLimitSentinel ? null : result;
    });
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    final validSteps = _steps.where((s) => s.labelController.text.trim().isNotEmpty).toList();

    if (name.isEmpty || validSteps.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Donnez un nom à la routine et au moins une étape.')),
      );
      return;
    }

    setState(() => _saving = true);

    final routine = Routine(
      id: widget.existingRoutine?.id,
      name: name,
      isDemo: widget.existingRoutine?.isDemo ?? false,
      steps: [
        for (var i = 0; i < validSteps.length; i++)
          RoutineStep(
            id: validSteps[i].id,
            routineId: widget.existingRoutine?.id ?? 0,
            label: validSteps[i].labelController.text.trim(),
            iconCodePoint: validSteps[i].iconCodePoint,
            durationSeconds: validSteps[i].durationSeconds,
            orderIndex: i,
          ),
      ],
    );

    if (_isNew) {
      await widget.repository.createRoutine(routine);
    } else {
      await widget.repository.updateRoutine(routine);
    }

    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isNew ? 'Nouvelle routine' : 'Modifier la routine'),
        actions: [
          IconButton(
            icon: _saving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.check),
            onPressed: _saving ? null : _save,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Nom de la routine',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 24),
          Text('Étapes', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 8),
          ReorderableListView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            onReorderItem: _reorderSteps,
            children: [
              for (var i = 0; i < _steps.length; i++)
                _StepEditorRow(
                  key: ValueKey(_steps[i]),
                  step: _steps[i],
                  onPickIcon: () => _pickIcon(_steps[i]),
                  onPickDuration: () => _pickDuration(_steps[i]),
                  onDelete: () => _removeStep(i),
                  onChanged: () => setState(() {}),
                ),
            ],
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _addStep,
            icon: const Icon(Icons.add),
            label: const Text('Ajouter une étape'),
          ),
        ],
      ),
    );
  }
}

class _StepEditorRow extends StatelessWidget {
  const _StepEditorRow({
    super.key,
    required this.step,
    required this.onPickIcon,
    required this.onPickDuration,
    required this.onDelete,
    required this.onChanged,
  });

  final _EditableStep step;
  final VoidCallback onPickIcon;
  final VoidCallback onPickDuration;
  final VoidCallback onDelete;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          children: [
            const Icon(Icons.drag_handle),
            IconButton(
              icon: Icon(iconForCodePoint(step.iconCodePoint)),
              onPressed: onPickIcon,
            ),
            Expanded(
              child: TextField(
                controller: step.labelController,
                decoration: const InputDecoration(
                  hintText: 'Nom de l\'étape',
                  border: InputBorder.none,
                ),
                onChanged: (_) => onChanged(),
              ),
            ),
            TextButton(
              onPressed: onPickDuration,
              child: Text(
                step.durationSeconds == null ? 'Pas de limite' : _formatDuration(step.durationSeconds!),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}

String _formatDuration(int seconds) {
  final minutes = seconds ~/ 60;
  final remainingSeconds = seconds % 60;
  if (minutes == 0) return '${remainingSeconds}s';
  if (remainingSeconds == 0) return '${minutes}min';
  return '${minutes}min ${remainingSeconds}s';
}
