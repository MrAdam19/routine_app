import 'package:flutter/material.dart';

import '../data/routine_templates.dart';
import '../l10n/app_localizations.dart';
import '../models/reminder.dart';
import '../models/routine.dart';
import '../models/routine_step.dart';
import '../services/app_services.dart';
import '../theme/app_theme.dart';
import '../theme/routine_icons.dart';
import '../util/formatters.dart';
import '../widgets/duration_picker.dart';
import '../widgets/icon_picker.dart';
import '../widgets/icon_tile.dart';

class RoutineEditorScreen extends StatefulWidget {
  const RoutineEditorScreen({
    super.key,
    required this.services,
    this.existingRoutine,
  });

  final AppServices services;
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
  final FocusNode focusNode = FocusNode();
  int? iconCodePoint;
  int? durationSeconds;

  void dispose() {
    labelController.dispose();
    focusNode.dispose();
  }
}

class _RoutineEditorScreenState extends State<RoutineEditorScreen> {
  late final TextEditingController _nameController;
  late List<_EditableStep> _steps;
  int? _iconCodePoint;

  bool _reminderEnabled = false;
  int _reminderMinutes = 8 * 60;
  Set<int> _reminderDays = RoutineReminder.allWeekdays;
  bool _notificationsDenied = false;

  bool _saving = false;
  bool _showNameError = false;
  late String _initialSignature;

  bool get _isNew => widget.existingRoutine == null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingRoutine;
    _nameController = TextEditingController(text: existing?.name ?? '');
    _iconCodePoint = existing?.iconCodePoint;
    _steps = existing == null || existing.steps.isEmpty
        ? [_EditableStep(label: '')]
        : existing.steps
            .map((s) => _EditableStep(
                  id: s.id,
                  label: s.label,
                  iconCodePoint: s.iconCodePoint,
                  durationSeconds: s.durationSeconds,
                ))
            .toList();

