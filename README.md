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
  publicité, pas de copie automatique vers Google Drive. Les rappels sont
  des notifications locales ; seule une sauvegarde demandée par la
  personne sort de l'app, là où elle choisit de la ranger.
- **Jamais « en retard »** : une routine proposée ou rappelée est une
  invitation ; l'app ne dit nulle part qu'elle aurait dû être faite.

## Fonctionnalités

- « Maintenant » : une seule routine proposée en haut de l'accueil, selon
  l'heure, les rappels et les habitudes des 30 derniers jours (calcul
  local, `lib/util/routine_suggestion.dart`) ; désactivable.
- Version courte : seulement les étapes marquées « essentielles », choisie
  au départ ou en cours de route ; elle compte comme complétée.
- Lecteur de routine : progression en segments, anneau de minuteur
  calculé depuis l'horloge (juste même après un passage en arrière-plan),
  étape précédente, pause, "terminer plus tard", écran gardé allumé,
  reprise exacte après fermeture de l'app (y compris si Android la tue en
  arrière-plan), temps réellement passé (pauses exclues). Au clavier :
  Entrée ou Espace pour avancer, flèches, Échap pour la pause.
- Fin de minuteur écran éteint : notification à l'heure exacte, si la
  personne l'active et qu'Android l'autorise ; sinon rien ne change.
- Lecture des étapes à voix haute, avec une voix hors ligne de l'appareil
  (désactivée au départ).
- Éditeur : icône de routine, icône et durée par étape (durées proposées
  en un appui + réglage fin), photo à la place de l'icône,
  réordonnancement par glisser, 16 modèles de départ, garde contre la
  perte de modifications.
- Rappels hebdomadaires, jusqu'à 5 par routine (heure + jours),
  permission demandée seulement à l'activation ; la notification ouvre la
  routine (« Commencer ») ou revient plus tard (« Dans 10 min »).
- Accueil : ordre personnalisable, duplication, résumé (étapes, durée
  minutée, rappel), état vide qui propose de remettre les exemples.
- Historique groupé par jour avec cumuls ; collection de 10 badges.
- Sauvegarde dans un fichier (`.zip` : JSON + photos) et restauration
  tout ou rien, après vérification complète du fichier.
- Grands écrans (Chromebook, tablette, téléphone à l'horizontale) :
  largeur de lecture limitée, accueil en deux zones.
- Réglages : thème clair/sombre/système, langue (celle de l'appareil ou une
  des sept), et chaque stimulation séparément.
- Langues : français (par défaut, y compris pour toute langue non prise
  en charge), anglais, allemand, espagnol, italien, néerlandais et
  portugais du Brésil. Tout est traduit à l'avance, modèles de routines
  compris : aucune traduction automatique, donc aucun réseau.

## Organisation du code

```
lib/
  main.dart, app.dart        démarrage, MaterialApp, thème, langue
  models/                    Routine, RoutineStep, RoutineRun, RoutineReminder, badges
  data/                      SQLite (database_helper, routine_repository),
                             pause en cours, réglages, routines d'exemple et
                             modèles, format de sauvegarde (backup)
  services/                  rappels et fin de minuteur (notifications locales),
                             son/vibrations, voix, photos, fichiers, écran
                             allumé — chacun avec une doublure pour les tests
  util/                      choix de la routine proposée
  screens/                   accueil, lecteur, éditeur, historique, badges, réglages
  widgets/                   anneau de minuteur, sélecteurs d'icône et de durée,
                             marges de lecture
  l10n/                      textes de l'interface (app_fr.arb = gabarit, app_en.arb)
  theme/                     palettes claire et sombre, catalogue d'icônes
```

Les écrans reçoivent un `AppServices` (dépôt, réglages, rappels, son,
veille, voix, photos, fichiers, horloge) au lieu d'aller chercher des
singletons : chaque test fournit ses doublures
(`test/widget/test_helpers.dart`).

La base SQLite est en version 4 ; les migrations ne font qu'ajouter
(tables ou colonnes) pour ne jamais perdre de données sur les
installations existantes — testées depuis les schémas réels v1, v2 et v3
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
