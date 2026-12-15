extends CanvasLayer

const MENU_SCENE := "res://Game/Scenes/menu.tscn"   

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS   # marche même si le jeu est en pause
	$MenuButton.pressed.connect(go_to_menu)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):  # touche Échap
		go_to_menu()

func go_to_menu() -> void:
	get_tree().paused = false
	Engine.time_scale = 1.0   # au cas où on quitte pendant le ralenti de la mort
	get_tree().change_scene_to_file(MENU_SCENE)
