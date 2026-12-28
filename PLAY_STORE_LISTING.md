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
- En français, anglais, allemand, espagnol, italien, néerlandais ou
  portugais du Brésil.
- Thème clair ou sombre. Son, vibrations, voix, chiffres du minuteur et
  confettis se règlent séparément.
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
2048x1000 à recadrer en 1024x500 à l'import) ; une version par langue de
l'app, au nom traduit, dans `screenshots/<langue>/feature_graphic.png`.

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
- In English, French, German, Spanish, Italian, Dutch or Brazilian
  Portuguese.
- Light or dark theme. Sound, vibration, voice, timer digits and confetti
  are each set separately.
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


## Fiches dans les autres langues

Ajoutées en brouillon dans la Play Console le 28 décembre 2026, avec
bannière et captures (téléphone, tablettes, ordinateur, Android XR) dans
chaque langue. Codes : `de-DE`, `es-ES`, `it-IT`, `nl-NL`, `pt-BR` ;
`es-419` (Amérique latine) n'est pas ajouté, le texte `es-ES` conviendrait.
Bannières : `screenshots/<langue>/feature_graphic.png`. Les captures ne
sont pas gardées ici ; pour les refaire (téléphone et Chromebook) :
`flutter test --dart-define=LANGUAGE=de tool/screenshots/generate_screenshots.dart`.

### Allemand (de-DE)

**Titre :** Meine Routinen

**Description courte :** Geführte Routinen, Schritt für Schritt. Ohne Druck, in deinem Tempo.

**Description complète :**

Meine Routinen hilft dir, Alltagsroutinen Schritt für Schritt zu schaffen. Die App ist für Menschen gemacht, denen das Anfangen, zu viel Auswahl oder ein strukturierter Tag schwerfällt (ADHS, Autismus oder einfach ein schwieriger Tag).

Leichter anfangen:
- „Jetzt“: Oben auf der Startseite wird dir eine einzige Routine vorgeschlagen, passend zur Uhrzeit und zu deinen Gewohnheiten. Du musst nichts auswählen, um zu beginnen.
- Schwieriger Tag? Die Kurzversion behält nur die Schritte, die du als wesentlich markiert hast – und sie zählt genauso viel.
- Sanfte Erinnerungen, auf Wunsch mehrere pro Routine, mit zwei Knöpfen: „Starten“ oder „In 10 min“.
- 3 Beispielroutinen ab dem ersten Start und 16 Vorlagen (Medikamente, Essen, Schultasche, Hausaufgaben, Einkaufen, zur Ruhe kommen, Telefonieren, Wäsche …).

Ein Schritt nach dem anderen:
- Nur ein Schritt auf dem Bildschirm – keine lange Liste, die entmutigt.
- Du bestimmst das Tempo: Nur du tippst auf „Nächster Schritt“. Bei Schritten mit Timer leert sich sanft ein Ring, und ein leiser Klang meldet das Ende. Mehr Zeit nötig? „+ 1 min“.
- Bildschirm aus? Eine Benachrichtigung kann dir das Ende eines Timers melden, wenn du sie einschaltest.
- Ein Foto statt des Symbols: deine Zahnbürste, deine Tasche, deine Schlüssel.
- Die Stimme deines Geräts kann jeden Schritt vorlesen.
- Mach genau da weiter, wo du aufgehört hast, auch wenn die App geschlossen war.

Ohne Bewertung:
- Eine Pause oder Unterbrechung gilt nie als Misserfolg: keine „gerissene Serie“, keine Warnfarben.
- Ein Verlauf, der nur wachsen kann, und eine kleine Sammlung von Abzeichen, einfach zum Spaß.

Auf deine Art:
- Auf Deutsch, Englisch, Französisch, Spanisch, Italienisch, Niederländisch oder brasilianischem Portugiesisch.
- Helles oder dunkles Design. Ton, Vibration, Stimme, Timer-Zahlen und Konfetti lassen sich einzeln einstellen.
- Symbole, Reihenfolge der Routinen und „Duplizieren“ für Varianten.
- Angepasst an Chromebooks und Tablets, auch mit Tastatur.

