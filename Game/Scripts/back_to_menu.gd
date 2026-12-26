# Ce script hérite de CanvasLayer : le bouton reste fixe à l'écran,
# même quand la caméra suit le joueur.
extends CanvasLayer

# Chemin de la scène du menu principal.
# const = valeur fixe qui ne change jamais pendant le jeu.
# := = Godot devine tout seul le type (ici du texte, un String).
const MENU_SCENE := "res://Game/Scenes/menu.tscn"

# _ready() est appelée automatiquement une seule fois,
# quand le nœud apparaît dans la scène.
# -> void signifie que la fonction ne renvoie rien.
func _ready() -> void:
	# Le nœud continue de fonctionner même quand le jeu est en pause
	# (game over, menu de difficulté), sinon le bouton ne répondrait plus.
	process_mode = Node.PROCESS_MODE_ALWAYS
	# On relie le signal « pressed » (clic) du bouton enfant MenuButton
	# à la fonction go_to_menu : un clic sur le bouton appelle go_to_menu().
	$MenuButton.pressed.connect(go_to_menu)

# _unhandled_input() est appelée automatiquement à chaque touche ou clic
# qui n'a pas déjà été utilisé par l'interface.
# event contient les informations sur la touche ou le clic.
func _unhandled_input(event: InputEvent) -> void:
	# Si la touche correspond à l'action « ui_cancel » (Échap par défaut)…
	if event.is_action_pressed("ui_cancel"):
		# …on retourne au menu, exactement comme avec le bouton.
		go_to_menu()

# Fonction qui ramène au menu principal.
# Elle est appelée par le bouton ET par la touche Échap.
func go_to_menu() -> void:
	# On enlève la pause : sinon le menu s'ouvrirait figé.
	get_tree().paused = false
	# On remet la vitesse normale du jeu (1 = normal),
	# au cas où on quitte pendant le ralenti de la mort.
	# Engine.time_scale est global : il resterait actif dans la scène suivante.
	Engine.time_scale = 1.0
	# On remplace la scène actuelle par celle du menu.
	get_tree().change_scene_to_file(MENU_SCENE)
