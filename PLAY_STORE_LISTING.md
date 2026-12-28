# Brouillon de fiche Google Play — Mes routines

Ce fichier n'est pas une politique ni du code : c'est un brouillon à
copier-coller dans la Play Console une fois le compte développeur créé.
À ajuster librement.

## Titre (30 caractères max)

Mes routines

## Description courte (80 caractères max)

Des routines guidées, une étape à la fois. Sans jugement, à votre rythme.

## Description complète (4000 caractères max)

Texte de la version 0.3.0, à mettre en ligne en même temps qu'elle (celui
de la 0.2.1 est dans l'historique git). À coller sans les retours à la
ligne internes aux paragraphes.

Mes routines aide à traverser une routine du quotidien une étape à la
fois — pensée pour les personnes qui ont du mal avec l'initiative, la
surcharge de choix, ou structurer leur journée (TDAH, autisme, ou
simplement une journée difficile).

Commencer plus facilement :
- « Maintenant » : en haut de l'accueil, une seule routine vous est
  proposée, selon l'heure et vos habitudes. Rien à choisir pour commencer.
- Journée difficile ? La version courte ne garde que les étapes que vous
  avez marquées comme essentielles — et elle compte autant que l'autre.
- Des rappels doux, plusieurs par routine si vous voulez, avec deux
  boutons : « Commencer » ou « Dans 10 min ».
- 3 routines d'exemple prêtes dès le premier lancement, et 16 modèles
  (médicaments, repas, sac d'école, devoirs, courses, se calmer, appel à
  passer, lessive…) pour éviter la page blanche.

Une étape à la fois :
- Une seule étape à l'écran — pas de liste entière qui décourage avant
  même de commencer.
- Vous avancez à votre rythme : c'est toujours vous qui appuyez sur «
  Étape suivante ». Un anneau se vide doucement pour les étapes minutées
  et un carillon discret signale la fin, sans jamais passer à la suite à
  votre place. Besoin de temps ? « + 1 min ».
- Écran éteint ? Une notification peut vous prévenir à la fin d'un
  minuteur, si vous l'activez.
- Une photo à la place de l'icône d'une étape : votre brosse à dents,
  votre sac, vos clés.
- La voix de votre appareil peut lire chaque étape à voix haute.
- Reprenez exactement où vous vous étiez arrêté, même après avoir fermé
  l'application.

Sans jugement :
- Une pause ou une interruption n'est jamais présentée comme un échec :
  aucune « série brisée », aucune couleur d'alerte.
- Un historique qui ne fait que s'additionner et une petite collection de
  badges, juste pour le plaisir.

À votre façon :
- Thème clair ou sombre, en français ou en anglais. Son, vibrations, voix,
  chiffres du minuteur et confettis se règlent séparément.
- Icônes, ordre des routines, « Dupliquer » pour créer une variante.
- Affichage adapté aux Chromebooks et aux tablettes, clavier compris.

Confidentialité par conception :
- Aucun compte à créer, aucune publicité.
- Aucune donnée envoyée à un serveur : vos routines et vos photos restent
  sur votre appareil.
- Une sauvegarde dans un fichier, quand vous le décidez et là où vous le
  décidez, pour changer d'appareil sans rien perdre.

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