Privatsphäre von Anfang an:
- Kein Konto, keine Werbung.
- Es werden keine Daten an einen Server gesendet: Deine Routinen und Fotos bleiben auf deinem Gerät.
- Eine Sicherungsdatei, wann und wo du willst, um das Gerät ohne Verluste zu wechseln.

Meine Routinen ist ein neutrales Hilfsmittel – kein Versprechen, dich zu „reparieren“ oder zu „heilen“. Es macht einfach den nächsten Schritt ein wenig leichter.

### Espagnol (es-ES et es-419)

**Titre :** Mis rutinas

**Description courte :** Rutinas guiadas, paso a paso. Sin juicios y a tu ritmo.

**Description complète :**

Mis rutinas te ayuda a completar las rutinas del día a día paso a paso. Está pensada para personas a las que les cuesta empezar, elegir entre demasiadas opciones u organizar el día (TDAH, autismo o simplemente un día difícil).

Empezar con más facilidad:
- «Ahora»: en la parte superior del inicio se te propone una sola rutina, según la hora y tus costumbres. No hay que elegir nada para empezar.
- ¿Un día difícil? La versión corta conserva solo los pasos que has marcado como esenciales, y cuenta igual que la otra.
- Recordatorios suaves, varios por rutina si quieres, con dos botones: «Empezar» o «En 10 min».
- 3 rutinas de ejemplo listas desde el primer momento y 16 modelos (medicación, comidas, mochila, deberes, compra, volver a la calma, hacer una llamada, lavar la ropa…).

Un paso cada vez:
- Un solo paso en pantalla, sin listas largas que desanimen.
- Avanzas a tu ritmo: siempre eres tú quien pulsa «Paso siguiente». Un anillo se vacía suavemente en los pasos con temporizador y un sonido discreto indica el final. ¿Necesitas más tiempo? «+ 1 min».
- ¿Pantalla apagada? Una notificación puede avisarte cuando termina un temporizador, si la activas.
- Una foto en lugar del icono de un paso: tu cepillo de dientes, tu mochila, tus llaves.
- La voz de tu dispositivo puede leer cada paso en voz alta.
- Sigue justo donde lo dejaste, incluso después de cerrar la aplicación.

Sin juicios:
- Una pausa o una interrupción nunca se presenta como un fracaso: sin «rachas rotas» ni colores de alarma.
- Un historial que solo puede sumar y una pequeña colección de insignias, solo por gusto.

A tu manera:
- En español, francés, inglés, alemán, italiano, neerlandés o portugués de Brasil.
- Tema claro u oscuro. El sonido, la vibración, la voz, los números del temporizador y el confeti se ajustan por separado.
- Iconos, orden de las rutinas y «Duplicar» para crear una variante.
- Adaptada a Chromebooks y tabletas, también con teclado.

Privacidad desde el diseño:
- Sin cuenta y sin publicidad.
- No se envía ningún dato a un servidor: tus rutinas y tus fotos se quedan en tu dispositivo.
- Una copia de seguridad en un archivo, cuando y donde tú decidas, para cambiar de dispositivo sin perder nada.

Mis rutinas es una herramienta de apoyo neutral; no promete «arreglar» tu organización ni «curarte». Es simplemente una ayuda para que el siguiente paso sea más fácil de empezar.

### Italien (it-IT)

**Titre :** Le mie routine

**Description courte :** Routine guidate, un passaggio alla volta. Senza giudizi, al tuo ritmo.

**Description complète :**

Le mie routine ti aiuta ad affrontare le routine di ogni giorno un passaggio alla volta. È pensata per chi fa fatica a iniziare, a scegliere tra troppe opzioni o a organizzare la giornata (ADHD, autismo o semplicemente una giornata difficile).

