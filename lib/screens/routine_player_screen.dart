import 'dart:async';
import 'dart:math' show pi;

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/active_run_store.dart';
import '../data/routine_repository.dart';
import '../models/badge.dart';
import '../models/routine.dart';
import '../models/routine_run.dart';
import '../theme/app_theme.dart';
import '../theme/routine_icons.dart';

/// Le cœur du produit : une seule étape visible à la fois, un seul bouton
/// pour avancer. Le minuteur (s'il existe) ne force jamais la transition —
/// il ne fait que jouer le signal doux quand le temps est écoulé ; c'est
/// toujours l'utilisateur qui appuie sur "Étape suivante".
class RoutinePlayerScreen extends StatefulWidget {
  const RoutinePlayerScreen({
    super.key,
    required this.routine,
    required this.repository,
    required this.activeRunStore,
    this.resumeFromPause = false,
  });

  final Routine routine;
  final RoutineRepository repository;
  final ActiveRunStore activeRunStore;
  final bool resumeFromPause;

  @override
  State<RoutinePlayerScreen> createState() => _RoutinePlayerScreenState();
}

class _RoutinePlayerScreenState extends State<RoutinePlayerScreen> {
  int _currentIndex = 0;
  int? _remainingSeconds;
  Timer? _timer;
  late DateTime _startedAt;
  bool _finished = false;
  late final ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController =
        ConfettiController(duration: const Duration(milliseconds: 800));
    _init();
  }

  Future<void> _init() async {
    ActiveRunState? resumed;
    if (widget.resumeFromPause) {
      resumed = await widget.activeRunStore.load();
      if (resumed != null && resumed.routineId != widget.routine.id) {
        resumed = null; // état en pause d'une autre routine : on l'ignore
      }
    }

    if (resumed != null) {
      _currentIndex =
          resumed.stepIndex.clamp(0, widget.routine.steps.length - 1);
      _remainingSeconds = resumed.remainingSeconds;
      _startedAt = resumed.startedAt;
    } else {
      _currentIndex = 0;
      _startedAt = DateTime.now();
      _remainingSeconds = widget.routine.steps[_currentIndex].durationSeconds;
    }

    if (mounted) setState(() {});
    _startTimerIfNeeded();
  }

  bool get _isLastStep => _currentIndex == widget.routine.steps.length - 1;

  void _startTimerIfNeeded() {
    _timer?.cancel();
    final step = widget.routine.steps[_currentIndex];
    if (step.durationSeconds == null) return;
    _remainingSeconds ??= step.durationSeconds;

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds == null || _remainingSeconds! <= 0) {
        timer.cancel();
        if (_remainingSeconds != null && _remainingSeconds! <= 0) return;
        return;
      }
      setState(() => _remainingSeconds = _remainingSeconds! - 1);
      if (_remainingSeconds == 0) {
        _playTransitionSignal();
      }
    });
  }

  void _playTransitionSignal() {
    HapticFeedback.mediumImpact();
    SystemSound.play(SystemSoundType.click);
  }

  Future<void> _persistPausedState() async {
    await widget.activeRunStore.save(
      ActiveRunState(
        routineId: widget.routine.id!,
        routineName: widget.routine.name,
        stepIndex: _currentIndex,
        remainingSeconds: _remainingSeconds,
        startedAt: _startedAt,
      ),
    );
  }

  Future<void> _goToNextStep() async {
    _playTransitionSignal();
    _timer?.cancel();

    if (_isLastStep) {
      await _completeRoutine();
      return;
    }

    setState(() {
      _currentIndex += 1;
      _remainingSeconds = widget.routine.steps[_currentIndex].durationSeconds;
    });
    _startTimerIfNeeded();
    await _persistPausedState();
  }

  Future<void> _completeRoutine() async {
    _timer?.cancel();
    await widget.activeRunStore.clear();
    final badge = await widget.repository.insertRunAndCheckBadge(
      RoutineRun(
        routineId: widget.routine.id!,
        routineName: widget.routine.name,
        startedAt: _startedAt,
        endedAt: DateTime.now(),
        status: RunStatus.completed,
      ),
    );
    if (!mounted) return;
    setState(() => _finished = true);

    if (badge != null) {
      await _showBadgeUnlockedDialog(badge);
    } else {
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Routine terminée'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('« ${widget.routine.name} » est terminée.'),
              const SizedBox(height: 20),
              const _CelebrationIcon(
                icon: Icons.check_circle,
                color: AppColors.sageDark,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
    if (mounted) Navigator.of(context).pop();
  }

  /// Affiche la dialog "Routine terminée" enrichie du badge débloqué, avec
  /// des confettis. Les confettis doivent vivre dans une `OverlayEntry`
  /// insérée *après* celle de la dialog (donc par-dessus) : une dialog
  /// (`showDialog`) pousse sa propre barrière opaque sur l'`Overlay` racine,
  /// qui masquerait entièrement des confettis placés dans l'arbre de widgets
  /// de l'écran lui-même, en dessous de cette barrière.
  Future<void> _showBadgeUnlockedDialog(RoutineBadge badge) async {
    final overlay = Overlay.of(context, rootOverlay: true);
    final dialogFuture = showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Routine terminée'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('« ${widget.routine.name} » est terminée.'),
            const SizedBox(height: 20),
            _CelebrationIcon(icon: badge.icon, color: AppColors.sageDark),
            const SizedBox(height: 8),
            Text(
              badge.title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 4),
            Text(badge.description, textAlign: TextAlign.center),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );

    late final OverlayEntry confettiEntry;
    confettiEntry = OverlayEntry(
      builder: (_) => IgnorePointer(
        child: Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: 1,
            height: 1,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirection: pi / 2,
              numberOfParticles: 24,
              maxBlastForce: 12,
              minBlastForce: 6,
              emissionFrequency: 0,
              gravity: 0.4,
              colors: const [
                AppColors.sage,
                AppColors.sageDark,
                AppColors.ink,
              ],
            ),
          ),
        ),
      ),
    );
    overlay.insert(confettiEntry);
    _confettiController.play();

    await dialogFuture;
    confettiEntry.remove();
  }

  Future<void> _pause() async {
    _timer?.cancel();
    await _persistPausedState();
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _finishLater() async {
    _timer?.cancel();
    await _persistPausedState();
    await widget.repository.insertRun(
      RoutineRun(
        routineId: widget.routine.id!,
        routineName: widget.routine.name,
        startedAt: _startedAt,
        endedAt: DateTime.now(),
        status: RunStatus.interrupted,
      ),
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.routine.steps.isEmpty || _finished) {
      return const Scaffold(body: SizedBox.shrink());
    }

    final step = widget.routine.steps[_currentIndex];
    final hasTimer = step.durationSeconds != null;
    final progress = hasTimer && step.durationSeconds! > 0
        ? 1 - ((_remainingSeconds ?? 0) / step.durationSeconds!)
        : 0.0;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _pause();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.routine.name),
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: _pause,
          ),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Text(
                  'Étape ${_currentIndex + 1} sur ${widget.routine.steps.length}',
                  style: const TextStyle(color: Colors.black45),
                ),
                const Spacer(flex: 2),
                Icon(iconForCodePoint(step.iconCodePoint), size: 96),
                const SizedBox(height: 24),
                Text(
                  step.label,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 32),
                if (hasTimer)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: progress.clamp(0.0, 1.0),
                      minHeight: 10,
                    ),
                  ),
                const Spacer(flex: 3),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _goToNextStep,
                    child: Text(_isLastStep ? 'Terminer' : 'Étape suivante'),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextButton(onPressed: _pause, child: const Text('Pause')),
                    TextButton(
                        onPressed: _finishLater,
                        child: const Text('Terminer plus tard')),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Petite animation "pop" jouée à chaque routine terminée, badge ou pas —
/// volontairement discrète (pas de particules, juste l'icône qui rebondit
/// une fois à l'apparition) pour ne pas surstimuler avec un effet plein à
/// chaque passage. Les confettis restent réservés au déblocage d'un badge,
/// voir _showBadgeUnlockedDialog ci-dessus.
class _CelebrationIcon extends StatefulWidget {
  const _CelebrationIcon({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  State<_CelebrationIcon> createState() => _CelebrationIconState();
}

class _CelebrationIconState extends State<_CelebrationIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    )..forward();
    _scale = CurvedAnimation(parent: _controller, curve: Curves.easeOutBack);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scale,
      child: Icon(widget.icon, size: 56, color: widget.color),
    );
  }
}
