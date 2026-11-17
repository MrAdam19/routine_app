import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../theme/app_theme.dart';
import '../theme/routine_icons.dart';

/// Ouvre la grille des icônes disponibles et renvoie celle choisie, ou
/// `null` si la feuille est refermée sans choix.
Future<IconData?> showIconPicker(
  BuildContext context, {
  int? selectedCodePoint,
}) {
  return showModalBottomSheet<IconData>(
    context: context,
    isScrollControlled: true,
    builder: (context) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      minChildSize: 0.35,
      maxChildSize: 0.9,
      builder: (context, scrollController) => _IconGrid(
        scrollController: scrollController,
        selectedCodePoint: selectedCodePoint,
      ),
    ),
  );
}

class _IconGrid extends StatelessWidget {
  const _IconGrid({
    required this.scrollController,
    required this.selectedCodePoint,
  });

  final ScrollController scrollController;
  final int? selectedCodePoint;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final palette = AppPalette.of(context);
    final scheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
          child: Text(
            l.iconPickerTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        Expanded(
          child: GridView.builder(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 68,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
            ),
            itemCount: kRoutineIconChoices.length,
            itemBuilder: (context, index) {
              final icon = kRoutineIconChoices[index];
              final selected = icon.codePoint == selectedCodePoint;
              return Semantics(
                button: true,
                selected: selected,
                label: l.iconPickerItem(index + 1),
                child: InkResponse(
                  key: ValueKey('icon-choice-$index'),
                  onTap: () => Navigator.of(context).pop(icon),
                  radius: 34,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: selected ? palette.iconTileBackground : null,
                      border: selected
                          ? Border.all(color: scheme.primary, width: 2)
                          : null,
                    ),
                    child: Icon(
                      icon,
                      size: 28,
                      color: selected
                          ? palette.iconTileForeground
                          : scheme.onSurface,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
