extends Node2D

@onready var player = $Player
@onready var game_over_ui: CanvasLayer = $GameOverUI

func _ready() -> void:
	game_over_ui.visible = false
	player.died.connect(_on_player_died)
	$GameOverUI/VBoxContainer/ReplayButton.pressed.connect(_on_replay_pressed)

func _on_player_died() -> void:
	await get_tree().create_timer(1.0).timeout   # le temps de voir l'animation de mort
	game_over_ui.visible = true
	get_tree().paused = true

func _on_replay_pressed() -> void:
	print("Rejouer cliqué")
	get_tree().paused = false
	get_tree().reload_current_scene()
