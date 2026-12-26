# Script du niveau d'examen, attaché à la racine « Exam ».
# C'est le « chef » du niveau : il génère les paliers, lance les hordes,
# compte les kills, gère la difficulté, la victoire et le game over.
extends Node2D

# enum = liste de valeurs nommées pour la difficulté.
# Dans le code, on écrit Difficulty.MOYEN au lieu d'un simple nombre.
enum Difficulty { FACILE, MOYEN, DIFFICILE }

# --- Réglages (modifiables dans l'Inspector grâce à @export) ---
# La scène d'un palier (palier.tscn), dessinée une seule fois et copiée N fois.
@export var palier_scene: PackedScene
# Nombre de paliers générés : 3 pour l'examen, 133 pour le jeu final.
@export var palier_count := 3
# Distance horizontale entre le début de deux paliers (≈ largeur du sol).
@export var palier_spacing := 400.0
# Hauteur de la première marche, en pixels (ridicule, c'est voulu).
@export var first_step := 40.0
# Chaque marche est 15 % plus haute que la précédente.
@export var step_growth := 1.15
# Kills nécessaires pour gagner un niveau au premier palier (réglé par la difficulté).
@export var base_kill_goal := 3
# Taille de la horde au premier palier (réglée par la difficulté).
@export var base_max_alive := 3

# --- État de la partie ---
# Liste de tous les paliers générés (Array = tableau).
var paliers: Array = []
# Numéro du palier en cours (0 = le premier).
var current_palier := 0
# Monstres tués sur le palier en cours.
var kills := 0
# Kills nécessaires pour gagner le niveau sur ce palier.
var kill_goal := 0
# Vrai quand le niveau du palier en cours est gagné (le joueur peut fuir).
var leveled_up := false

# --- Références vers les nœuds de la scène (remplies quand la scène est prête) ---
@onready var player = $Player
@onready var game_over_ui: CanvasLayer = $GameOverUI
@onready var spawner: EnemySpawner = $EnemySpawner
@onready var difficulty_menu: CanvasLayer = $DifficultyMenu

# Appelée une seule fois, au lancement du niveau.
func _ready() -> void:
	# On fabrique les paliers en escalier.
	generate_paliers()
	# L'écran de game over est caché au départ.
	game_over_ui.visible = false

	# On branche les signaux : mort du joueur, bouton Rejouer, monstre tué.
	player.died.connect(_on_player_died)
	$GameOverUI/VBoxContainer/ReplayButton.pressed.connect(_on_replay_pressed)
	spawner.enemy_killed.connect(_on_enemy_killed)

	# Chaque zone d'entrée de palier prévient le niveau, avec le numéro de son palier.
	# .bind(i) ajoute ce numéro à l'appel de _on_enter_zone.
	for i in paliers.size():
		paliers[i].get_node("EnterZone").body_entered.connect(_on_enter_zone.bind(i))

	# Les trois boutons de difficulté appellent la même fonction,
	# chacun avec sa propre difficulté (grâce à .bind).
	$DifficultyMenu/VBoxContainer/FacileButton.pressed.connect(_start_game.bind(Difficulty.FACILE))
	$DifficultyMenu/VBoxContainer/MoyenButton.pressed.connect(_start_game.bind(Difficulty.MOYEN))
	$DifficultyMenu/VBoxContainer/DifficileButton.pressed.connect(_start_game.bind(Difficulty.DIFFICILE))

	# On affiche le menu de difficulté et on met le jeu en pause en attendant le choix.
	difficulty_menu.visible = true
	get_tree().paused = true

# --- Difficulté ---
# Appelée quand le joueur clique sur un bouton de difficulté.
func _start_game(difficulty: Difficulty) -> void:
	# On applique les réglages de la difficulté choisie.
	apply_difficulty(difficulty)
	# On cache le menu et on enlève la pause.
	difficulty_menu.visible = false
	get_tree().paused = false
	# La partie commence au premier palier.
	start_palier(0)

# Règle le nombre de monstres et leurs points de vie selon la difficulté.
func apply_difficulty(difficulty: Difficulty) -> void:
	# match = choisit le bloc qui correspond à la difficulté.
	match difficulty:
		Difficulty.FACILE:
			base_kill_goal = 3
			base_max_alive = 2
			spawner.enemy_health = 1
		Difficulty.MOYEN:
			base_kill_goal = 4
			base_max_alive = 3
			spawner.enemy_health = 2
		Difficulty.DIFFICILE:
			base_kill_goal = 5
			base_max_alive = 4
			spawner.enemy_health = 3

