# Brouillon de fiche Google Play — Mes routines

Ce fichier n'est pas une politique ni du code : c'est un brouillon à
copier-coller dans la Play Console une fois le compte développeur créé.
À ajuster librement.

## Titre (30 caractères max)

Mes routines

## Description courte (80 caractères max)

Des routines guidées, une étape à la fois. Sans jugement, à votre rythme.

## Description complète (4000 caractères max)

Texte en ligne sur la fiche fr-CA depuis le 22/11/2026 (2 360 caractères).
À coller sans les retours à la ligne internes aux paragraphes.

Mes routines aide à traverser une routine du quotidien une étape à la
fois — pensée pour les personnes qui ont du mal avec l'initiative, la
surcharge de choix, ou structurer leur journée (TDAH, autisme, ou
simplement une journée difficile).

Comment ça marche :
- Une seule étape est affichée à l'écran à la fois — pas de liste
  entière qui peut décourager avant même de commencer.
- Vous avancez à votre rythme : c'est toujours vous qui appuyez sur «
  Étape suivante », jamais un minuteur qui vous bouscule. Un anneau se
  vide doucement pour les étapes minutées, et un carillon discret
  signale la fin — sans jamais passer à la suite à votre place. Besoin
  d'un peu plus de temps ? « + 1 min », sans jugement. Besoin de revenir
  en arrière ? « Étape précédente ».
- Une pause ou une interruption n'est jamais présentée comme un échec :
  aucune notion de « série brisée », aucune couleur d'alerte.
- Reprenez exactement où vous vous étiez arrêté, même après avoir fermé
  l'application.
- Des rappels doux, à l'heure et les jours que vous choisissez : la
  notification ouvre directement la bonne routine.
- 3 routines de démonstration sont prêtes à l'emploi dès le premier
  lancement — aucune configuration requise — et des modèles (douche,
  retour à la maison, séance de concentration, rangement express,
  lessive…) évitent la page blanche quand vous créez les vôtres.
- Chaque routine se personnalise : une icône pour la reconnaître d'un
  coup d'œil, l'ordre de votre choix sur l'accueil, et « Dupliquer »
  pour en créer une variante en quelques secondes.
- L'écran reste allumé pendant une routine.
- Un historique regroupé par jour, qui ne fait que s'additionner, et une
  petite collection de badges à découvrir au fil des routines menées à
  terme — juste pour le plaisir, sans classement, sans compte à rebours,
  et sans jamais rien retirer si une routine est interrompue.
- Thème clair ou sombre, en français ou en anglais. Chaque stimulation
  (son, vibrations, chiffres du minuteur, confettis) se désactive
  séparément.

Confidentialité par conception :
- Aucun compte à créer.
- Aucune donnée envoyée à un serveur : tout reste sur votre appareil.
- Aucune publicité.

Mes routines est un outil d'assistance neutre — pas une promesse de «
réparer » votre organisation ou de vous « guérir ». C'est simplement un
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

Faites, dans `screenshots/` (1080x1920, format standard Play Store —
téléphone de 360x640 points à densité 3) :
1. `home_screen.png` — accueil : les routines d'exemple, leurs icônes et
   leurs rappels.
2. `player_screen.png` — lecture d'une routine, étape 2/4, anneau du
   minuteur en cours.
3. `finished_screen.png` — fin de routine avec un badge débloqué.
4. `editor_screen.png` — éditeur : étapes, icônes, durées.
5. `paused_banner.png` — bannière "En pause" avec bouton "Reprendre".
6. `history_screen.png` — historique groupé par jour, cumuls en tête
   (statuts neutres, sans couleur de jugement).
