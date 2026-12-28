/// Traductions des modèles de routines (`routine_templates.dart`) dans les
/// langues autres que le français et l'anglais.
///
/// Clé : le texte français du modèle, tel quel. Une langue ou un texte
/// absent d'ici s'affiche en français ; `test/data/routine_templates_test.dart`
/// vérifie qu'il n'en manque aucun.
const Map<String, Map<String, String>> kTemplateTranslations = {
  'es': _es,
  'de': _de,
  'it': _it,
  'pt': _pt,
  'nl': _nl,
};

const Map<String, String> _es = {
  // Routine du matin
  'Routine du matin': 'Rutina de la mañana',
  'Se lever': 'Levantarse',
  "Boire un verre d'eau": 'Beber un vaso de agua',
  "S'habiller": 'Vestirse',
  'Petit-déjeuner': 'Desayunar',
  // Routine du soir
  'Routine du soir': 'Rutina de la noche',
  'Se brosser les dents': 'Cepillarse los dientes',
  'Mettre le pyjama': 'Ponerse el pijama',
  'Préparer les affaires du lendemain': 'Preparar las cosas de mañana',
  'Lecture calme, écrans éteints': 'Lectura tranquila, sin pantallas',
  // Sortie de la maison
  'Sortie de la maison': 'Salir de casa',
  'Clés': 'Llaves',
  'Téléphone': 'Teléfono',
  'Portefeuille': 'Cartera',
  'Chaussures': 'Zapatos',
  'Vérifier que la porte est fermée': 'Comprobar que la puerta está cerrada',
  // Retour à la maison
  'Retour à la maison': 'Volver a casa',
  'Poser les clés à leur place': 'Dejar las llaves en su sitio',
  'Ranger chaussures et manteau': 'Guardar los zapatos y el abrigo',
  'Se laver les mains': 'Lavarse las manos',
  'Vider le sac': 'Vaciar el bolso',
  // Douche
  'Douche': 'Ducha',
  'Préparer serviette et vêtements': 'Preparar la toalla y la ropa',
  'Se doucher': 'Ducharse',
  'Se sécher': 'Secarse',
  'Étendre la serviette': 'Tender la toalla',
  // Séance de concentration
  'Séance de concentration': 'Sesión de concentración',
  'Dégager le bureau': 'Despejar el escritorio',
  'Téléphone en silencieux, hors de vue':
      'Teléfono en silencio, fuera de la vista',
  'Choisir une seule tâche': 'Elegir una sola tarea',
  'Travailler': 'Trabajar',
  'Pause': 'Pausa',
  // Rangement express
  'Rangement express': 'Orden rápido',
  'Ramasser ce qui traîne par terre': 'Recoger lo que hay por el suelo',
  "Vaisselle dans l'évier ou le lave-vaisselle":
      'Platos al fregadero o al lavavajillas',
  'Essuyer une surface': 'Limpiar una superficie',
  'Sortir la poubelle': 'Sacar la basura',
  // Lessive
  'Lessive': 'Lavar la ropa',
  'Rassembler le linge': 'Juntar la ropa sucia',
  'Lancer la machine': 'Poner la lavadora',
  'Étendre le linge': 'Tender la ropa',
  'Plier et ranger': 'Doblar y guardar',
  // Médicaments
  'Médicaments': 'Medicación',
  "Préparer un verre d'eau": 'Preparar un vaso de agua',
  'Prendre les médicaments prévus': 'Tomar los medicamentos previstos',
  "Noter que c'est fait": 'Anotar que ya está hecho',
  'Ranger la boîte à sa place': 'Guardar la caja en su sitio',
  // Repas simple
  'Repas simple': 'Comida sencilla',
  'Choisir quelque chose de simple': 'Elegir algo sencillo',
  "Sortir ce qu'il faut": 'Sacar lo necesario',
  'Cuisiner ou réchauffer': 'Cocinar o calentar',
  'Manger, bien assis': 'Sentarse a comer',
  'Mettre la vaisselle à tremper': 'Dejar los platos en remojo',
  // Préparer le sac
  'Préparer le sac': 'Preparar la mochila',
  "Regarder l'horaire de demain": 'Mirar el horario de mañana',
  'Cahiers et livres': 'Cuadernos y libros',
  "Lunch et bouteille d'eau": 'Almuerzo y botella de agua',
  'Affaires spéciales (sport, musique…)':
      'Cosas especiales (deporte, música…)',
  'Sac posé devant la porte': 'Mochila junto a la puerta',
  // Devoirs
  'Devoirs': 'Deberes',
  'Sortir une seule matière': 'Sacar una sola asignatura',
  'Lire la consigne tranquillement': 'Leer el enunciado con calma',
  'Pause : bouger un peu': 'Pausa: moverse un poco',
  'Continuer encore un peu': 'Seguir un poco más',
  'Tout remettre dans le sac': 'Volver a meter todo en la mochila',
  // Courses
  'Courses': 'Compra',
  "Regarder ce qu'il manque": 'Mirar qué falta',
  'Écrire la liste': 'Escribir la lista',
  'Prendre sacs et portefeuille': 'Coger las bolsas y la cartera',
  'Suivre la liste, un article à la fois':
      'Seguir la lista, un producto cada vez',
  'Ranger le frais en premier': 'Guardar primero lo que va en la nevera',
  // Retour au calme
  'Retour au calme': 'Volver a la calma',
  'Aller dans un endroit tranquille': 'Ir a un lugar tranquilo',
  'Baisser le son et la lumière': 'Bajar el sonido y la luz',
  'Respirer lentement': 'Respirar despacio',
  "Boire un peu d'eau": 'Beber un poco de agua',
  "Rester là aussi longtemps qu'il faut":
      'Quedarse ahí todo el tiempo que haga falta',
  // Passer un appel
  'Passer un appel': 'Hacer una llamada',
  'Noter ce que je veux dire': 'Anotar lo que quiero decir',
  'Sortir le numéro et un papier': 'Tener a mano el número y un papel',
  'Respirer une fois ou deux': 'Respirar una o dos veces',
  'Appeler': 'Llamar',
  'Noter ce qui a été dit': 'Anotar lo que se ha dicho',
  'Souffler un peu': 'Descansar un momento',
  // Bouger un peu
  'Bouger un peu': 'Moverse un poco',
  'Mettre des vêtements confortables': 'Ponerse ropa cómoda',
  "Remplir une bouteille d'eau": 'Llenar una botella de agua',
  'Commencer tout doucement': 'Empezar muy suavemente',
  'Bouger : marche, danse, vélo…': 'Moverse: caminar, bailar, bici…',
  "S'étirer": 'Estirarse',
  "Boire de l'eau": 'Beber agua',
};

