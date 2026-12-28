import 'package:flutter/material.dart';

import '../data/routine_repository.dart';
import '../l10n/app_localizations.dart';
import '../models/routine_run.dart';
import '../theme/app_theme.dart';
import '../util/formatters.dart';
import '../widgets/readable_padding.dart';

/// "Complétée" / "Interrompue", et rien d'autre : même couleur neutre pour
/// les deux statuts, pas de rouge, pas de croix. Voir principe "aucune
/// notion de streak brisé" — revenir après une pause ne doit jamais être
/// présenté comme un échec.
///
/// L'en-tête n'affiche que des cumuls (qui ne peuvent que grandir) : aucune
/// série, aucune moyenne, aucune comparaison avec "avant".
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key, required this.repository, this.clock});

  final RoutineRepository repository;

  /// Heure courante injectable, pour des tests stables autour de minuit.
  final DateTime Function()? clock;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryData {
  const _HistoryData(this.runs, this.stats);

  final List<RoutineRun> runs;
  final HistoryStats stats;
}

class _HistoryScreenState extends State<HistoryScreen> {
  late Future<_HistoryData> _future;

  DateTime get _now => (widget.clock ?? DateTime.now)();

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<_HistoryData> _load() async {
    final runs = await widget.repository.getHistory();
    final stats = await widget.repository.getStats(now: _now);
    return _HistoryData(runs, stats);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.historyTitle)),
      body: FutureBuilder<_HistoryData>(
        future: _future,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final data = snapshot.data!;
          if (data.runs.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(l.historyEmpty, textAlign: TextAlign.center),
              ),
            );
          }
          return _HistoryList(data: data, now: _now);
        },
      ),
    );
  }
}

class _HistoryList extends StatelessWidget {
  const _HistoryList({required this.data, required this.now});

  final _HistoryData data;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    // Aplatit en une seule liste paresseuse : en-tête, puis pour chaque
    // jour un titre suivi de ses passages.
    final rows = <Widget>[_StatsHeader(stats: data.stats)];
    DateTime? currentDay;
    for (final run in data.runs) {
      final day = DateTime(run.endedAt.year, run.endedAt.month, run.endedAt.day);
      if (day != currentDay) {
        currentDay = day;
        rows.add(_DayHeader(day: day, now: now));
      }
      rows.add(_RunTile(run: run));
    }

    return ReadablePadding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 32),
      builder: (context, padding) => ListView.builder(
        padding: padding,
        itemCount: rows.length,
        itemBuilder: (context, index) => rows[index],
      ),
    );
  }
}

class _StatsHeader extends StatelessWidget {
  const _StatsHeader({required this.stats});

  final HistoryStats stats;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Stat(
              value: '${stats.completedTotal}',
              label: l.historyStatTotal(stats.completedTotal),
            ),
            _Stat(
              value: '${stats.completedLast7Days}',
              label: l.historyStatWeek,
            ),
            if (stats.activeSecondsTotal >= 60)
              _Stat(
                value: formatDurationShort(
                  (stats.activeSecondsTotal ~/ 60) * 60,
                ),
                label: l.historyStatTime,
              ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: MergeSemantics(
        child: Column(
          children: [
            Text(
              value,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall
                  ?.copyWith(color: theme.colorScheme.primary),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: AppPalette.of(context).neutralStatus),
            ),
          ],
        ),
      ),
    );
  }
}

class _DayHeader extends StatelessWidget {
  const _DayHeader({required this.day, required this.now});

  final DateTime day;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
      child: Semantics(
        header: true,
        child: Text(
          formatDayHeader(context, day, now: now),
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
    );
  }
}

class _RunTile extends StatelessWidget {
  const _RunTile({required this.run});

  final RoutineRun run;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final palette = AppPalette.of(context);
    final status = run.status == RunStatus.completed
        ? l.historyCompleted
        : l.historyInterrupted;

    final time = formatTimeOfDay(context, run.endedAt);
    final active = run.activeSeconds;
    final subtitle = active != null && active >= 60
        ? '$time · ${formatDurationShort((active ~/ 60) * 60)}'
        : time;

    return ListTile(
      title: Text(run.routineName),
      subtitle: Text(subtitle),
      trailing: Text(
        status,
        style: Theme.of(context)
            .textTheme
            .bodyMedium
            ?.copyWith(color: palette.neutralStatus),
      ),
    );
  }
}
