import 'dart:async';
import 'dart:math' show pi;

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';

import '../data/active_run_store.dart';
import '../l10n/app_localizations.dart';
import '../models/badge.dart';
import '../models/routine.dart';
import '../models/routine_run.dart';
import '../models/routine_step.dart';
import '../services/app_services.dart';
import '../theme/app_theme.dart';
import '../theme/routine_icons.dart';
import '../util/formatters.dart';
import '../widgets/countdown_ring.dart';
import '../widgets/icon_tile.dart';

enum _Phase { loading, running, finished }

/// Le cœur du produit : une seule étape visible à la fois, un seul bouton
/// pour avancer. Le minuteur (s'il existe) ne force jamais la transition —
/// il ne fait que jouer le signal doux quand le temps est écoulé ; c'est
/// toujours l'utilisateur qui appuie sur "Étape suivante".
class RoutinePlayerScreen extends StatefulWidget {
  const RoutinePlayerScreen({
    super.key,
    required this.routine,
    required this.services,
    this.resumeFromPause = false,
  });

  final Routine routine;
  final AppServices services;
  final bool resumeFromPause;

  @override
  State<RoutinePlayerScreen> createState() => _RoutinePlayerScreenState();
}

class _RoutinePlayerScreenState extends State<RoutinePlayerScreen>
    with WidgetsBindingObserver {
  _Phase _phase = _Phase.loading;
  int _index = 0;

  late DateTime _startedAt;

  /// Temps déjà passé dans cette routine lors de sessions précédentes
  /// (avant une pause), et début de la session en cours : leur somme donne
  /// la durée réellement active, pauses exclues.
  int _elapsedBeforeSession = 0;
  late DateTime _sessionStartedAt;

  /// Instant où le minuteur de l'étape affichée arrive à zéro. Le temps
  /// restant est toujours recalculé depuis l'horloge — jamais décrémenté
  /// seconde par seconde — pour rester juste même si l'app passe en
  /// arrière-plan ou si un tic est retardé.
  DateTime? _deadline;
  int? _remainingSeconds;

  /// Durée servant d'échelle à l'anneau : celle de l'étape, ou davantage si
  /// l'utilisateur a ajouté du temps.
  int _ringTotalSeconds = 0;
  bool _timerSignalled = false;
  Timer? _ticker;

  /// Vrai pendant une transition asynchrone (fin, pause…) : ignore les
  /// appuis répétés, qui enregistreraient sinon deux passages.
  bool _busy = false;

  RoutineBadge? _unlockedBadge;
  int _finalActiveSeconds = 0;
  late final ConfettiController _confettiController;

  AppServices get _services => widget.services;
  List<RoutineStep> get _steps => widget.routine.steps;
  bool get _isLastStep => _index == _steps.length - 1;
  DateTime get _now => _services.clock();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _confettiController =
        ConfettiController(duration: const Duration(milliseconds: 800));
    _init();
  }

  Future<void> _init() async {
    if (_steps.isEmpty) return; // rien à dérouler : voir build()

    ActiveRunState? resumed;
    if (widget.resumeFromPause) {
      resumed = await _services.activeRunStore.load();
      if (resumed != null && resumed.routineId != widget.routine.id) {
        resumed = null; // état en pause d'une autre routine : on l'ignore
      }
    }
    if (!mounted) return;

    final now = _now;
    _sessionStartedAt = now;
    if (resumed != null) {
      _startedAt = resumed.startedAt;
      _elapsedBeforeSession = resumed.elapsedSeconds;
      // La routine a pu être modifiée pendant la pause : on borne l'index.
      _enterStep(
        resumed.stepIndex.clamp(0, _steps.length - 1),
        remainingSeconds: resumed.remainingSeconds,
      );
    } else {
      _startedAt = now;
      _enterStep(0);
    }

    setState(() => _phase = _Phase.running);
    if (_services.settings.keepScreenOn) {
      unawaited(_services.screenAwake.setEnabled(true));
    }
  }

  /// Affiche l'étape [index] et (re)lance son minuteur. [remainingSeconds]
  /// permet de reprendre un minuteur là où une pause l'avait laissé.
  void _enterStep(int index, {int? remainingSeconds}) {
    _ticker?.cancel();
    _ticker = null;
    _index = index;

    final step = _steps[index];
    if (!step.hasTimer) {
      _deadline = null;
      _remainingSeconds = null;
      _ringTotalSeconds = 0;
      _timerSignalled = false;
      return;
    }

    final duration = step.durationSeconds!;
    final remaining = remainingSeconds == null
        ? duration
        : (remainingSeconds < 0 ? 0 : remainingSeconds);
    _startTimer(remaining, ringTotal: remaining > duration ? remaining : duration);
  }

  void _startTimer(int seconds, {required int ringTotal}) {
    _ticker?.cancel();
    _ticker = null;
    _remainingSeconds = seconds;
    _ringTotalSeconds = ringTotal;
    _timerSignalled = seconds == 0;
    if (seconds == 0) {
      _deadline = null;
      return;
    }
    _deadline = _now.add(Duration(seconds: seconds));
    _ticker = Timer.periodic(const Duration(milliseconds: 250), (_) => _tick());
  }

  void _tick() {
    final deadline = _deadline;
    if (deadline == null || _phase != _Phase.running) return;

    final leftMs = deadline.difference(_now).inMilliseconds;
    final left = leftMs <= 0 ? 0 : (leftMs / 1000).ceil();
    if (left != _remainingSeconds && mounted) {
      setState(() => _remainingSeconds = left);
    }
    if (left == 0 && !_timerSignalled) {
      _timerSignalled = true;
      _ticker?.cancel();
      _ticker = null;
      _deadline = null;
      _services.feedback.timerElapsed();
    }
  }

  /// "Encore une minute" : prolonge le minuteur sans rien juger — qu'il
  /// soit déjà terminé ou encore en cours.
  void _addMinute() {
    if (_phase != _Phase.running || _busy) return;
    final remaining = (_remainingSeconds ?? 0) + 60;
    setState(() {
      _startTimer(
        remaining,
        ringTotal: remaining > _ringTotalSeconds ? remaining : _ringTotalSeconds,
      );
    });
  }

  int get _activeSeconds {
    final session = _now.difference(_sessionStartedAt).inSeconds;
    return _elapsedBeforeSession + (session < 0 ? 0 : session);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_phase != _Phase.running) return;
    if (state == AppLifecycleState.resumed) {
      // Rattrape immédiatement le temps écoulé en arrière-plan.
      _tick();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      // Si le système tue l'app pendant qu'elle est en arrière-plan, la
      // routine reste reprenable exactement ici depuis l'accueil.
      unawaited(_persistState());
    }
  }

  Future<void> _persistState() async {
    final routineId = widget.routine.id;
    if (routineId == null) return;
    // Recalcule depuis l'horloge : le dernier tic affiché peut dater.
    final deadline = _deadline;
    var remaining = _remainingSeconds;
    if (deadline != null) {
      final leftMs = deadline.difference(_now).inMilliseconds;
      remaining = leftMs <= 0 ? 0 : (leftMs / 1000).ceil();
    }
    await _services.activeRunStore.save(
      ActiveRunState(
        routineId: routineId,
        routineName: widget.routine.name,
        stepIndex: _index,
        remainingSeconds: remaining,
        startedAt: _startedAt,
        elapsedSeconds: _activeSeconds,
      ),
    );
  }

  Future<void> _goToNextStep() async {
    if (_busy || _phase != _Phase.running) return;
    if (_isLastStep) {
      await _completeRoutine();
      return;
    }
    _services.feedback.stepChanged();
    setState(() => _enterStep(_index + 1));
    await _persistState();
  }

  Future<void> _goToPreviousStep() async {
    if (_busy || _phase != _Phase.running || _index == 0) return;
    _services.feedback.stepChanged();
    setState(() => _enterStep(_index - 1));
    await _persistState();
  }

  Future<void> _completeRoutine() async {
    _busy = true;
    _ticker?.cancel();
    _ticker = null;
    final activeSeconds = _activeSeconds;

    await _services.activeRunStore.clear();
    final badge = await _services.repository.insertRunAndCheckBadge(
      RoutineRun(
        routineId: widget.routine.id!,
        routineName: widget.routine.name,
        startedAt: _startedAt,
        endedAt: _now,
        status: RunStatus.completed,
        activeSeconds: activeSeconds,
      ),
    );
    if (!mounted) return;

    setState(() {
      _phase = _Phase.finished;
      _unlockedBadge = badge;
      _finalActiveSeconds = activeSeconds;
    });
    _services.feedback.routineCompleted();
    unawaited(_services.screenAwake.setEnabled(false));

    // Confettis uniquement au déblocage d'un badge — jamais à chaque
    // routine terminée, pour rester rares — et seulement si ni les réglages
    // de l'app ni ceux du système ne demandent moins d'animations.
    if (badge != null &&
        _services.settings.celebrationsEnabled &&
        !MediaQuery.disableAnimationsOf(context)) {
      _confettiController.play();
    }
  }

  Future<void> _pause() async {
    if (_busy || _phase != _Phase.running) return;
    _busy = true;
    await _persistState();
    _ticker?.cancel();
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _finishLater() async {
    if (_busy || _phase != _Phase.running) return;
    _busy = true;
    await _persistState();
    _ticker?.cancel();
    await _services.repository.insertRun(
      RoutineRun(
        routineId: widget.routine.id!,
        routineName: widget.routine.name,
        startedAt: _startedAt,
        endedAt: _now,
        status: RunStatus.interrupted,
        activeSeconds: _activeSeconds,
      ),
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker?.cancel();
    _confettiController.dispose();
    unawaited(_services.screenAwake.setEnabled(false));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);

    if (_steps.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.routine.name)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Text(l.playerNoSteps, textAlign: TextAlign.center),
          ),
        ),
      );
    }

    switch (_phase) {
      case _Phase.loading:
        return const Scaffold(body: SizedBox.shrink());
      case _Phase.finished:
        return _FinishedView(
          routineName: widget.routine.name,
          activeSeconds: _finalActiveSeconds,
          badge: _unlockedBadge,
          confettiController: _confettiController,
        );
      case _Phase.running:
        return _buildRunning(context, l);
    }
  }

  Widget _buildRunning(BuildContext context, AppLocalizations l) {
    final theme = Theme.of(context);
    final palette = AppPalette.of(context);
    final step = _steps[_index];
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final remaining = _remainingSeconds;
    final hasTimer = remaining != null;
    final timerDone = hasTimer && remaining == 0;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _pause();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.routine.name),
          leading: IconButton(
            tooltip: l.playerPause,
            icon: const Icon(Icons.close),
            onPressed: _pause,
          ),
        ),
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                    child: Column(
                      children: [
                        _StepProgress(current: _index, total: _steps.length),
                        const SizedBox(height: 8),
                        Text(
                          l.playerStepOf(_index + 1, _steps.length),
                          style: theme.textTheme.bodyMedium
                              ?.copyWith(color: palette.neutralStatus),
                        ),
                        const Spacer(flex: 2),
                        AnimatedSwitcher(
                          duration: reduceMotion
                              ? Duration.zero
                              : const Duration(milliseconds: 250),
                          child: Column(
                            // Une clé par étape : c'est le changement d'étape
                            // qui déclenche le fondu, pas chaque seconde.
                            key: ValueKey('step-$_index'),
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CountdownRing(
                                icon: iconForCodePoint(step.iconCodePoint),
                                fractionRemaining: hasTimer && _ringTotalSeconds > 0
                                    ? remaining / _ringTotalSeconds
                                    : null,
                                animate: !reduceMotion,
                              ),
                              const SizedBox(height: 24),
                              Text(
                                step.label,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.headlineMedium,
                              ),
                              const SizedBox(height: 12),
                              if (hasTimer)
                                _TimerLine(
                                  remainingSeconds: remaining,
                                  done: timerDone,
                                  showDigits:
                                      _services.settings.showRemainingTime,
                                  onAddMinute: _addMinute,
                                ),
                            ],
                          ),
                        ),
                        const Spacer(flex: 3),
                        Row(
                          children: [
                            if (_index > 0) ...[
                              IconButton.outlined(
                                tooltip: l.playerPrevious,
                                onPressed: _goToPreviousStep,
                                icon: const Icon(Icons.arrow_back),
                                style: IconButton.styleFrom(
                                  minimumSize: const Size(60, 60),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  side: BorderSide(
                                    color: palette.track,
                                    width: 1.5,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                            ],
                            Expanded(
                              child: ElevatedButton(
                                key: const ValueKey('player-next'),
                                onPressed: _goToNextStep,
                                child: Text(
                                  _isLastStep ? l.playerFinish : l.playerNext,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          alignment: WrapAlignment.center,
                          children: [
                            TextButton(
                              onPressed: _pause,
                              child: Text(l.playerPause),
                            ),
                            TextButton(
                              onPressed: _finishLater,
                              child: Text(l.playerFinishLater),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Position dans la routine, sans jamais lister les étapes à venir : des
/// segments qui se remplissent, rien de plus.
class _StepProgress extends StatelessWidget {
  const _StepProgress({required this.current, required this.total});

  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final primary = Theme.of(context).colorScheme.primary;

    // Au-delà d'une douzaine d'étapes, les segments deviendraient des
    // points illisibles : une barre continue prend le relais.
    if (total > 12) {
      return ExcludeSemantics(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: (current + 1) / total,
            minHeight: 6,
          ),
        ),
      );
    }

    return ExcludeSemantics(
      child: Row(
        children: [
          for (var i = 0; i < total; i++)
            Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                height: 6,
                margin: EdgeInsets.only(right: i == total - 1 ? 0 : 6),
                decoration: BoxDecoration(
                  color: i <= current ? primary : palette.track,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _TimerLine extends StatelessWidget {
  const _TimerLine({
    required this.remainingSeconds,
    required this.done,
    required this.showDigits,
    required this.onAddMinute,
  });

  final int remainingSeconds;
  final bool done;
  final bool showDigits;
  final VoidCallback onAddMinute;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final palette = AppPalette.of(context);

    final String? text;
    if (done) {
      text = l.playerTimerDone;
    } else if (showDigits) {
      text = formatCountdown(remainingSeconds);
    } else {
      text = null;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (text != null)
          Semantics(
            // Un lecteur d'écran n'a pas à annoncer chaque seconde.
            liveRegion: done,
            child: Text(
              text,
              key: const ValueKey('timer-text'),
              style: (done
                      ? theme.textTheme.titleMedium
                      : theme.textTheme.headlineSmall)
                  ?.copyWith(
                color: palette.neutralStatus,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        TextButton(
          onPressed: onAddMinute,
          child: Text(l.playerAddMinute),
        ),
      ],
    );
  }
}

/// Écran de fin : un constat calme ("Routine terminée"), la durée si elle
/// est connue, et le badge éventuellement débloqué. Une petite animation
/// d'icône à chaque fois ; les confettis, eux, sont réservés aux badges.
class _FinishedView extends StatelessWidget {
  const _FinishedView({
    required this.routineName,
    required this.activeSeconds,
    required this.badge,
    required this.confettiController,
  });

  final String routineName;
  final int activeSeconds;
  final RoutineBadge? badge;
  final ConfettiController confettiController;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final palette = AppPalette.of(context);
    final scheme = theme.colorScheme;
    final badge = this.badge;

    return Scaffold(
      body: Stack(
        alignment: Alignment.topCenter,
        children: [
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                      child: Column(
                        children: [
                          const Spacer(flex: 2),
                          _CelebrationIcon(
                            icon: Icons.check_circle,
                            color: scheme.primary,
                          ),
                          const SizedBox(height: 20),
                          Text(
                            l.playerDoneTitle,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.headlineMedium,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            l.playerDoneBody(routineName),
                            textAlign: TextAlign.center,
                          ),
                          if (activeSeconds >= 60) ...[
                            const SizedBox(height: 4),
                            Text(
                              l.playerDoneDuration(
                                formatDurationShort(
                                  // À la minute près : inutile d'afficher
                                  // des secondes sur un bilan.
                                  (activeSeconds ~/ 60) * 60,
                                ),
                              ),
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyMedium
                                  ?.copyWith(color: palette.neutralStatus),
                            ),
                          ],
                          if (badge != null) ...[
                            const SizedBox(height: 28),
                            Card(
                              key: const ValueKey('badge-unlocked-card'),
                              child: Padding(
                                padding: const EdgeInsets.all(20),
                                child: Column(
                                  children: [
                                    Text(
                                      l.playerBadgeUnlocked,
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(
                                        color: palette.neutralStatus,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    IconTile(icon: badge.icon, size: 72),
                                    const SizedBox(height: 12),
                                    Text(
                                      badge.title(l),
                                      textAlign: TextAlign.center,
                                      style: theme.textTheme.headlineSmall,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      badge.description(l),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                          const Spacer(flex: 3),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              key: const ValueKey('player-done'),
                              onPressed: () => Navigator.of(context).pop(),
                              child: Text(l.playerDoneButton),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          IgnorePointer(
            child: ConfettiWidget(
              confettiController: confettiController,
              blastDirection: pi / 2,
              numberOfParticles: 24,
              maxBlastForce: 12,
              minBlastForce: 6,
              emissionFrequency: 0,
              gravity: 0.4,
              colors: const [
                AppColors.sage,
                AppColors.sageDark,
                AppColors.sageLight,
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Petite animation "pop" jouée à chaque routine terminée, badge ou pas —
/// volontairement discrète (pas de particules, juste l'icône qui rebondit
/// une fois à l'apparition) pour ne pas surstimuler avec un effet plein à
/// chaque passage. Les confettis restent réservés au déblocage d'un badge.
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
    );
    _scale = CurvedAnimation(parent: _controller, curve: Curves.easeOutBack);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller.status == AnimationStatus.dismissed) {
      if (MediaQuery.disableAnimationsOf(context)) {
        _controller.value = 1;
      } else {
        _controller.forward();
      }
    }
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
      child: Icon(widget.icon, size: 88, color: widget.color),
    );
  }
}
