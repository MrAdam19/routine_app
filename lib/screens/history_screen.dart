import 'package:flutter/material.dart';

import '../data/routine_repository.dart';
import '../models/routine_run.dart';
import '../theme/app_theme.dart';

/// "Complétée" / "Interrompue", et rien d'autre : même couleur neutre pour
/// les deux statuts, pas de rouge, pas de croix. Voir principe "aucune
/// notion de streak brisé" — revenir après une pause ne doit jamais être
/// présenté comme un échec.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key, required this.repository});

  final RoutineRepository repository;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late Future<List<RoutineRun>> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.repository.getHistory();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Historique')),
      body: FutureBuilder<List<RoutineRun>>(
        future: _future,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final runs = snapshot.data!;
          if (runs.isEmpty) {
            return const Center(child: Text('Aucun passage enregistré pour le moment.'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: runs.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final run = runs[index];
              final label = run.status == RunStatus.completed ? 'Complétée' : 'Interrompue';
              return ListTile(
                title: Text(run.routineName),
                subtitle: Text(_formatDate(run.endedAt)),
                trailing: Text(
                  label,
                  style: const TextStyle(color: AppColors.neutralStatus),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

const _months = [
  'janv.', 'févr.', 'mars', 'avr.', 'mai', 'juin',
  'juil.', 'août', 'sept.', 'oct.', 'nov.', 'déc.',
];

String _formatDate(DateTime date) {
  final day = date.day;
  final month = _months[date.month - 1];
  final hour = date.hour.toString().padLeft(2, '0');
  final minute = date.minute.toString().padLeft(2, '0');
  return '$day $month à $hour:$minute';
}