const Map<String, String> _de = {
  // Routine du matin
  'Routine du matin': 'Morgenroutine',
  'Se lever': 'Aufstehen',
  "Boire un verre d'eau": 'Ein Glas Wasser trinken',
  "S'habiller": 'Anziehen',
  'Petit-déjeuner': 'Frühstücken',
  // Routine du soir
  'Routine du soir': 'Abendroutine',
  'Se brosser les dents': 'Zähne putzen',
  'Mettre le pyjama': 'Schlafanzug anziehen',
  'Préparer les affaires du lendemain': 'Sachen für morgen bereitlegen',
  'Lecture calme, écrans éteints': 'Ruhig lesen, Bildschirme aus',
  // Sortie de la maison
  'Sortie de la maison': 'Aus dem Haus gehen',
  'Clés': 'Schlüssel',
  'Téléphone': 'Handy',
  'Portefeuille': 'Geldbeutel',
  'Chaussures': 'Schuhe',
  'Vérifier que la porte est fermée': 'Prüfen, ob die Tür zu ist',
  // Retour à la maison
  'Retour à la maison': 'Nach Hause kommen',
  'Poser les clés à leur place': 'Schlüssel an ihren Platz legen',
  'Ranger chaussures et manteau': 'Schuhe und Jacke aufräumen',
  'Se laver les mains': 'Hände waschen',
  'Vider le sac': 'Tasche ausräumen',
  // Douche
  'Douche': 'Dusche',
  'Préparer serviette et vêtements': 'Handtuch und Kleidung bereitlegen',
  'Se doucher': 'Duschen',
  'Se sécher': 'Abtrocknen',
  'Étendre la serviette': 'Handtuch aufhängen',
  // Séance de concentration
  'Séance de concentration': 'Konzentriert arbeiten',
  'Dégager le bureau': 'Schreibtisch frei machen',
  'Téléphone en silencieux, hors de vue': 'Handy lautlos und außer Sicht',
  'Choisir une seule tâche': 'Eine einzige Aufgabe aussuchen',
  'Travailler': 'Arbeiten',
  'Pause': 'Pause',
  // Rangement express
  'Rangement express': 'Schnell aufräumen',
  'Ramasser ce qui traîne par terre': 'Aufheben, was am Boden liegt',
  "Vaisselle dans l'évier ou le lave-vaisselle":
      'Geschirr in die Spüle oder Spülmaschine',
  'Essuyer une surface': 'Eine Fläche abwischen',
  'Sortir la poubelle': 'Müll rausbringen',
  // Lessive
  'Lessive': 'Wäsche',
  'Rassembler le linge': 'Wäsche zusammensuchen',
  'Lancer la machine': 'Waschmaschine starten',
  'Étendre le linge': 'Wäsche aufhängen',
  'Plier et ranger': 'Falten und wegräumen',
  // Médicaments
  'Médicaments': 'Medikamente',
  "Préparer un verre d'eau": 'Ein Glas Wasser holen',
  'Prendre les médicaments prévus': 'Vorgesehene Medikamente nehmen',
  "Noter que c'est fait": 'Notieren, dass es erledigt ist',
  'Ranger la boîte à sa place': 'Schachtel an ihren Platz legen',
  // Repas simple
  'Repas simple': 'Einfache Mahlzeit',
  'Choisir quelque chose de simple': 'Etwas Einfaches aussuchen',
  "Sortir ce qu'il faut": 'Alles Nötige herausholen',
  'Cuisiner ou réchauffer': 'Kochen oder aufwärmen',
  'Manger, bien assis': 'Hinsetzen und essen',
  'Mettre la vaisselle à tremper': 'Geschirr einweichen',
  // Préparer le sac
  'Préparer le sac': 'Tasche packen',
  "Regarder l'horaire de demain": 'Stundenplan für morgen ansehen',
  'Cahiers et livres': 'Hefte und Bücher',
  "Lunch et bouteille d'eau": 'Pausenbrot und Wasserflasche',
  'Affaires spéciales (sport, musique…)': 'Besonderes (Sport, Musik …)',
  'Sac posé devant la porte': 'Tasche an die Haustür stellen',
  // Devoirs
  'Devoirs': 'Hausaufgaben',
  'Sortir une seule matière': 'Ein einziges Fach herausholen',
  'Lire la consigne tranquillement': 'Die Aufgabe in Ruhe lesen',
  'Pause : bouger un peu': 'Pause: ein bisschen bewegen',
  'Continuer encore un peu': 'Noch ein bisschen weitermachen',
  'Tout remettre dans le sac': 'Alles wieder in die Tasche packen',
  // Courses
  'Courses': 'Einkaufen',
  "Regarder ce qu'il manque": 'Nachsehen, was fehlt',
  'Écrire la liste': 'Einkaufsliste schreiben',
  'Prendre sacs et portefeuille': 'Taschen und Geldbeutel mitnehmen',
  'Suivre la liste, un article à la fois':
      'Der Liste folgen, eins nach dem anderen',
  'Ranger le frais en premier': 'Gekühltes zuerst einräumen',
  // Retour au calme
  'Retour au calme': 'Zur Ruhe kommen',
  'Aller dans un endroit tranquille': 'An einen ruhigen Ort gehen',
  'Baisser le son et la lumière': 'Ton leiser, Licht dunkler',
  'Respirer lentement': 'Langsam atmen',
  "Boire un peu d'eau": 'Etwas Wasser trinken',
  "Rester là aussi longtemps qu'il faut": 'Bleiben, so lange es nötig ist',
  // Passer un appel
  'Passer un appel': 'Telefonieren',
  'Noter ce que je veux dire': 'Aufschreiben, was ich sagen will',
  'Sortir le numéro et un papier': 'Nummer und Papier bereitlegen',
  'Respirer une fois ou deux': 'Ein- oder zweimal durchatmen',
  'Appeler': 'Anrufen',
  'Noter ce qui a été dit': 'Aufschreiben, was gesagt wurde',
  'Souffler un peu': 'Kurz durchatmen',
  // Bouger un peu
  'Bouger un peu': 'Ein bisschen bewegen',
  'Mettre des vêtements confortables': 'Bequeme Kleidung anziehen',
  "Remplir une bouteille d'eau": 'Eine Wasserflasche füllen',
  'Commencer tout doucement': 'Ganz sanft anfangen',
  'Bouger : marche, danse, vélo…': 'Bewegen: gehen, tanzen, Rad fahren …',
  "S'étirer": 'Dehnen',
  "Boire de l'eau": 'Wasser trinken',
};