Iniziare più facilmente:
- «Adesso»: in cima alla schermata iniziale ti viene proposta una sola routine, in base all'ora e alle tue abitudini. Non c'è nulla da scegliere per cominciare.
- Giornata difficile? La versione breve tiene solo i passaggi che hai segnato come essenziali, e conta quanto l'altra.
- Promemoria delicati, anche più di uno per routine, con due pulsanti: «Inizia» o «Tra 10 min».
- 3 routine di esempio pronte dal primo avvio e 16 modelli (medicine, pasti, zaino, compiti, spesa, ritrovare la calma, fare una telefonata, bucato…).

Un passaggio alla volta:
- Un solo passaggio sullo schermo, senza lunghe liste che scoraggiano.
- Vai al tuo ritmo: sei sempre tu a toccare «Avanti». Nei passaggi con timer un anello si svuota dolcemente e un suono discreto segnala la fine. Serve più tempo? «+ 1 min».
- Schermo spento? Una notifica può avvisarti quando un timer finisce, se la attivi.
- Una foto al posto dell'icona di un passaggio: lo spazzolino, lo zaino, le chiavi.
- La voce del dispositivo può leggere ogni passaggio ad alta voce.
- Riprendi esattamente da dove eri, anche dopo aver chiuso l'app.

Senza giudizi:
- Una pausa o un'interruzione non è mai presentata come un fallimento: nessuna «serie interrotta», nessun colore di allarme.
- Una cronologia che può solo crescere e una piccola raccolta di badge, solo per piacere.

A modo tuo:
- In italiano, francese, inglese, tedesco, spagnolo, olandese o portoghese brasiliano.
- Tema chiaro o scuro. Suono, vibrazione, voce, numeri del timer e coriandoli si regolano separatamente.
- Icone, ordine delle routine e «Duplica» per creare una variante.
- Adatta a Chromebook e tablet, anche con la tastiera.

Privacy fin dall'inizio:
- Nessun account, nessuna pubblicità.
- Nessun dato inviato a un server: le tue routine e le tue foto restano sul tuo dispositivo.
- Un backup in un file, quando e dove decidi tu, per cambiare dispositivo senza perdere nulla.

Le mie routine è uno strumento di supporto neutro: non promette di «aggiustare» la tua organizzazione né di «guarirti». È semplicemente un aiuto per rendere più facile iniziare il prossimo passaggio.

### Néerlandais (nl-NL)

**Titre :** Mijn routines

**Description courte :** Begeleide routines, stap voor stap. Zonder oordeel, in je eigen tempo.

**Description complète :**

Mijn routines helpt je om dagelijkse routines stap voor stap te doorlopen. De app is gemaakt voor mensen die moeite hebben met beginnen, met te veel keuzes of met structuur in hun dag (ADHD, autisme of gewoon een moeilijke dag).

Makkelijker beginnen:
- ‘Nu’: boven aan het startscherm krijg je één routine voorgesteld, op basis van de tijd en je gewoonten. Je hoeft niets te kiezen om te beginnen.
- Moeilijke dag? De korte versie houdt alleen de stappen over die je als essentieel hebt gemarkeerd, en telt net zo goed mee.
- Zachte herinneringen, meerdere per routine als je wilt, met twee knoppen: ‘Beginnen’ of ‘Over 10 min’.
- 3 voorbeeldroutines vanaf de eerste start en 16 sjablonen (medicijnen, maaltijden, schooltas, huiswerk, boodschappen, tot rust komen, bellen, de was…).

Eén stap tegelijk:
- Maar één stap op het scherm, geen lange lijst die ontmoedigt.
- Jij bepaalt het tempo: alleen jij tikt op ‘Volgende stap’. Bij stappen met een timer loopt een ring rustig leeg en een zacht geluid meldt het einde. Meer tijd nodig? ‘+ 1 min’.
- Scherm uit? Een melding kan je laten weten dat een timer is afgelopen, als je dat aanzet.
- Een foto in plaats van het pictogram: je tandenborstel, je tas, je sleutels.
- De stem van je apparaat kan elke stap voorlezen.
- Ga precies verder waar je was, ook nadat je de app hebt gesloten.

Zonder oordeel:
- Een pauze of onderbreking wordt nooit als mislukking getoond: geen ‘verbroken reeks’, geen alarmkleuren.
- Een geschiedenis die alleen maar kan groeien en een kleine verzameling badges, gewoon voor de lol.

