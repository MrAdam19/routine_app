# Mes routines (routine_app)

Application Android de routines guidées, une étape à la fois — pour les
personnes TDAH et/ou autistes qui ont du mal avec l'initiative ou la
surcharge de choix. Publiée sur Google Play (`com.fari.routine_app`).

## Principes de conception

Ils guident chaque choix du code ; les commentaires y renvoient souvent.

- **Une seule étape visible** à la fois, un seul gros bouton pour avancer.
- **Le minuteur ne force jamais rien** : il signale la fin (anneau,
  carillon, vibration), mais c'est toujours la personne qui passe à la
  suite. "+ 1 min" prolonge sans jugement.
- **Aucune notion d'échec** : pas de série brisée, pas de rouge, pas de
  croix. "Interrompue" et "Complétée" ont exactement le même style ; les
  statistiques ne sont que des cumuls, qui ne peuvent pas baisser.
- **Zéro configuration** au premier lancement : trois routines d'exemple
  sont prêtes, dans la langue de l'appareil.
- **Stimulations sous contrôle** : son, vibrations, chiffres du minuteur
  et confettis se désactivent chacun séparément ; les confettis restent
  réservés au déblocage d'un badge et respectent le réglage système
  "réduire les animations".
- **Rien ne quitte l'appareil** : pas de compte, pas de serveur, pas de
  publicité. Les rappels sont des notifications locales.

## Fonctionnalités

- Lecteur de routine : progression en segments, anneau de minuteur
  calculé depuis l'horloge (juste même après un passage en arrière-plan),
  étape précédente, pause, "terminer plus tard", écran gardé allumé,
  reprise exacte après fermeture de l'app (y compris si Android la tue en
  arrière-plan), temps réellement passé (pauses exclues).
- Éditeur : icône de routine, icône et durée par étape (durées proposées
  en un appui + réglage fin), réordonnancement par glisser, 8 modèles de
  départ, garde contre la perte de modifications.
- Rappels hebdomadaires par routine (heure + jours), permission demandée
  seulement à l'activation ; toucher la notification ouvre la routine.
- Accueil : ordre personnalisable, duplication, résumé (étapes, durée
  minutée, rappel), état vide qui propose de remettre les exemples.
- Historique groupé par jour avec cumuls ; collection de 10 badges.
- Réglages : thème clair/sombre/système, langue français/anglais/système,
  et chaque stimulation séparément.
- Langues : français (par défaut, y compris pour toute langue non prise
  en charge) et anglais.

## Organisation du code

```
lib/
  main.dart, app.dart        démarrage, MaterialApp, thème, langue
  models/                    Routine, RoutineStep, RoutineRun, RoutineReminder, badges
  data/                      SQLite (database_helper, routine_repository),
                             pause en cours, réglages, routines d'exemple et modèles
  services/                  rappels (notifications locales), son/vibrations,
                             écran allumé — chacun avec une doublure pour les tests
  screens/                   accueil, lecteur, éditeur, historique, badges, réglages
  widgets/                   anneau de minuteur, sélecteurs d'icône et de durée
  l10n/                      textes de l'interface (app_fr.arb = gabarit, app_en.arb)
  theme/                     palettes claire et sombre, catalogue d'icônes
```

Les écrans reçoivent un `AppServices` (dépôt, réglages, rappels, son,
veille, horloge) au lieu d'aller chercher des singletons : chaque test
fournit ses doublures (`test/widget/test_helpers.dart`).

La base SQLite est en version 3 ; les migrations ne font qu'ajouter
(tables ou colonnes) pour ne jamais perdre de données sur les
installations existantes — testées depuis les schémas réels v1 et v2
(`test/data/database_migration_test.dart`).

## Commandes

```bash
export PATH="$HOME/flutter/bin:$HOME/Android/sdk/platform-tools:$PATH"

flutter analyze
flutter test -j 1 test/               # -j 1 : évite de saturer la mémoire
flutter test tool/screenshots/generate_screenshots.dart   # captures Play Store
python3 tool/sounds/generate_sounds.py                    # régénère les carillons

flutter build appbundle --release     # pour la Play Console
flutter build apk --release           # pour un sideload (ARC++, téléphone)
```

Traductions : modifier `lib/l10n/app_fr.arb` **et** `app_en.arb` (un test
vérifie que les deux ont les mêmes clés et paramètres) ; le code Dart est
régénéré automatiquement par `flutter pub get` / `flutter run`.

La version affichée dans les réglages (`lib/app_info.dart`) doit suivre
celle de `pubspec.yaml` — un test le vérifie.

## Signature

`android/key.properties` et le keystore de téléversement ne sont jamais
dans le dépôt (voir `.gitignore`). Sans eux, un build release est signé
avec la clé debug : installable en sideload, refusé par la Play Console.

## Volontairement absent

Widgets d'écran d'accueil, partage de routines entre utilisateurs,
synchronisation entre appareils, statistiques comparatives (moyennes,
séries) — ces dernières iraient contre le principe "aucune notion
d'échec".

## Licence

Apache License 2.0 — voir [LICENSE](LICENSE).
