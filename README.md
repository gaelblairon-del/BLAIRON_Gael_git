# [Nom du jeu] — Examen Godot

Projet d'examen réalisé avec **Godot 4** par **Gaël Blairon**.

Le dépôt contient deux jeux accessibles depuis un menu principal :

1. **Jeu 1 — Tutoriel Brackeys** : un petit jeu de plateforme réalisé en suivant un tutoriel (voir Crédits).
2. **Devoir — Jeu de paliers** : le jeu d'examen, décrit ci-dessous.

---

## Le jeu d'examen

Le héros se trouve sur un palier et se fait déborder par une horde de monstres qui arrive sans fin.
En tuant assez de monstres, il **gagne un niveau** : un mur invisible tombe et il débloque un **saut de palier** qui lui permet de **fuir** vers le palier suivant, plus haut… où une horde plus nombreuse l'attend.

Le jeu ne se prend pas au sérieux : les marches sont de plus en plus hautes et les sauts de plus en plus démesurés.
La version d'examen contient **3 paliers** ; le système est prévu pour en générer beaucoup plus (objectif du jeu final : 133).

### Fonctionnalités

- Déplacement, saut de combat et attaque à l'épée (hitbox pilotée par un AnimationPlayer)
- Points de vie du joueur, invincibilité temporaire après un coup, animations de blessure et de mort
- Monstres qui poursuivent le joueur, encaissent des coups et meurent avec une animation
- Horde sans fin (spawner), plus nombreuse à chaque palier
- Paliers **générés par le code** à partir d'une seule scène (`palier.tscn`)
- Saut de palier distinct du saut de combat, calculé automatiquement selon la hauteur de la marche
- **Choix de la difficulté** (enum `FACILE`, `MOYEN`, `DIFFICILE`) qui règle le nombre de monstres et leurs points de vie
- Écran de game over et de victoire, bouton Rejouer, retour au menu
- Menu principal et écran de crédits avec liens cliquables

### Difficultés

| | Facile | Moyen | Difficile |
|---|---|---|---|
| Monstres à tuer pour gagner un niveau (1er palier) | 3 | 4 | 5 |
| Monstres en même temps (1er palier) | 2 | 3 | 4 |
| Points de vie des monstres | 1 | 2 | 3 |

Les deux premières valeurs augmentent de 1 à chaque palier.

### Commandes

| Action | Touche |
|---|---|
| Se déplacer | [Left, A, Joypad axe 0 direction gauche, Right, D, Joypad avec 0 droite ] |
| Sauter (combat) | [Space, Up, Bouton de joystick 0 acion du bas] |
| Attaquer | [1, E, Bouton de joystick 1  action droite] |
| Saut de palier (quand il est débloqué) | [Q] |
| Retour au menu | Échap |

---

## Lancer le projet

1. Ouvrir Godot 4 (version utilisée : 4.8).
2. Gestionnaire de projets → **Importer** → sélectionner `project.godot`.
3. Lancer avec **F5** (la scène principale est le menu).

Une version exportée pour Windows est disponible sur itch.io : [lien à ajouter]

---

## Crédits

**Réalisation** : Gaël Blairon

**Tutoriel suivi (jeu 1)**
Brackeys. (2024, 28 avril). *How to make a Video Game - Godot Beginner Tutorial* [Vidéo]. YouTube.
https://www.youtube.com/watch?v=LOhfqjmasi0

**Graphismes du jeu 1** : *Brackeys Platformer Bundle* — Brackeys
https://brackeysgames.itch.io/brackeys-platformer-bundle

**Graphismes du jeu d'examen** (packs achetés)
- Personnage : *Animated Pixel Adventurer* — rvros — https://rvros.itch.io/animated-pixel-hero
- Monstres : *Pixel Monster Pack 1* — rvros (CC0) — https://rvros.itch.io/pixel-monsters
- Décor : *Pixel Art Platformer Tileset* — rvros (CC0) — https://rvros.itch.io/pixel-platformer-tiles

**Musique et sons** : [à compléter si utilisés]

**Moteur** : réalisé avec [Godot Engine](https://godotengine.org), sous licence MIT — https://godotengine.org/license