# --- Génération des paliers ---
# Renvoie la hauteur de la marche numéro i : elle grandit à chaque palier.
# pow(a, i) = a multiplié par lui-même i fois.
func step_height(i: int) -> float:
	return first_step * pow(step_growth, i)

# Crée tous les paliers en escalier à partir d'une seule scène.
func generate_paliers() -> void:
	# Position du premier palier : (0, 0) par rapport au nœud Paliers.
	var pos := Vector2.ZERO
	# On répète palier_count fois.
	for i in palier_count:
		# On fabrique une copie de la scène palier.
		var palier = palier_scene.instantiate()
		# On la place à la position calculée.
		palier.position = pos
		# On l'ajoute dans le nœud Paliers : elle apparaît dans le niveau.
		$Paliers.add_child(palier)
		# On la garde dans la liste pour la retrouver plus tard.
		paliers.append(palier)
		# Le palier suivant sera plus à droite…
		pos.x += palier_spacing
		# …et plus haut (en 2D, un y négatif veut dire vers le haut).
		pos.y -= step_height(i)

# --- Déroulement d'un palier ---
# Lance la horde d'un palier.
func start_palier(index: int) -> void:
	# On retient le palier en cours et on remet les compteurs à zéro.
	current_palier = index
	kills = 0
	# Un kill de plus à faire à chaque palier.
	kill_goal = base_kill_goal + index
	leveled_up = false
	# Le saut de palier n'est pas disponible tant que le niveau n'est pas gagné.
	player.can_level_jump = false
	# Une horde plus nombreuse à chaque palier.
	spawner.max_alive = base_max_alive + index
	# Le spawner fait apparaître les monstres au SpawnPoint de ce palier.
	spawner.start(paliers[index].get_node("SpawnPoint").global_position)
	print("Palier ", index + 1, " : ", kill_goal, " kills pour gagner un niveau")

# Appelée par le spawner à chaque monstre tué.
func _on_enemy_killed() -> void:
	kills += 1
	print("Kills : ", kills, " / ", kill_goal)
	# Objectif atteint (et pas déjà gagné) : le joueur gagne un niveau.
	if not leveled_up and kills >= kill_goal:
		level_up()

# Le joueur a gagné un niveau sur le palier en cours.
func level_up() -> void:
	leveled_up = true
	# Si c'était le dernier palier : victoire, et on s'arrête là.
	if current_palier == paliers.size() - 1:
		victory()
		return
	# Le mur invisible du palier disparaît…
	paliers[current_palier].get_node("Gate").queue_free()
	# …et on calcule le saut nécessaire pour atteindre la marche suivante.
	# On récupère la gravité définie dans les paramètres du projet.
	var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")
	# Hauteur à atteindre, avec 10 % de marge pour être sûr d'arriver en haut.
	var height := step_height(current_palier) * 1.1
	# Formule de physique : vitesse de départ pour monter à cette hauteur.
	# Le signe moins, car monter = y négatif.
	player.level_jump_velocity = -sqrt(2.0 * gravity * height)
	# Le joueur peut maintenant utiliser son saut de palier (une seule fois).
	player.can_level_jump = true
	print("NIVEAU GAGNÉ ! Saut de palier débloqué, fuyez !")

# Appelée quand un corps entre dans la zone d'entrée d'un palier.
# body = ce qui est entré, index = numéro du palier (ajouté par .bind).
func _on_enter_zone(body: Node2D, index: int) -> void:
	# On lance la horde suivante seulement si c'est le joueur, que son niveau
	# est gagné, et que c'est bien le palier juste au-dessus.
	if body == player and leveled_up and index == current_palier + 1:
		start_palier(index)

# --- Fin de partie ---
# Victoire : on arrête les monstres et on affiche l'écran de fin.
func victory() -> void:
	spawner.stop()
	# On réutilise l'écran de game over en changeant juste son texte.
	$GameOverUI/VBoxContainer/Label.text = "VICTOIRE !"
	game_over_ui.visible = true
	get_tree().paused = true

# Appelée quand le joueur meurt (signal died du joueur).
func _on_player_died() -> void:
	# Plus de nouveaux monstres.
	spawner.stop()
	# On attend 1 seconde, le temps de voir l'animation de mort.
	await get_tree().create_timer(1.0).timeout
	# Puis on affiche le game over et on met le jeu en pause.
	game_over_ui.visible = true
	get_tree().paused = true

# Appelée quand on clique sur Rejouer.
func _on_replay_pressed() -> void:
	# On enlève la pause, puis on recharge le niveau depuis le début.
	get_tree().paused = false
	get_tree().reload_current_scene()