7. `badges_screen.png` — collection de badges, mélange débloqué/à venir
   (aucun cadenas, aucune couleur d'alerte).
8. `settings_screen.png` — réglages (thème, langue, stimulations).

Variantes générées en même temps : `screenshots/dark/` (thème sombre)
et `screenshots/en/` (fiche en anglais, voir plus bas).

Générées via `tool/screenshots/generate_screenshots.dart` (rendu réel des
écrans à travers le harnais de test Flutter, faute d'appareil/émulateur
disponible ici) : `flutter test tool/screenshots/generate_screenshots.dart`.
Le Play Store accepte jusqu'à 8 captures par téléphone : les 8 ci-dessus.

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

## Fiche en anglais (traduction à ajouter dans la Play Console)

L'application est désormais traduite en anglais : la fiche peut l'être
aussi (Présence dans la boutique → Fiches Google Play Store → Gérer les
traductions → English (United States) – en-US). Captures : `screenshots/en/`.

**Title:** My Routines

**Short description:** Guided routines, one step at a time. No judgement, at your pace.

**Full description:**

My Routines helps you get through everyday routines one step at a
time — designed for people who struggle with getting started, choice
overload, or structuring their day (ADHD, autism, or simply a hard day).

How it works:
- Only one step is on screen at a time — no long list to discourage
  you before you even begin.
- You go at your own pace: you always tap "Next step" yourself, a timer
  never rushes you. A ring empties gently for timed steps and a soft
  chime marks the end — without ever moving on for you. Need a bit
  more time? "+ 1 min", no judgement.
- A pause or an interruption is never presented as a failure: no
  "broken streak", no alarm colours.
- Pick up exactly where you left off, even after closing the app.
- Gentle reminders on the days and at the time you choose: the
  notification opens the right routine directly.
- 3 example routines are ready from the very first launch — no setup
  needed — and templates (shower, coming home, focus session, quick
  tidy-up, laundry…) spare you the blank page when making your own.
- The screen stays on during a routine.
- A history that only ever adds up, and a small collection of badges to
  discover as you complete routines — just for fun, no leaderboard, no
  countdown, and nothing ever taken away when a routine is interrupted.
- Light or dark theme, in English or French. Every stimulus (sound,
  vibration, timer digits, confetti) can be turned off on its own.

Private by design:
- No account to create.
- No data sent to any server: everything stays on your device.
- No ads.

My Routines is a neutral support tool — not a promise to "fix" your
organisation or "cure" anything. It is simply a hand to make one step
at a time easier to start.


## Notes de version 0.2.0 (500 caractères max par langue)

À coller tel quel dans la Play Console (champ « Notes de version »). La
langue principale de la fiche est le **français canadien** (`fr-CA`), pas
`fr-FR` ; le bloc `<en-US>` ne sert que si la fiche anglaise a été ajoutée.

```
<fr-CA>
Nouveautés de la version 0.2.0 :
• Rappels : choisissez les jours et l'heure de chaque routine
• Minuteur plus clair : anneau, +1 min, retour à l'étape précédente
• L'écran reste allumé pendant une routine, carillon doux à la fin d'un minuteur
• Thème sombre et version anglaise
• Modèles de routines, icônes, réorganisation et duplication
• Historique regroupé par jour
• Nouvel écran Réglages
</fr-CA>
<en-US>
What's new in 0.2.0:
• Reminders: pick the days and time for each routine
• Clearer timer: ring, +1 min, back to the previous step
• Screen stays on during a routine, soft chime when a timer ends
• Dark theme and English version
• Routine templates, icons, reordering and duplication
• History grouped by day
• New Settings screen
</en-US>
```


## Notes de version 0.2.1 (500 caractères max par langue)

Les testeurs du test fermé passent directement de 0.1.1 à 0.2.1 : les notes
reprennent donc tout ce qui est nouveau depuis 0.1.1, plus la correction de
0.2.1 (dernière ligne). Même texte pour les tests internes et fermés.

```
<fr-CA>
Nouveautés de la version 0.2.1 :
• Rappels : choisissez les jours et l'heure de chaque routine
• Minuteur plus clair : anneau, +1 min, retour à l'étape précédente
• L'écran reste allumé pendant une routine, carillon doux à la fin d'un minuteur
• Thème sombre et version anglaise
• Modèles de routines, icônes, réorganisation et duplication
• Historique regroupé par jour
• Nouvel écran Réglages
• Accueil : le temps des minuteurs n'est plus présenté comme la durée de la routine
</fr-CA>
<en-US>
What's new in 0.2.1:
• Reminders: pick the days and time for each routine
• Clearer timer: ring, +1 min, back to the previous step
• Screen stays on during a routine, soft chime when a timer ends
• Dark theme and English version
• Routine templates, icons, reordering and duplication
• History grouped by day
• New Settings screen
• Home screen: timer totals no longer look like the whole routine's length
</en-US>
```
