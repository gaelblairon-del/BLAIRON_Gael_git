class_name EnemySpawner
extends Node2D

signal enemy_killed   # prévient le jeu à chaque monstre tué

@export var enemy_scene: PackedScene
@export var spawn_interval := 2.0
@export var max_alive := 3
@export var enemy_health := 1

var enemies_to_spawn := 0   # combien en créer pour ce palier
var spawned := 0            # combien déjà créés
var alive := 0              # combien encore vivants

@onready var timer: Timer = $Timer
@onready var left_edge: Marker2D = $LeftEdge

func _ready() -> void:
	timer.timeout.connect(_on_timer_timeout)

# Lance les apparitions pour un palier
func start(count: int) -> void:
	enemies_to_spawn = count
	spawned = 0
	alive = 0
	timer.wait_time = spawn_interval
	timer.start()

func stop() -> void:
	timer.stop()

func _on_timer_timeout() -> void:
	if spawned >= enemies_to_spawn or alive >= max_alive:
		return
	spawn_enemy()

func spawn_enemy() -> void:
	var enemy = enemy_scene.instantiate()
	enemy.max_health = enemy_health
	enemy.global_position = left_edge.global_position
	enemy.died.connect(_on_enemy_died)
	get_parent().add_child(enemy)
	spawned += 1
	alive += 1

func _on_enemy_died() -> void:
	alive -= 1
	enemy_killed.emit()
