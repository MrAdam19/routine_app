# Brouillon de fiche Google Play — Mes routines

Ce fichier n'est pas une politique ni du code : c'est un brouillon à
copier-coller dans la Play Console une fois le compte développeur créé.
À ajuster librement.

## Titre (30 caractères max)

Mes routines

## Description courte (80 caractères max)

Des routines guidées, une étape à la fois. Sans jugement, à votre rythme.

## Description complète (4000 caractères max)

Mes routines aide à traverser une routine du quotidien une étape à la
fois — pensée pour les personnes qui ont du mal avec l'initiative, la
surcharge de choix, ou structurer leur journée (TDAH, autisme, ou
simplement une journée difficile).

Comment ça marche :
- Une seule étape est affichée à l'écran à la fois — pas de liste
  entière qui peut décourager avant même de commencer.
- Vous avancez à votre rythme : c'est toujours vous qui appuyez sur
  "Étape suivante", jamais un minuteur qui vous bouscule.
- Une pause ou une interruption n'est jamais présentée comme un échec :
  aucune notion de "série brisée", aucune couleur d'alerte.
- Reprenez exactement où vous vous étiez arrêté, même après avoir fermé
  l'application.
- 3 routines de démonstration sont prêtes à l'emploi dès le premier
  lancement — aucune configuration requise.
- Une petite collection de badges à découvrir au fil des routines
  menées à terme — juste pour le plaisir, sans classement, sans compte
  à rebours, et sans jamais rien retirer si une routine est
  interrompue.

Confidentialité par conception :
- Aucun compte à créer.
- Aucune donnée envoyée à un serveur : tout reste sur votre appareil.
- Aucune publicité.

Mes routines est un outil d'assistance neutre — pas une promesse de
"réparer" votre organisation ou de vous "guérir". C'est simplement un
appui pour rendre une étape à la fois plus facile à commencer.

## Prix

Application payante, 5$ (paiement unique via la fiche Play Store,
aucun achat intégré ni abonnement — voir champ "Prix" lors de la
création de la fiche, section Monétiser > Tarification de l'app).

## Catégorie

Productivité (ou Style de vie, selon disponibilité)

## Classification de contenu

Aucun contenu sensible (violence, contenu adulte, etc.) — questionnaire
IARC à remplir dans la Play Console, réponses attendues : "non" partout,
donnant une classification "Tout public".

## Captures d'écran

Faites, dans `screenshots/` (1080x1920, format standard Play Store) :
1. `home_screen.png` — écran d'accueil avec les 3 routines de démo.
2. `player_screen.png` — lecture d'une routine, étape 2/4 avec minuteur.
3. `paused_banner.png` — bannière "En pause" avec bouton "Reprendre".
4. `history_screen.png` — historique (statuts neutres, sans couleur de
   jugement).
5. `badges_screen.png` — collection de badges, mélange débloqué/à
   débloquer (aucun cadenas, aucune couleur d'alerte sur les non
   débloqués).

Générées via `tool/screenshots/generate_screenshots.dart` (rendu réel des
écrans à travers le harnais de test Flutter, faute d'appareil/émulateur
disponible ici) : `flutter test tool/screenshots/generate_screenshots.dart`.
Le minimum Play Store est 2 captures ; 4-8 est recommandé — celles-ci
suffisent pour une première soumission.

## Icône et graphique de présentation

Faits, dans `assets/icon/` (icône adaptative Android, générée via
`tool/icon/generate_icon.dart` + `flutter_launcher_icons`) et
`screenshots/feature_graphic.png` (1024x500, graphique de présentation
Play Store).

## Politique de confidentialité (obligatoire pour toute app Play Store)

Hébergée publiquement (Gist, contenu identique à `PRIVACY_POLICY.md`) :
<https://gist.github.com/MrAdam19/dbea706749b159c0837ea29c0583f488>

C'est cette URL à coller dans le champ "Politique de confidentialité"
de la Play Console. Si le contenu de `PRIVACY_POLICY.md` change, mettre
le Gist à jour manuellement (`gh gist edit` ou via l'interface web) —
les deux ne sont pas synchronisés automatiquement.
