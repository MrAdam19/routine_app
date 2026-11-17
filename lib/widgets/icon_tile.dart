import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Icône dans une pastille ronde, aux couleurs douces du thème — le même
/// motif pour une routine sur l'accueil, un badge, une étape.
class IconTile extends StatelessWidget {
  const IconTile({
    super.key,
    required this.icon,
    this.size = 48,
    this.muted = false,
  });

  final IconData icon;
  final double size;

  /// Version atténuée (badge pas encore débloqué) : contour seul.
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: muted ? Colors.transparent : palette.iconTileBackground,
        border: muted ? Border.all(color: palette.track, width: 1.5) : null,
      ),
      child: Icon(
        icon,
        size: size * 0.54,
        color: muted ? palette.neutralStatus : palette.iconTileForeground,
      ),
    );
  }
}
