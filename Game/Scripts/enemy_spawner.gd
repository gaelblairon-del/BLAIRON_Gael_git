class_name EnemySpawner
extends Node2D

signal enemy_killed

@export var enemy_scene: PackedScene
@export var spawn_interval := 2.0
@export var max_alive := 3          # réglé par le niveau à chaque palier
@export var enemy_health := 1

var spawn_position := Vector2.ZERO
var alive := 0

@onready var timer: Timer = $Timer

func _ready() -> void:
	timer.timeout.connect(_on_timer_timeout)

# Lance une horde sans fin à une position donnée
func start(position_spawn: Vector2) -> void:
	clear_enemies()
	spawn_position = position_spawn
	timer.wait_time = spawn_interval
	timer.start()

func stop() -> void:
	timer.stop()

# Supprime la horde du palier précédent
func clear_enemies() -> void:
	for enemy in get_tree().get_nodes_in_group("enemies"):
		enemy.queue_free()
	alive = 0

func _on_timer_timeout() -> void:
	if alive >= max_alive:
		return
	spawn_enemy()

func spawn_enemy() -> void:
	var enemy = enemy_scene.instantiate()
	enemy.max_health = enemy_health
	enemy.global_position = spawn_position
	enemy.died.connect(_on_enemy_died)
	enemy.add_to_group("enemies")
	get_parent().add_child(enemy)
	alive += 1

func _on_enemy_died() -> void:
	alive -= 1
	enemy_killed.emit()