Op jouw manier:
- In het Nederlands, Frans, Engels, Duits, Spaans, Italiaans of Braziliaans-Portugees.
- Licht of donker thema. Geluid, trillen, stem, timercijfers en confetti stel je apart in.
- Pictogrammen, volgorde van de routines en ‘Dupliceren’ om een variant te maken.
- Geschikt voor Chromebooks en tablets, ook met toetsenbord.

Privacy vanaf het begin:
- Geen account, geen advertenties.
- Er worden geen gegevens naar een server gestuurd: je routines en foto's blijven op je apparaat.
- Een back-up in een bestand, wanneer en waar jij wilt, om van apparaat te wisselen zonder iets kwijt te raken.

Mijn routines is een neutraal hulpmiddel. Het belooft niet je organisatie te ‘repareren’ of je te ‘genezen’. Het maakt gewoon de volgende stap wat makkelijker om te beginnen.

### Portugais du Brésil (pt-BR)

**Titre :** Minhas rotinas

**Description courte :** Rotinas guiadas, uma etapa por vez. Sem julgamento, no seu ritmo.

**Description complète :**

Minhas rotinas ajuda você a passar pelas rotinas do dia a dia, uma etapa por vez. O app foi pensado para quem tem dificuldade de começar, de escolher entre muitas opções ou de organizar o dia (TDAH, autismo ou simplesmente um dia difícil).

Começar com mais facilidade:
- “Agora”: no topo da tela inicial, uma única rotina é sugerida, de acordo com a hora e seus hábitos. Não é preciso escolher nada para começar.
- Dia difícil? A versão curta mantém só as etapas que você marcou como essenciais, e vale tanto quanto a outra.
- Lembretes suaves, vários por rotina se quiser, com dois botões: “Começar” ou “Em 10 min”.
- 3 rotinas de exemplo prontas desde o primeiro uso e 16 modelos (remédios, refeições, mochila, lição de casa, compras, voltar à calma, fazer uma ligação, lavar roupa…).

Uma etapa por vez:
- Uma única etapa na tela, sem listas longas que desanimam.
- Você avança no seu ritmo: é sempre você quem toca em “Próxima etapa”. Nas etapas com timer, um anel se esvazia suavemente e um toque discreto indica o fim. Precisa de mais tempo? “+ 1 min”.
- Tela apagada? Uma notificação pode avisar quando um timer termina, se você ativar.
- Uma foto no lugar do ícone de uma etapa: sua escova de dentes, sua mochila, suas chaves.
- A voz do seu dispositivo pode ler cada etapa em voz alta.
- Continue exatamente de onde parou, mesmo depois de fechar o app.

Sem julgamento:
- Uma pausa ou interrupção nunca é apresentada como fracasso: nenhuma “sequência quebrada”, nenhuma cor de alerta.
- Um histórico que só pode crescer e uma pequena coleção de medalhas, só por diversão.

Do seu jeito:
- Em português do Brasil, francês, inglês, alemão, espanhol, italiano ou holandês.
- Tema claro ou escuro. Som, vibração, voz, números do timer e confete são ajustados separadamente.
- Ícones, ordem das rotinas e “Duplicar” para criar uma variação.
- Adaptado para Chromebooks e tablets, inclusive com teclado.

Privacidade desde o início:
- Sem conta, sem anúncios.
- Nenhum dado é enviado a um servidor: suas rotinas e fotos ficam no seu dispositivo.
- Um backup em arquivo, quando e onde você decidir, para trocar de dispositivo sem perder nada.

Minhas rotinas é uma ferramenta de apoio neutra: não promete “consertar” sua organização nem “curar” você. É simplesmente uma ajuda para tornar a próxima etapa mais fácil de começar.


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
• 5 nouvelles langues, dont l'espagnol et l'allemand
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
• 5 more languages: German, Spanish, Italian, Dutch, Portuguese
• Chromebook and tablet layout, keyboard support
</en-US>
```