const Map<String, String> _it = {
  // Routine du matin
  'Routine du matin': 'Routine del mattino',
  'Se lever': 'Alzarsi',
  "Boire un verre d'eau": "Bere un bicchiere d'acqua",
  "S'habiller": 'Vestirsi',
  'Petit-déjeuner': 'Fare colazione',
  // Routine du soir
  'Routine du soir': 'Routine della sera',
  'Se brosser les dents': 'Lavarsi i denti',
  'Mettre le pyjama': 'Mettersi il pigiama',
  'Préparer les affaires du lendemain': 'Preparare le cose per domani',
  'Lecture calme, écrans éteints': 'Lettura tranquilla, schermi spenti',
  // Sortie de la maison
  'Sortie de la maison': 'Uscire di casa',
  'Clés': 'Chiavi',
  'Téléphone': 'Telefono',
  'Portefeuille': 'Portafoglio',
  'Chaussures': 'Scarpe',
  'Vérifier que la porte est fermée': 'Controllare che la porta sia chiusa',
  // Retour à la maison
  'Retour à la maison': 'Tornare a casa',
  'Poser les clés à leur place': 'Mettere le chiavi al loro posto',
  'Ranger chaussures et manteau': 'Riporre scarpe e cappotto',
  'Se laver les mains': 'Lavarsi le mani',
  'Vider le sac': 'Svuotare la borsa',
  // Douche
  'Douche': 'Doccia',
  'Préparer serviette et vêtements': 'Preparare asciugamano e vestiti',
  'Se doucher': 'Fare la doccia',
  'Se sécher': 'Asciugarsi',
  'Étendre la serviette': "Stendere l'asciugamano",
  // Séance de concentration
  'Séance de concentration': 'Sessione di concentrazione',
  'Dégager le bureau': 'Liberare la scrivania',
  'Téléphone en silencieux, hors de vue':
      'Telefono in silenzioso, fuori dalla vista',
  'Choisir une seule tâche': 'Scegliere una sola attività',
  'Travailler': 'Lavorare',
  'Pause': 'Pausa',
  // Rangement express
  'Rangement express': 'Riordino veloce',
  'Ramasser ce qui traîne par terre': "Raccogliere quello che c'è per terra",
  "Vaisselle dans l'évier ou le lave-vaisselle":
      'Piatti nel lavello o in lavastoviglie',
  'Essuyer une surface': 'Pulire una superficie',
  'Sortir la poubelle': 'Portare fuori la spazzatura',
  // Lessive
  'Lessive': 'Bucato',
  'Rassembler le linge': 'Raccogliere i panni',
  'Lancer la machine': 'Avviare la lavatrice',
  'Étendre le linge': 'Stendere i panni',
  'Plier et ranger': 'Piegare e riporre',
  // Médicaments
  'Médicaments': 'Medicine',
  "Préparer un verre d'eau": "Preparare un bicchiere d'acqua",
  'Prendre les médicaments prévus': 'Prendere le medicine previste',
  "Noter que c'est fait": 'Segnare che è fatto',
  'Ranger la boîte à sa place': 'Rimettere la scatola al suo posto',
  // Repas simple
  'Repas simple': 'Pasto semplice',
  'Choisir quelque chose de simple': 'Scegliere qualcosa di semplice',
  "Sortir ce qu'il faut": 'Tirare fuori quello che serve',
  'Cuisiner ou réchauffer': 'Cucinare o riscaldare',
  'Manger, bien assis': 'Sedersi e mangiare',
  'Mettre la vaisselle à tremper': 'Mettere i piatti in ammollo',
  // Préparer le sac
  'Préparer le sac': 'Preparare lo zaino',
  "Regarder l'horaire de demain": "Guardare l'orario di domani",
  'Cahiers et livres': 'Quaderni e libri',
  "Lunch et bouteille d'eau": "Pranzo e bottiglia d'acqua",
  'Affaires spéciales (sport, musique…)': 'Cose speciali (sport, musica…)',
  'Sac posé devant la porte': 'Zaino davanti alla porta',
  // Devoirs
  'Devoirs': 'Compiti',
  'Sortir une seule matière': 'Tirare fuori una sola materia',
  'Lire la consigne tranquillement': 'Leggere la consegna con calma',
  'Pause : bouger un peu': "Pausa: muoversi un po'",
  'Continuer encore un peu': "Continuare ancora un po'",
  'Tout remettre dans le sac': 'Rimettere tutto nello zaino',
  // Courses
  'Courses': 'Spesa',
  "Regarder ce qu'il manque": 'Guardare che cosa manca',
  'Écrire la liste': 'Scrivere la lista',
  'Prendre sacs et portefeuille': 'Prendere borse e portafoglio',
  'Suivre la liste, un article à la fois':
      'Seguire la lista, un prodotto alla volta',
  'Ranger le frais en premier': 'Mettere prima le cose in frigo',
  // Retour au calme
  'Retour au calme': 'Ritrovare la calma',
  'Aller dans un endroit tranquille': 'Andare in un posto tranquillo',
  'Baisser le son et la lumière': 'Abbassare suoni e luci',
  'Respirer lentement': 'Respirare lentamente',
  "Boire un peu d'eau": "Bere un po' d'acqua",
  "Rester là aussi longtemps qu'il faut":
      'Restare lì per tutto il tempo che serve',
  // Passer un appel
  'Passer un appel': 'Fare una telefonata',
  'Noter ce que je veux dire': 'Scrivere quello che voglio dire',
  'Sortir le numéro et un papier': 'Preparare il numero e un foglio',
  'Respirer une fois ou deux': 'Fare un respiro o due',
  'Appeler': 'Chiamare',
  'Noter ce qui a été dit': 'Scrivere quello che è stato detto',
  'Souffler un peu': 'Prendersi un momento',
  // Bouger un peu
  'Bouger un peu': "Muoversi un po'",
  'Mettre des vêtements confortables': 'Mettersi vestiti comodi',
  "Remplir une bouteille d'eau": "Riempire una bottiglia d'acqua",
  'Commencer tout doucement': 'Iniziare con molta calma',
  'Bouger : marche, danse, vélo…': 'Muoversi: camminare, ballare, bici…',
  "S'étirer": 'Fare stretching',
  "Boire de l'eau": "Bere dell'acqua",
};

