import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../util/formatters.dart';

/// Résultat du sélecteur de durée : soit une durée en secondes, soit "pas
/// de limite" ([seconds] nul).
class DurationChoice {
  const DurationChoice(this.seconds);
  const DurationChoice.noLimit() : seconds = null;

  final int? seconds;
}

const int kMinStepDurationSeconds = 5;
const int kMaxStepDurationSeconds = 3 * 60 * 60;

/// Durées proposées d'un seul appui — couvrent l'essentiel des étapes du
/// quotidien sans avoir à régler quoi que ce soit.
const List<int> kDurationPresets = [
  30,
  60,
  120,
  180,
  300,
  600,
  900,
  1200,
  1800,
  2700,
  3600,
];

/// Feuille de choix de la durée d'une étape. Renvoie `null` si elle est
/// refermée sans décision (la durée actuelle est alors conservée).
Future<DurationChoice?> showDurationPicker(
  BuildContext context, {
  int? initialSeconds,
}) {
  return showModalBottomSheet<DurationChoice>(
    context: context,
    isScrollControlled: true,
    builder: (context) => _DurationSheet(initialSeconds: initialSeconds),
  );
}

class _DurationSheet extends StatefulWidget {
  const _DurationSheet({required this.initialSeconds});

  final int? initialSeconds;

  @override
  State<_DurationSheet> createState() => _DurationSheetState();
}

class _DurationSheetState extends State<_DurationSheet> {
  late int _seconds = (widget.initialSeconds ?? 60)
      .clamp(kMinStepDurationSeconds, kMaxStepDurationSeconds);

  void _adjust(int delta) {
    setState(() {
      _seconds = (_seconds + delta)
          .clamp(kMinStepDurationSeconds, kMaxStepDurationSeconds);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          24,
          0,
          24,
          16 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l.durationPickerTitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            Text(
              formatDurationShort(_seconds),
              key: const ValueKey('duration-value'),
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineMedium,
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _AdjustButton(label: '−1 min', onPressed: () => _adjust(-60)),
                _AdjustButton(label: '−15 s', onPressed: () => _adjust(-15)),
                _AdjustButton(label: '+15 s', onPressed: () => _adjust(15)),
                _AdjustButton(label: '+1 min', onPressed: () => _adjust(60)),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final preset in kDurationPresets)
                  ChoiceChip(
                    label: Text(formatDurationShort(preset)),
                    selected: preset == _seconds,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _seconds = preset),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () =>
                  Navigator.of(context).pop(DurationChoice(_seconds)),
              child: Text(l.durationPickerConfirm),
            ),
            TextButton(
              onPressed: () =>
                  Navigator.of(context).pop(const DurationChoice.noLimit()),
              child: Text(l.durationNoLimit),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdjustButton extends StatelessWidget {
  const _AdjustButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Flexible(
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        ),
        child: Text(label, maxLines: 1, softWrap: false),
      ),
    );
  }
}