    final reminder = existing?.reminder;
    if (reminder != null) {
      _reminderEnabled = true;
      _reminderMinutes = reminder.minutesOfDay;
      _reminderDays = reminder.weekdays;
    }
    _initialSignature = _signature();
  }

  @override
  void dispose() {
    _nameController.dispose();
    for (final step in _steps) {
      step.dispose();
    }
    super.dispose();
  }

  /// Empreinte de tout ce qui serait enregistré : sert à savoir si quelque
  /// chose a changé depuis l'ouverture, pour ne demander confirmation avant
  /// de quitter que s'il y a réellement des modifications à perdre.
  String _signature() {
    final buffer = StringBuffer()
      ..write(_nameController.text.trim())
      ..write('|$_iconCodePoint|');
    for (final step in _steps) {
      final label = step.labelController.text.trim();
      if (label.isEmpty) continue;
      buffer.write('$label~${step.iconCodePoint}~${step.durationSeconds};');
    }
    if (_reminderEnabled && _reminderDays.isNotEmpty) {
      final days = _reminderDays.toList()..sort();
      buffer.write('|$_reminderMinutes@$days');
    }
    return buffer.toString();
  }

  bool get _hasChanges => _signature() != _initialSignature;

  void _addStep() {
    final step = _EditableStep(label: '');
    setState(() => _steps.add(step));
    // Le champ n'existe qu'après la prochaine frame : on lui donne le focus
    // à ce moment-là, pour enchaîner la saisie des étapes sans re-toucher
    // l'écran entre chacune.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _steps.contains(step)) step.focusNode.requestFocus();
    });
  }

  void _removeStep(_EditableStep step) {
    setState(() => _steps.remove(step));
    // Libéré après la frame : le champ de texte est encore monté tant que
    // l'arbre n'a pas été reconstruit sans lui.
    WidgetsBinding.instance.addPostFrameCallback((_) => step.dispose());
  }

  void _reorderSteps(int oldIndex, int newIndex) {
    setState(() {
      final step = _steps.removeAt(oldIndex);
      _steps.insert(newIndex, step);
    });
  }

  Future<void> _pickRoutineIcon() async {
    final chosen = await showIconPicker(
      context,
      selectedCodePoint: _iconCodePoint,
    );
    if (chosen != null) setState(() => _iconCodePoint = chosen.codePoint);
  }

  Future<void> _pickStepIcon(_EditableStep step) async {
    final chosen = await showIconPicker(
      context,
      selectedCodePoint: step.iconCodePoint,
    );
    if (chosen != null) setState(() => step.iconCodePoint = chosen.codePoint);
  }

  Future<void> _pickDuration(_EditableStep step) async {
    final choice = await showDurationPicker(
      context,
      initialSeconds: step.durationSeconds,
    );
    if (choice == null) return;
    setState(() => step.durationSeconds = choice.seconds);
  }

  Future<void> _pickTemplate() async {
    final languageCode = Localizations.localeOf(context).languageCode;
    final template = await showModalBottomSheet<RoutineTemplate>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _TemplateSheet(languageCode: languageCode),
    );
    if (template == null || !mounted) return;

    // Le modèle remplace tout : si quelque chose a déjà été saisi, on
    // demande avant de l'écraser.
    if (_hasChanges) {
      final l = AppLocalizations.of(context);
      final replace = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l.editorTemplateReplaceTitle),
          content: Text(l.editorTemplateReplaceBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l.commonCancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l.editorTemplateReplaceConfirm),
            ),
          ],
        ),
      );
      if (replace != true || !mounted) return;
    }

    final routine = template.toRoutine(languageCode);
    final oldSteps = _steps;
    setState(() {
      _nameController.text = routine.name;
      _iconCodePoint = routine.iconCodePoint;
      _showNameError = false;
      _steps = [
        for (final step in routine.steps)
          _EditableStep(
            label: step.label,
            iconCodePoint: step.iconCodePoint,
            durationSeconds: step.durationSeconds,
          ),
      ];
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final step in oldSteps) {
        step.dispose();
      }
    });
  }

  Future<void> _setReminderEnabled(bool enabled) async {
    setState(() {
      _reminderEnabled = enabled;
      if (enabled && _reminderDays.isEmpty) {
        _reminderDays = RoutineReminder.allWeekdays;
      }
    });
    if (!enabled) return;
    // La permission n'est demandée qu'ici, au moment où elle sert — jamais
    // au lancement de l'app.
    final granted = await widget.services.reminders.requestPermission();
    if (mounted) setState(() => _notificationsDenied = !granted);
  }

  Future<void> _pickReminderTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: _reminderMinutes ~/ 60,
        minute: _reminderMinutes % 60,
      ),
    );
    if (picked == null) return;
    setState(() => _reminderMinutes = picked.hour * 60 + picked.minute);
  }

  void _toggleReminderDay(int weekday) {
    setState(() {
      final days = {..._reminderDays};
      if (!days.remove(weekday)) days.add(weekday);
      _reminderDays = days;
    });
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    final name = _nameController.text.trim();
    final validSteps =
        _steps.where((s) => s.labelController.text.trim().isNotEmpty).toList();

    if (name.isEmpty || validSteps.isEmpty) {
      setState(() => _showNameError = name.isEmpty);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l.editorValidationMessage)));
      return;
    }

    setState(() => _saving = true);

    final existing = widget.existingRoutine;
    final routine = Routine(
      id: existing?.id,
      name: name,
      isDemo: existing?.isDemo ?? false,
      orderIndex: existing?.orderIndex ?? 0,
      iconCodePoint: _iconCodePoint,
      reminder: _reminderEnabled && _reminderDays.isNotEmpty
          ? RoutineReminder(
              minutesOfDay: _reminderMinutes,
              weekdays: _reminderDays,
            )
          : null,
      steps: [
        for (var i = 0; i < validSteps.length; i++)
          RoutineStep(
            id: validSteps[i].id,
            routineId: existing?.id ?? 0,
            label: validSteps[i].labelController.text.trim(),
            iconCodePoint: validSteps[i].iconCodePoint,
            durationSeconds: validSteps[i].durationSeconds,
            orderIndex: i,
          ),
      ],
    );

    if (_isNew) {
      await widget.services.repository.createRoutine(routine);
    } else {
      await widget.services.repository.updateRoutine(routine);
    }

    if (!mounted) return;
    // Plus rien à perdre : la garde de sortie doit laisser passer.
    _initialSignature = _signature();
    Navigator.of(context).pop();
  }

  Future<void> _confirmDiscard() async {
    final l = AppLocalizations.of(context);
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.editorDiscardTitle),
        content: Text(l.editorDiscardBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l.editorDiscardConfirm),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l.editorDiscardKeepEditing),
          ),
        ],
      ),
    );
    if (discard == true && mounted) {
      _initialSignature = _signature();
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final palette = AppPalette.of(context);

    final filledSteps = _steps
        .where((s) => s.labelController.text.trim().isNotEmpty)
        .toList();
    var timedSeconds = 0;
    var timedStepCount = 0;
    for (final step in filledSteps) {
      final duration = step.durationSeconds ?? 0;
      if (duration > 0) {
        timedSeconds += duration;
        timedStepCount++;
      }
    }
    final summary = formatRoutineSummary(
      l,
      stepCount: filledSteps.length,
      timedStepCount: timedStepCount,
      timedSeconds: timedSeconds,
    );

    return PopScope(
      canPop: !_hasChanges || _saving,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmDiscard();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_isNew ? l.editorTitleNew : l.editorTitleEdit),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: _saving
                  ? const Padding(
                      padding: EdgeInsets.all(14),
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : TextButton(
                      key: const ValueKey('editor-save'),
                      onPressed: _save,
                      child: Text(l.commonSave),
                    ),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 48),
          children: [
            if (_isNew) ...[
              OutlinedButton.icon(
                onPressed: _pickTemplate,
                icon: const Icon(Icons.auto_awesome_outlined),
                label: Text(l.editorUseTemplate),
              ),
              const SizedBox(height: 16),
            ],
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Tooltip(
                    message: l.editorRoutineIcon,
                    child: InkResponse(
                      key: const ValueKey('routine-icon-button'),
                      onTap: _pickRoutineIcon,
                      radius: 30,
                      child: IconTile(
                        icon: iconForCodePoint(
                          _iconCodePoint,
                          fallback: kDefaultRoutineIcon,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    key: const ValueKey('routine-name-field'),
                    controller: _nameController,
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.next,
                    maxLength: 60,
                    decoration: InputDecoration(
                      labelText: l.editorNameLabel,
                      counterText: '',
                      errorText: _showNameError ? l.editorNameRequired : null,
                    ),
                    onChanged: (_) => setState(() => _showNameError = false),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            // Wrap plutôt que Row : avec une grande police, le résumé passe
            // sous le titre au lieu de déborder.
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.end,
              spacing: 12,
              runSpacing: 2,
              children: [
                Text(
                  l.editorStepsTitle,
                  style: theme.textTheme.headlineSmall,
                ),
                Text(
                  summary,
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: palette.neutralStatus),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ReorderableListView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              buildDefaultDragHandles: false,
              onReorderItem: _reorderSteps,
              proxyDecorator: (child, index, animation) => Material(
                color: Colors.transparent,
                child: child,
              ),
              children: [
                for (var i = 0; i < _steps.length; i++)
                  _StepEditorRow(
                    key: ObjectKey(_steps[i]),
                    index: i,
                    step: _steps[i],
                    onPickIcon: () => _pickStepIcon(_steps[i]),
                    onPickDuration: () => _pickDuration(_steps[i]),
                    onDelete: () => _removeStep(_steps[i]),
                    onChanged: () => setState(() {}),
                    onSubmitted: i == _steps.length - 1 ? _addStep : null,
                  ),
              ],
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _addStep,
              icon: const Icon(Icons.add),
              label: Text(l.editorAddStep),
            ),
            const SizedBox(height: 32),
            Text(l.editorReminderTitle, style: theme.textTheme.headlineSmall),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    key: const ValueKey('reminder-switch'),
                    value: _reminderEnabled,
                    onChanged: _setReminderEnabled,
                    title: Text(l.editorReminderSwitch),
                    subtitle: Text(l.editorReminderHint),
                  ),
                  if (_reminderEnabled) ...[
                    const Divider(),
                    ListTile(
                      key: const ValueKey('reminder-time'),
                      leading: const Icon(Icons.schedule),
                      title: Text(l.editorReminderTime),
                      trailing: Text(
                        MaterialLocalizations.of(context).formatTimeOfDay(
                          TimeOfDay(
                            hour: _reminderMinutes ~/ 60,
                            minute: _reminderMinutes % 60,
                          ),
                          alwaysUse24HourFormat:
                              MediaQuery.alwaysUse24HourFormatOf(context),
                        ),
                        style: theme.textTheme.titleMedium,
                      ),
                      onTap: _pickReminderTime,
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 6,
                        children: [
                          for (var day = DateTime.monday;
                              day <= DateTime.sunday;
                              day++)
                            Semantics(
                              label: weekdayFullName(context, day),
                              child: FilterChip(
                                key: ValueKey('reminder-day-$day'),
                                label: ExcludeSemantics(
                                  child: Text(weekdayShortName(context, day)),
                                ),
                                selected: _reminderDays.contains(day),
                                showCheckmark: false,
                                onSelected: (_) => _toggleReminderDay(day),
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (_reminderDays.isEmpty)
                      _ReminderNote(text: l.editorReminderNoDays),
                    if (_notificationsDenied)
                      _ReminderNote(text: l.editorReminderDenied),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReminderNote extends StatelessWidget {
  const _ReminderNote({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Text(
        text,
        style: Theme.of(context)
            .textTheme
            .bodySmall
            ?.copyWith(color: AppPalette.of(context).neutralStatus),
      ),
    );
  }
}

class _StepEditorRow extends StatelessWidget {
  const _StepEditorRow({
    super.key,
    required this.index,
    required this.step,
    required this.onPickIcon,
    required this.onPickDuration,
    required this.onDelete,
    required this.onChanged,
    required this.onSubmitted,
  });

  final int index;
  final _EditableStep step;
  final VoidCallback onPickIcon;
  final VoidCallback onPickDuration;
  final VoidCallback onDelete;
  final VoidCallback onChanged;

  /// Appelé quand on valide le champ au clavier ; non nul uniquement sur la
  /// dernière étape, où "Entrée" ajoute l'étape suivante.
  final VoidCallback? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final palette = AppPalette.of(context);
    final duration = step.durationSeconds;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(0, 4, 0, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ReorderableDragStartListener(
                  index: index,
                  child: Tooltip(
                    message: l.editorDragStep,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Icon(
                        Icons.drag_indicator,
                        color: palette.neutralStatus,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: TextField(
                    controller: step.labelController,
                    focusNode: step.focusNode,
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: onSubmitted == null
                        ? TextInputAction.next
                        : TextInputAction.done,
                    // Un libellé long passe à la ligne au lieu d'être coupé ;
                    // la touche d'action du clavier remplace "Entrée", donc
                    // aucun retour à la ligne ne peut s'y glisser.
                    minLines: 1,
                    maxLines: 3,
                    maxLength: 80,
                    decoration: InputDecoration(
                      hintText: l.editorStepHint,
                      border: InputBorder.none,
                      counterText: '',
                    ),
                    onChanged: (_) => onChanged(),
                    onSubmitted: onSubmitted == null
                        ? null
                        : (value) {
                            if (value.trim().isNotEmpty) onSubmitted!();
                          },
                  ),
                ),
                IconButton(
                  tooltip: l.editorDeleteStep,
                  icon: const Icon(Icons.close),
                  onPressed: onDelete,
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(left: 12, right: 12),
              child: Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  ActionChip(
                    key: ValueKey('step-icon-$index'),
                    tooltip: l.editorStepIcon,
                    avatar: Icon(
                      iconForCodePoint(step.iconCodePoint),
                      size: 18,
                      color: palette.iconTileForeground,
                    ),
                    label: Text(l.editorIconChip),
                    onPressed: onPickIcon,
                  ),
                  ActionChip(
                    key: ValueKey('step-duration-$index'),
                    avatar: Icon(
                      duration == null
                          ? Icons.all_inclusive
                          : Icons.timer_outlined,
                      size: 18,
                      color: palette.iconTileForeground,
                    ),
                    label: Text(
                      duration == null
                          ? l.durationNoLimit
                          : formatDurationShort(duration),
                    ),
                    onPressed: onPickDuration,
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

class _TemplateSheet extends StatelessWidget {
  const _TemplateSheet({required this.languageCode});

  final String languageCode;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      minChildSize: 0.4,
      maxChildSize: 0.92,
      builder: (context, scrollController) => ListView(
        controller: scrollController,
        padding: const EdgeInsets.fromLTRB(8, 0, 8, 24),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
            child: Text(
              l.templatesTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(l.templatesHint),
          ),
          for (final template in kRoutineTemplates)
            ListTile(
              key: ValueKey('template-${template.key}'),
              leading: IconTile(icon: template.icon, size: 40),
              title: Text(template.name(languageCode)),
              subtitle: Text(l.stepCount(template.steps.length)),
              onTap: () => Navigator.of(context).pop(template),
            ),
        ],
      ),
    );
  }
}
