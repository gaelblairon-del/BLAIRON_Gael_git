extends Node2D

@export var palier_scene: PackedScene
@export var palier_count := 3         # 3 pour l'examen, 133 pour le jeu final
@export var palier_spacing := 400.0   # distance horizontale entre deux paliers
@export var first_step := 40.0        # hauteur de la première marche (ridicule, c'est voulu)
@export var step_growth := 1.15       # chaque marche est 15 % plus haute
@export var base_kill_goal := 3       # kills pour gagner un niveau au premier palier
@export var base_max_alive := 3       # taille de la horde au premier palier

var paliers: Array = []
var current_palier := 0
var kills := 0
var kill_goal := 0
var leveled_up := false

@onready var player = $Player
@onready var game_over_ui: CanvasLayer = $GameOverUI
@onready var spawner: EnemySpawner = $EnemySpawner

func _ready() -> void:
	generate_paliers()

	game_over_ui.visible = false
	player.died.connect(_on_player_died)
	$GameOverUI/VBoxContainer/ReplayButton.pressed.connect(_on_replay_pressed)
	spawner.enemy_killed.connect(_on_enemy_killed)

	for i in paliers.size():
		paliers[i].get_node("EnterZone").body_entered.connect(_on_enter_zone.bind(i))

	start_palier(0)

# --- Génération des paliers ---
func step_height(i: int) -> float:
	return first_step * pow(step_growth, i)

func generate_paliers() -> void:
	var pos := Vector2.ZERO
	for i in palier_count:
		var palier = palier_scene.instantiate()
		palier.position = pos
		$Paliers.add_child(palier)
		paliers.append(palier)
		pos.x += palier_spacing
		pos.y -= step_height(i)

# --- Déroulement d'un palier ---
func start_palier(index: int) -> void:
	current_palier = index
	kills = 0
	kill_goal = base_kill_goal + index        # un kill de plus par palier
	leveled_up = false
	player.can_level_jump = false
	spawner.max_alive = base_max_alive + index   # horde plus nombreuse à chaque palier
	spawner.start(paliers[index].get_node("SpawnPoint").global_position)
	print("Palier ", index + 1, " : ", kill_goal, " kills pour gagner un niveau")

func _on_enemy_killed() -> void:
	kills += 1
	print("Kills : ", kills, " / ", kill_goal)
	if not leveled_up and kills >= kill_goal:
		level_up()

func level_up() -> void:
	leveled_up = true
	if current_palier == paliers.size() - 1:
		victory()
		return
	# Le mur invisible tombe et le saut de palier se débloque : la horde continue, il faut fuir !
	paliers[current_palier].get_node("Gate").queue_free()
	var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")
	var height := step_height(current_palier) * 1.1
	player.level_jump_velocity = -sqrt(2.0 * gravity * height)
	player.can_level_jump = true
	print("NIVEAU GAGNÉ ! Saut de palier débloqué, fuyez !")

func _on_enter_zone(body: Node2D, index: int) -> void:
	if body == player and leveled_up and index == current_palier + 1:
		start_palier(index)

# --- Fin de partie ---
func victory() -> void:
	spawner.stop()
	$GameOverUI/VBoxContainer/Label.text = "VICTOIRE !"
	game_over_ui.visible = true
	get_tree().paused = true

func _on_player_died() -> void:
	spawner.stop()
	await get_tree().create_timer(1.0).timeout
	game_over_ui.visible = true
	get_tree().paused = true

func _on_replay_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()