/// Portugais du Brésil.
const Map<String, String> _pt = {
  // Routine du matin
  'Routine du matin': 'Rotina da manhã',
  'Se lever': 'Levantar',
  "Boire un verre d'eau": 'Beber um copo de água',
  "S'habiller": 'Vestir-se',
  'Petit-déjeuner': 'Tomar café da manhã',
  // Routine du soir
  'Routine du soir': 'Rotina da noite',
  'Se brosser les dents': 'Escovar os dentes',
  'Mettre le pyjama': 'Vestir o pijama',
  'Préparer les affaires du lendemain': 'Separar as coisas de amanhã',
  'Lecture calme, écrans éteints': 'Leitura tranquila, telas desligadas',
  // Sortie de la maison
  'Sortie de la maison': 'Sair de casa',
  'Clés': 'Chaves',
  'Téléphone': 'Celular',
  'Portefeuille': 'Carteira',
  'Chaussures': 'Sapatos',
  'Vérifier que la porte est fermée': 'Conferir se a porta está trancada',
  // Retour à la maison
  'Retour à la maison': 'Chegar em casa',
  'Poser les clés à leur place': 'Deixar as chaves no lugar delas',
  'Ranger chaussures et manteau': 'Guardar os sapatos e o casaco',
  'Se laver les mains': 'Lavar as mãos',
  'Vider le sac': 'Esvaziar a bolsa',
  // Douche
  'Douche': 'Banho',
  'Préparer serviette et vêtements': 'Separar toalha e roupas',
  'Se doucher': 'Tomar banho',
  'Se sécher': 'Secar-se',
  'Étendre la serviette': 'Estender a toalha',
  // Séance de concentration
  'Séance de concentration': 'Sessão de concentração',
  'Dégager le bureau': 'Liberar a mesa',
  'Téléphone en silencieux, hors de vue':
      'Celular no silencioso, fora de vista',
  'Choisir une seule tâche': 'Escolher uma única tarefa',
  'Travailler': 'Trabalhar',
  'Pause': 'Pausa',
  // Rangement express
  'Rangement express': 'Arrumação rápida',
  'Ramasser ce qui traîne par terre': 'Recolher o que está no chão',
  "Vaisselle dans l'évier ou le lave-vaisselle":
      'Louça na pia ou na lava-louças',
  'Essuyer une surface': 'Limpar uma superfície',
  'Sortir la poubelle': 'Levar o lixo para fora',
  // Lessive
  'Lessive': 'Lavar roupa',
  'Rassembler le linge': 'Juntar a roupa suja',
  'Lancer la machine': 'Ligar a máquina',
  'Étendre le linge': 'Estender a roupa',
  'Plier et ranger': 'Dobrar e guardar',
  // Médicaments
  'Médicaments': 'Remédios',
  "Préparer un verre d'eau": 'Pegar um copo de água',
  'Prendre les médicaments prévus': 'Tomar os remédios previstos',
  "Noter que c'est fait": 'Anotar que já foi feito',
  'Ranger la boîte à sa place': 'Guardar a caixa no lugar',
  // Repas simple
  'Repas simple': 'Refeição simples',
  'Choisir quelque chose de simple': 'Escolher algo simples',
  "Sortir ce qu'il faut": 'Pegar o que for preciso',
  'Cuisiner ou réchauffer': 'Cozinhar ou esquentar',
  'Manger, bien assis': 'Sentar e comer',
  'Mettre la vaisselle à tremper': 'Deixar a louça de molho',
  // Préparer le sac
  'Préparer le sac': 'Arrumar a mochila',
  "Regarder l'horaire de demain": 'Ver o horário de amanhã',
  'Cahiers et livres': 'Cadernos e livros',
  "Lunch et bouteille d'eau": "Lanche e garrafa d'água",
  'Affaires spéciales (sport, musique…)':
      'Coisas especiais (esporte, música…)',
  'Sac posé devant la porte': 'Mochila perto da porta',
  // Devoirs
  'Devoirs': 'Lição de casa',
  'Sortir une seule matière': 'Pegar uma única matéria',
  'Lire la consigne tranquillement': 'Ler o enunciado com calma',
  'Pause : bouger un peu': 'Pausa: mexer-se um pouco',
  'Continuer encore un peu': 'Continuar mais um pouco',
  'Tout remettre dans le sac': 'Guardar tudo de volta na mochila',
  // Courses
  'Courses': 'Compras',
  "Regarder ce qu'il manque": 'Ver o que está faltando',
  'Écrire la liste': 'Escrever a lista',
  'Prendre sacs et portefeuille': 'Pegar as sacolas e a carteira',
  'Suivre la liste, un article à la fois': 'Seguir a lista, um item por vez',
  'Ranger le frais en premier': 'Guardar primeiro o que vai na geladeira',
  // Retour au calme
  'Retour au calme': 'Voltar à calma',
  'Aller dans un endroit tranquille': 'Ir para um lugar tranquilo',
  'Baisser le son et la lumière': 'Diminuir o som e a luz',
  'Respirer lentement': 'Respirar devagar',
  "Boire un peu d'eau": 'Beber um pouco de água',
  "Rester là aussi longtemps qu'il faut":
      'Ficar ali pelo tempo que for preciso',
  // Passer un appel
  'Passer un appel': 'Fazer uma ligação',
  'Noter ce que je veux dire': 'Anotar o que quero dizer',
  'Sortir le numéro et un papier': 'Separar o número e um papel',
  'Respirer une fois ou deux': 'Respirar uma ou duas vezes',
  'Appeler': 'Ligar',
  'Noter ce qui a été dit': 'Anotar o que foi dito',
  'Souffler un peu': 'Descansar um momento',
  // Bouger un peu
  'Bouger un peu': 'Mexer-se um pouco',
  'Mettre des vêtements confortables': 'Vestir roupas confortáveis',
  "Remplir une bouteille d'eau": "Encher uma garrafa d'água",
  'Commencer tout doucement': 'Começar bem devagar',
  'Bouger : marche, danse, vélo…': 'Mexer-se: caminhar, dançar, pedalar…',
  "S'étirer": 'Alongar-se',
  "Boire de l'eau": 'Beber água',
};

