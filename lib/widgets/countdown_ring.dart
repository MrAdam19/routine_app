import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// L'icône de l'étape en cours, entourée — si l'étape a un minuteur — d'un
/// anneau qui se vide doucement. Sans minuteur, le même disque sans anneau :
/// la mise en page ne saute pas d'une étape à l'autre.
///
/// L'anneau est la seule représentation du temps qui reste toujours
/// affichée ; le décompte chiffré, lui, est optionnel (réglages).
class CountdownRing extends StatelessWidget {
  const CountdownRing({
    super.key,
    required this.icon,
    this.image,
    this.fractionRemaining,
    this.size = 220,
    this.animate = true,
  });

  final IconData icon;

  /// Photo de l'étape, affichée à la place de [icon] ; `null` (ou photo
  /// illisible) = l'icône.
  final ImageProvider? image;

  /// Part du minuteur encore à écouler, de 1 (plein) à 0 (terminé) ;
  /// `null` pour une étape sans minuteur.
  final double? fractionRemaining;
  final double size;

  /// Glisse d'une valeur à la suivante (une seconde) au lieu de sauter.
  /// À désactiver quand le système demande de réduire les animations.
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final scheme = Theme.of(context).colorScheme;
    final fraction = fractionRemaining?.clamp(0.0, 1.0);

    final iconDisc = Container(
      width: size * 0.74,
      height: size * 0.74,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: palette.iconTileBackground,
      ),
      child: Icon(
        icon,
        size: size * 0.38,
        color: palette.iconTileForeground,
      ),
    );
    final image = this.image;
    final Widget disc = image == null
        ? iconDisc
        : Image(
            image: image,
            // Un peu plus grande que le disque d'une icône : une photo a
            // besoin de place pour être reconnue.
            width: size * 0.86,
            height: size * 0.86,
            fit: BoxFit.cover,
            excludeFromSemantics: true,
            gaplessPlayback: true,
            frameBuilder: (context, child, frame, wasSync) => ClipOval(child: child),
            errorBuilder: (context, error, stackTrace) => iconDisc,
          );

    if (fraction == null) {
      return SizedBox(
        width: size,
        height: size,
        child: Center(child: disc),
      );
    }

    return SizedBox(
      width: size,
      height: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(end: fraction),
        duration: animate ? const Duration(seconds: 1) : Duration.zero,
        curve: Curves.linear,
        builder: (context, value, child) => CustomPaint(
          painter: _RingPainter(
            fraction: value,
            trackColor: palette.track,
            color: scheme.primary,
            strokeWidth: size * 0.05,
          ),
          child: child,
        ),
        child: Center(child: disc),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.fraction,
    required this.trackColor,
    required this.color,
    required this.strokeWidth,
  });

  final double fraction;
  final Color trackColor;
  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = (size.shortestSide - strokeWidth) / 2;

    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = trackColor;
    canvas.drawCircle(center, radius, track);

    if (fraction <= 0) return;
    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..color = color;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * fraction,
      false,
      arc,
    );
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      oldDelegate.fraction != fraction ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.color != color ||
      oldDelegate.strokeWidth != strokeWidth;
}
