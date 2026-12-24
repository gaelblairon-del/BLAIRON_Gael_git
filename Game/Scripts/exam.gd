extends Node2D

@export var kill_goal := 5    # monstres à tuer pour finir le palier

var kills := 0

@onready var spawner: EnemySpawner = $EnemySpawner
@onready var player = $Player
@onready var game_over_ui: CanvasLayer = $GameOverUI

func _ready() -> void:
	game_over_ui.visible = false
	player.died.connect(_on_player_died)
	$GameOverUI/VBoxContainer/ReplayButton.pressed.connect(_on_replay_pressed)
	spawner.enemy_killed.connect(_on_enemy_killed)
	spawner.start(kill_goal)
	
func _on_player_died() -> void:
	await get_tree().create_timer(1.0).timeout   # le temps de voir l'animation de mort
	game_over_ui.visible = true
	get_tree().paused = true
	spawner.stop()
	
func _on_replay_pressed() -> void:
	print("Rejouer cliqué")
	get_tree().paused = false
	get_tree().reload_current_scene()
	
func _on_enemy_killed() -> void:
	kills += 1
	print("Monstres tués : ", kills, " / ", kill_goal)   # test, le HUD viendra plus tard
	if kills >= kill_goal:
		palier_complete()

func palier_complete() -> void:
	spawner.stop()
	print("Palier terminé !")   # la montée au palier suivant, c'est la session 3