const Map<String, String> _nl = {
  // Routine du matin
  'Routine du matin': 'Ochtendroutine',
  'Se lever': 'Opstaan',
  "Boire un verre d'eau": 'Een glas water drinken',
  "S'habiller": 'Aankleden',
  'Petit-déjeuner': 'Ontbijten',
  // Routine du soir
  'Routine du soir': 'Avondroutine',
  'Se brosser les dents': 'Tandenpoetsen',
  'Mettre le pyjama': 'Pyjama aantrekken',
  'Préparer les affaires du lendemain': 'Spullen voor morgen klaarleggen',
  'Lecture calme, écrans éteints': 'Rustig lezen, schermen uit',
  // Sortie de la maison
  'Sortie de la maison': 'De deur uit',
  'Clés': 'Sleutels',
  'Téléphone': 'Telefoon',
  'Portefeuille': 'Portemonnee',
  'Chaussures': 'Schoenen',
  'Vérifier que la porte est fermée': 'Controleren of de deur op slot is',
  // Retour à la maison
  'Retour à la maison': 'Thuiskomen',
  'Poser les clés à leur place': 'Sleutels op hun plek leggen',
  'Ranger chaussures et manteau': 'Schoenen en jas opruimen',
  'Se laver les mains': 'Handen wassen',
  'Vider le sac': 'Tas leegmaken',
  // Douche
  'Douche': 'Douche',
  'Préparer serviette et vêtements': 'Handdoek en kleren klaarleggen',
  'Se doucher': 'Douchen',
  'Se sécher': 'Afdrogen',
  'Étendre la serviette': 'Handdoek ophangen',
  // Séance de concentration
  'Séance de concentration': 'Geconcentreerd werken',
  'Dégager le bureau': 'Bureau leegmaken',
  'Téléphone en silencieux, hors de vue': 'Telefoon op stil, uit het zicht',
  'Choisir une seule tâche': 'Eén taak kiezen',
  'Travailler': 'Werken',
  'Pause': 'Pauze',
  // Rangement express
  'Rangement express': 'Snel opruimen',
  'Ramasser ce qui traîne par terre': 'Oprapen wat op de grond ligt',
  "Vaisselle dans l'évier ou le lave-vaisselle":
      'Afwas in de gootsteen of vaatwasser',
  'Essuyer une surface': 'Eén oppervlak schoonvegen',
  'Sortir la poubelle': 'Vuilnis buitenzetten',
  // Lessive
  'Lessive': 'De was',
  'Rassembler le linge': 'Wasgoed verzamelen',
  'Lancer la machine': 'Wasmachine aanzetten',
  'Étendre le linge': 'Was ophangen',
  'Plier et ranger': 'Opvouwen en opruimen',
  // Médicaments
  'Médicaments': 'Medicijnen',
  "Préparer un verre d'eau": 'Een glas water pakken',
  'Prendre les médicaments prévus': 'De geplande medicijnen innemen',
  "Noter que c'est fait": 'Noteren dat het gedaan is',
  'Ranger la boîte à sa place': 'Doosje terugleggen op zijn plek',
  // Repas simple
  'Repas simple': 'Eenvoudige maaltijd',
  'Choisir quelque chose de simple': 'Iets eenvoudigs kiezen',
  "Sortir ce qu'il faut": 'Alles pakken wat nodig is',
  'Cuisiner ou réchauffer': 'Koken of opwarmen',
  'Manger, bien assis': 'Gaan zitten en eten',
  'Mettre la vaisselle à tremper': 'Afwas laten weken',
  // Préparer le sac
  'Préparer le sac': 'Tas inpakken',
  "Regarder l'horaire de demain": 'Rooster van morgen bekijken',
  'Cahiers et livres': 'Schriften en boeken',
  "Lunch et bouteille d'eau": 'Lunch en waterfles',
  'Affaires spéciales (sport, musique…)':
      'Speciale spullen (sport, muziek…)',
  'Sac posé devant la porte': 'Tas bij de voordeur zetten',
  // Devoirs
  'Devoirs': 'Huiswerk',
  'Sortir une seule matière': 'Eén vak pakken',
  'Lire la consigne tranquillement': 'De opdracht rustig lezen',
  'Pause : bouger un peu': 'Pauze: even bewegen',
  'Continuer encore un peu': 'Nog even doorgaan',
  'Tout remettre dans le sac': 'Alles weer in de tas doen',
  // Courses
  'Courses': 'Boodschappen',
  "Regarder ce qu'il manque": 'Kijken wat er op is',
  'Écrire la liste': 'Het lijstje schrijven',
  'Prendre sacs et portefeuille': 'Tassen en portemonnee pakken',
  'Suivre la liste, un article à la fois':
      'Het lijstje volgen, één ding tegelijk',
  'Ranger le frais en premier': 'Eerst de koelkastspullen opruimen',
  // Retour au calme
  'Retour au calme': 'Tot rust komen',
  'Aller dans un endroit tranquille': 'Naar een rustige plek gaan',
  'Baisser le son et la lumière': 'Geluid en licht zachter zetten',
  'Respirer lentement': 'Langzaam ademen',
  "Boire un peu d'eau": 'Een beetje water drinken',
  "Rester là aussi longtemps qu'il faut": 'Daar blijven zolang het nodig is',
  // Passer un appel
  'Passer un appel': 'Bellen',
  'Noter ce que je veux dire': 'Opschrijven wat ik wil zeggen',
  'Sortir le numéro et un papier': 'Nummer en papier klaarleggen',
  'Respirer une fois ou deux': 'Een of twee keer rustig ademen',
  'Appeler': 'Opbellen',
  'Noter ce qui a été dit': 'Opschrijven wat er gezegd is',
  'Souffler un peu': 'Even bijkomen',
  // Bouger un peu
  'Bouger un peu': 'Even bewegen',
  'Mettre des vêtements confortables': 'Makkelijke kleren aantrekken',
  "Remplir une bouteille d'eau": 'Een waterfles vullen',
  'Commencer tout doucement': 'Heel rustig beginnen',
  'Bouger : marche, danse, vélo…': 'Bewegen: wandelen, dansen, fietsen…',
  "S'étirer": 'Rekken en strekken',
  "Boire de l'eau": 'Water drinken',
};
