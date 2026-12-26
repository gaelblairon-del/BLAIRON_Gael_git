# Script du menu principal, attaché à la racine « Menu ».
# Il hérite de Control, le type de base des nœuds d'interface (UI).
extends Control

# Adresse de la page Notion du projet, ouverte par le bouton Notion.
# const = valeur fixe ; := Godot devine le type (du texte).
const NOTION_URL := "https://app.notion.com/p/421a095dac198167a1c8fde321f25f0b"

# Appelée une seule fois, à l'ouverture du menu.
func _ready() -> void:
	# On relie le clic (signal pressed) de chaque bouton à sa fonction.
	# Les boutons sont rangés dans le VBoxContainer.
	$VBoxContainer/TutoButton.pressed.connect(_on_tuto_pressed)
	$VBoxContainer/DevoirButton.pressed.connect(_on_devoir_pressed)
	$VBoxContainer/NotionButton.pressed.connect(_on_notion_pressed)
	$VBoxContainer/CreditButton.pressed.connect(_on_credit_pressed)

# Bouton « Jeu 1 » : on remplace le menu par la scène du jeu du tuto.
func _on_tuto_pressed() -> void:
	get_tree().change_scene_to_file("res://Tuto/Scenes/game.tscn")

# Bouton « Devoir » : on remplace le menu par la scène du jeu d'examen.
func _on_devoir_pressed() -> void:
	get_tree().change_scene_to_file("res://Game/Scenes/exam.tscn")

# Bouton « Notion » : on ouvre la page Notion dans le navigateur.
func _on_notion_pressed() -> void:
	OS.shell_open(NOTION_URL)

# Bouton « Crédits » : on remplace le menu par la scène des crédits.
func _on_credit_pressed() -> void:
	get_tree().change_scene_to_file("res://Game/Scenes/credits.tscn")
