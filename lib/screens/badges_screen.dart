import 'package:flutter/material.dart';

import '../data/routine_repository.dart';
import '../models/badge.dart';
import '../theme/app_theme.dart';

/// Vitrine de tout le catalogue de badges. Un badge non débloqué se décrit
/// par un fait neutre ("débloqué à la Nᵉ routine complétée"), jamais par un
/// cadenas, une couleur d'alerte ou un compte à rebours — même esprit que
/// `history_screen.dart` : pas de mécanique qui ferait sentir un manque.
class BadgesScreen extends StatefulWidget {
  const BadgesScreen({super.key, required this.repository});

  final RoutineRepository repository;

  @override
  State<BadgesScreen> createState() => _BadgesScreenState();
}

class _BadgesScreenState extends State<BadgesScreen> {
  late Future<Map<String, DateTime>> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.repository.getUnlockedBadges();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Badges')),
      body: FutureBuilder<Map<String, DateTime>>(
        future: _future,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final unlocked = snapshot.data!;
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: kBadgeCatalog.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final badge = kBadgeCatalog[index];
              final unlockedAt = unlocked[badge.key];
              return _BadgeTile(badge: badge, unlockedAt: unlockedAt);
            },
          );
        },
      ),
    );
  }
}

class _BadgeTile extends StatelessWidget {
  const _BadgeTile({required this.badge, required this.unlockedAt});

  final RoutineBadge badge;
  final DateTime? unlockedAt;

  @override
  Widget build(BuildContext context) {
    final isUnlocked = unlockedAt != null;
    final iconColor = isUnlocked ? AppColors.sageDark : AppColors.neutralStatus;

    return ListTile(
      leading: Icon(badge.icon, size: 32, color: iconColor),
      title: Text(
        badge.title,
        style: TextStyle(color: isUnlocked ? AppColors.ink : AppColors.neutralStatus),
      ),
      subtitle: Text(
        isUnlocked ? badge.description : 'Débloqué à la ${badge.threshold}ᵉ routine complétée.',
      ),
      trailing: isUnlocked ? Text(_formatDate(unlockedAt!)) : null,
    );
  }
}

const _months = [
  'janv.', 'févr.', 'mars', 'avr.', 'mai', 'juin',
  'juil.', 'août', 'sept.', 'oct.', 'nov.', 'déc.',
];

String _formatDate(DateTime date) {
  return '${date.day} ${_months[date.month - 1]}';
}
