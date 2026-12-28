import 'package:flutter/material.dart';

/// Largeur au-delà de laquelle une ligne de texte ou un bouton devient
/// inconfortable à parcourir du regard.
const double kReadableWidth = 720;

/// À partir de cette largeur (Chromebook, tablette en paysage), l'accueil
/// passe en deux zones.
const double kTwoPaneWidth = 840;

/// Sur un grand écran, centre le contenu d'une liste à une largeur lisible.
///
/// Passe par la marge intérieure de la liste, et non par une boîte plus
/// étroite autour d'elle : la liste occupe toujours toute la fenêtre, et la
/// molette ou le doigt la font défiler où qu'ils soient.
class ReadablePadding extends StatelessWidget {
  const ReadablePadding({
    super.key,
    required this.padding,
    required this.builder,
  });

  /// Marge habituelle, sur un téléphone.
  final EdgeInsets padding;
  final Widget Function(BuildContext context, EdgeInsets padding) builder;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final extra = (constraints.maxWidth - kReadableWidth) / 2;
        return builder(
          context,
          extra <= 0
              ? padding
              : padding + EdgeInsets.symmetric(horizontal: extra),
        );
      },
    );
  }
}