Refaites pour la 0.3.0, dans `screenshots/` (1080x1920, format standard
Play Store — téléphone de 360x640 points à densité 3). Les 8 à envoyer,
dans cet ordre (le Play Store en accepte 8 par type d'appareil) :
1. `home_screen.png` — accueil : la carte « Maintenant », les autres
   routines dessous.
2. `player_screen.png` — lecture d'une routine, anneau du minuteur en
   cours.
3. `short_version.png` — version courte : seulement les étapes
   essentielles.
4. `editor_screen.png` — éditeur : icônes, durées, photo, « Essentielle ».
5. `reminders_screen.png` — plusieurs rappels pour une même routine.
6. `finished_screen.png` — fin de routine avec un badge débloqué.
7. `history_screen.png` — historique groupé par jour, cumuls en tête
   (statuts neutres, sans couleur de jugement).
8. `settings_screen.png` — réglages : voix, fin de minuteur, stimulations.

En réserve : `paused_banner.png` (reprise après une pause),
`badges_screen.png` (collection de badges) et `backup_screen.png`
(sauvegarde dans un fichier).

Mêmes images dans `screenshots/dark/` (thème sombre) et `screenshots/en/`
(fiche en anglais, voir plus bas). `screenshots/chromebook/` et
`screenshots/en/chromebook/` : 1920x1080, pour la rubrique Chromebook de
la fiche (4 images au moins).

Générées via `tool/screenshots/generate_screenshots.dart` (rendu réel des
écrans à travers le harnais de test Flutter, faute d'appareil/émulateur
disponible ici) : `flutter test tool/screenshots/generate_screenshots.dart`.

## Icône et graphique de présentation

Faits, dans `assets/icon/` (icône adaptative Android, générée via
`tool/icon/generate_icon.dart` + `flutter_launcher_icons`) et
`screenshots/feature_graphic.png` (graphique de présentation Play Store,
2048x1000 à recadrer en 1024x500 à l'import) ; version anglaise, « My
Routines », dans `screenshots/en/feature_graphic.png`.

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

Easier to start:
- "Now": at the top of the home screen, a single routine is suggested,
  based on the time and your habits. Nothing to choose before you begin.
- Hard day? The short version keeps only the steps you marked as
  essential — and it counts just as much.
- Gentle reminders, several per routine if you like, with two buttons:
  "Start" or "In 10 min".
- 3 example routines ready from the very first launch, and 16 templates
  (medication, meals, school bag, homework, groceries, calming down, a
  phone call to make, laundry…) to spare you the blank page.

One step at a time:
- Only one step on screen — no long list to discourage you before you
  even begin.
- You go at your own pace: you always tap "Next step" yourself. A ring
  empties gently for timed steps and a soft chime marks the end, without
  ever moving on for you. Need more time? "+ 1 min".
- Screen off? A notification can let you know when a timer ends, if you
  turn it on.
- A photo instead of a step's icon: your toothbrush, your bag, your keys.
- Your device's voice can read each step aloud.
- Pick up exactly where you left off, even after closing the app.

No judgement:
- A pause or an interruption is never presented as a failure: no "broken
  streak", no alarm colours.
- A history that only ever adds up, and a small collection of badges,
  just for fun.

Your way:
- Light or dark theme, in English or French. Sound, vibration, voice,
  timer digits and confetti are each set separately.
- Icons, routine order, and "Duplicate" to make a variation.
- Laid out for Chromebooks and tablets, keyboard included.

Private by design:
- No account to create, no ads.
- No data sent to any server: your routines and photos stay on your
  device.
- A backup file, when you decide and where you decide, to change devices
  without losing anything.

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


## Notes de version 0.3.0 (500 caractères max par langue)

```
<fr-CA>
Nouveautés de la version 0.3.0 :
• « Maintenant » : une seule routine proposée à l'accueil
• Version courte pour les jours difficiles
• Plusieurs rappels par routine, avec « Dans 10 min »
• Fin de minuteur signalée même écran éteint (à activer)
• Photos d'étapes et lecture à voix haute
• Sauvegarde dans un fichier ; plus de copie automatique vers Google Drive
• 8 nouveaux modèles
• Affichage pour Chromebook et tablette, clavier
</fr-CA>
<en-US>
What's new in 0.3.0:
• "Now": a single suggested routine on the home screen
• Short version for hard days
• Several reminders per routine, with "In 10 min"
• Timer end notification even with the screen off (opt-in)
• Step photos and steps read aloud
• Backup to a file; no more automatic copy to Google Drive
• 8 new templates
• Chromebook and tablet layout, keyboard support
</en-US>
```
