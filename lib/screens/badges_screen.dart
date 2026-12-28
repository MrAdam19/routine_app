import 'package:flutter/material.dart';

import '../data/routine_repository.dart';
import '../l10n/app_localizations.dart';
import '../models/badge.dart';
import '../theme/app_theme.dart';
import '../util/formatters.dart';
import '../widgets/icon_tile.dart';
import '../widgets/readable_padding.dart';

/// Vitrine de tout le catalogue de badges. Un badge non débloqué se décrit
/// par un fait neutre ("après N routines complétées"), jamais par un
/// cadenas, une couleur d'alerte ou un compte à rebours — même esprit que
/// `history_screen.dart` : pas de mécanique qui ferait sentir un manque.
class BadgesScreen extends StatefulWidget {
  const BadgesScreen({super.key, required this.repository});

  final RoutineRepository repository;

  @override
  State<BadgesScreen> createState() => _BadgesScreenState();
}

class _BadgesData {
  const _BadgesData(this.unlocked, this.completedCount);

  final Map<String, DateTime> unlocked;
  final int completedCount;
}

class _BadgesScreenState extends State<BadgesScreen> {
  late Future<_BadgesData> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<_BadgesData> _load() async {
    final unlocked = await widget.repository.getUnlockedBadges();
    final count = await widget.repository.countCompletedRuns();
    return _BadgesData(unlocked, count);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.badgesTitle)),
      body: FutureBuilder<_BadgesData>(
        future: _future,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final data = snapshot.data!;
          return ReadablePadding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 32),
            builder: (context, padding) => ListView.builder(
            padding: padding,
            itemCount: kBadgeCatalog.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: Text(
                    l.badgesSummary(data.completedCount),
                    key: const ValueKey('badges-summary'),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppPalette.of(context).neutralStatus,
                        ),
                  ),
                );
              }
              final badge = kBadgeCatalog[index - 1];
              return _BadgeTile(
                badge: badge,
                unlockedAt: data.unlocked[badge.key],
              );
            },
            ),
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
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final palette = AppPalette.of(context);
    final unlockedAt = this.unlockedAt;
    final isUnlocked = unlockedAt != null;

    return Card(
      // Un badge à venir reste posé sur le fond, sans carte : présent, mais
      // en retrait.
      color: isUnlocked ? null : Colors.transparent,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: IconTile(icon: badge.icon, muted: !isUnlocked),
        title: Text(
          badge.title(l),
          style: theme.textTheme.titleMedium?.copyWith(
            color: isUnlocked ? null : palette.neutralStatus,
          ),
        ),
        subtitle: Text(
          isUnlocked
              ? badge.description(l)
              : l.badgeLockedHint(badge.threshold),
        ),
        trailing: isUnlocked
            ? Text(
                formatShortDate(context, unlockedAt),
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: palette.neutralStatus),
              )
            : null,
      ),
    );
  }
}
