extends Control

const NOTION_URL := "https://app.notion.com/p/421a095dac198167a1c8fde321f25f0b"

func _ready() -> void:
	$VBoxContainer/TutoButton.pressed.connect(_on_tuto_pressed)
	$VBoxContainer/DevoirButton.pressed.connect(_on_devoir_pressed)
	$VBoxContainer/NotionButton.pressed.connect(_on_notion_pressed)
	$VBoxContainer/CreditButton.pressed.connect(_on_credit_pressed)
func _on_tuto_pressed() -> void:
	get_tree().change_scene_to_file("res://Tuto/Scenes/game.tscn")

func _on_devoir_pressed() -> void:
	get_tree().change_scene_to_file("res://Game/Scenes/exam.tscn")

func _on_notion_pressed() -> void:
	OS.shell_open(NOTION_URL)   # ouvre le lien dans le navigateur

func _on_credit_pressed() -> void :
	get_tree().change_scene_to_file("res://Game/Scenes/credits.tscn")
