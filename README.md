# Table de 5 — Course nocturne Maths Monde

Jeu de course vu du dessus fait avec **Godot 4.4**, pour smartphone en portrait,
pour apprendre la **table de 5**. Theme route infinie de nuit avec immeubles neons,
voitures vectorielles et effets de parallaxe. Identité visuelle de la chaîne
[Maths Monde](https://www.youtube.com/@mathsmondes).

## Gameplay

- 4 voies de circulation sur une route infinie de nuit, vue du dessus.
- Pour chaque multiplication `5 x n` : **4 voitures-reponses** descendent la route,
  une par voie, avec un numero sur le toit et des **hauteurs decalees aleatoirement**.
  Une seule porte la **bonne reponse**.
- **Touche une voie** pour y placer ta voiture : il faut **eviter les mauvais
  resultats** et **rentrer dans le bon** ! La question est resolue quand une
  voiture arrive a hauteur de ta voiture.
- **Bonne voie** : +100 points, combo, la voiture ramasse le resultat.
- **Mauvaise voie** : crash, secouette d'ecran et un coeur en moins.
- **Sauvegarde des scores** : inscris ton pseudo en fin de course, le classement
  des 10 meilleurs pilotes s'affiche dans le menu (persistant, y compris sur le web).
- Le calcul en cours s'affiche en grand en haut de l'ecran : `5 x n = ?` puis la réponse.
- **3 courses (difficultés)** : Facile (5 vies, voitures lentes), Normal (3 vies),
  Difficile (2 vies, voitures rapides).
- Victoire : la voiture file vers l'horizon en tonneaux ! Défaite : elle plonge
  dans le décor...
- À l'entrée en course : **zoom caméra** sur la voiture (route comprise),
  puis dézoom pour révéler toute la route et démarrer la partie.
- Bonne réponse : **anneau d'énergie et étincelles** à l'impact.
- Décor vivant et imparfait : taches sur l'asphalte et les marquages, passages
  piétons occasionnels, immeubles tachés avec ombre portée, lampadaires
  synchronisés avec la route.

## Theme route nocturne

- Route infinie entirement dessinee en **vectoriel** (`_draw`) : asphalte,
  marquages qui defilent, trottoirs, lampadaires avec cônes de lumiere.
- **Immeubles sur les cotes** avec fenetres allumees, enseignes neons et antennes,
  sur deux couches de **parallaxe**.
- Voitures **SVG** (assets/cars/, quatre variantes de couleurs) avec **ombres,
  reflets et volume**, halo neonn sous la voiture du joueur, phares, feux
  arrieres, **animation de derapage** (inclinaison, fumee de pneu, trainees de
  lumiere) lors des changements de voie.
- **Oiseaux et drones** qui traversent au premier plan pour l'effet de parallaxe
  de profondeur.
- Polices **Orbitron** (titres, calculs) et **Chakra Petch** (interface), licence OFL.
- Couleurs de la chaine (rose, violet, bleu, cyan) en accents neons.
- Le **logo est cliquable** : il ouvre la chaîne YouTube de Maths Monde.
- Boutons avec reflet, liseré lumineux, ombre, son et animation de clic.

## Sons

- Musique **« Electro de cinq »** (fournie par Maths Monde), en boucle.
- Moteur en boucle, whoosh de changement de voie, crash, validation et clics
  (effets generes pour ce projet ou reutilises du jeu table de 4).

## Lancer le projet

1. Installer [Godot 4.4+](https://godotengine.org/download) (la version standard suffit).
2. Ouvrir Godot → **Importer** → sélectionner le dossier du projet (ou `project.godot`).
3. Lancer avec **F5**.

L'émulation tactile par la souris est activée : cliquer dans une voie y place la
voiture. Sur Android, exporter depuis Godot (Android Build Templates + APK) pour
tester sur smartphone.

## Structure

```
project.godot            Configuration (portrait 720x1280, rendu gl_compatibility)
scenes/main.tscn         Scène principale
scripts/main.gd          Menu principal course nocturne + lancement du jeu
scripts/game.gd          Boucle de jeu, phases, vies, score, entrees tactiles
scripts/table_cinq_quiz.gd  Generation des questions (bonne reponse + 3 faux resultats)
scripts/road_background.gd  Route infinie de nuit (parallaxe, neons, lampadaires)
scripts/car.gd           Voiture du joueur (derapage, halo, trainees)
scripts/car_shape.gd     Affichage des voitures SVG partage (ombre, phares, feux)
scripts/answer_car.gd    Voiture-reponse avec numero sur le toit
scripts/parallax_fx.gd   Oiseaux et drones au premier plan
scripts/hit_fx.gd        Anneau d'energie et etincelles sur bonne reponse
scripts/fancy_button.gd  Boutons avec epaisseur (reflet, liseré, ombre, son)
scripts/hearts_hud.gd    Affichage des vies (coeurs)
scripts/score_manager.gd Sauvegarde du classement des scores (user://scores.json)
scripts/theme_mm.gd      Couleurs, polices, difficultés, constantes
assets/logo.png          Logo rond de la chaîne Maths Monde
assets/cars/*.svg        Voitures SVG (rose, violet, bleu, cyan)
assets/fonts/*.ttf       Orbitron + Chakra Petch (licence OFL)
assets/sounds/           Musique « Electro de cinq » + effets sonores
```

## Jouer en ligne

À chaque mise à jour de `main`, GitHub Actions compile automatiquement la version Web
(export « Web » sans threads, compatible GitHub Pages) et la publie sur GitHub Pages :

**https://mathsmonde-education.github.io/jeu-table-de-5/**

Le workflow est défini dans `.github/workflows/export-web.yml`. Pour l'activer la première
fois : **Settings → Pages → Source : GitHub Actions**.

## Exporter en APK (Android)

1. Dans Godot : **Éditeur → Gérer les modèles d'export** → télécharger les modèles.
2. **Éditeur → Paramètres de l'éditeur → Export → Android** : laisser Godot installer
   le SDK Android (Java + SDK Tools) ou pointer vers une installation existante.
3. **Projet → Exporter** : ajouter le preset **Android**, puis
   **Installer le modèle de compilation Android** quand Godot le propose.
4. Créer un keystore de débogage si besoin (Godot propose de le générer dans
   les options du preset, section *Keystore*).
5. Brancher le téléphone (USB, **Débogage USB** activé dans les options développeur)
   ou exporter un APK : **Exporter le projet** → cocher *Export avec débogage* pour tester,
   puis un keystore de release pour publier.

## Crédits

- Logo : chaîne [Maths Monde](https://www.youtube.com/@mathsmondes) (logo rond officiel).
- Musique : « Electro de cinq » (fournie par Maths Monde).
- Effets sonores (whoosh, crash, moteur) : générés pour ce projet.
- Inspiré du jeu **Table de 4 — Mission spatiale** (meme equipe Maths Monde).
