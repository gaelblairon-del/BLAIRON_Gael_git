# class_name donne un nom à ce script : « EnemySpawner » devient un type
# utilisable ailleurs (exam.gd écrit « spawner: EnemySpawner »).
class_name EnemySpawner
# Un Node2D a une position dans le monde, mais rien à afficher : parfait
# pour un « gestionnaire » invisible qui crée les monstres.
extends Node2D

# Signal envoyé à chaque monstre tué. Le niveau (exam.gd) l'écoute
# pour compter les kills et savoir quand le joueur gagne un niveau.
signal enemy_killed

# @export = réglable dans l'Inspector.
# La scène du monstre à copier (enemy.tscn), gardée en mémoire (PackedScene).
@export var enemy_scene: PackedScene
# Temps en secondes entre deux apparitions de monstres.
@export var spawn_interval := 2.0
# Nombre maximum de monstres vivants en même temps.
# exam.gd l'augmente à chaque palier (horde plus nombreuse).
@export var max_alive := 3
# Points de vie donnés à chaque monstre créé (réglés par la difficulté).
@export var enemy_health := 1

# Position où les monstres apparaissent (donnée par le niveau à chaque palier).
# Vector2.ZERO = (0, 0) en attendant.
var spawn_position := Vector2.ZERO
# Nombre de monstres actuellement vivants.
var alive := 0

# Le Timer enfant, qui sonne toutes les spawn_interval secondes.
@onready var timer: Timer = $Timer

# Appelée une seule fois, quand le spawner apparaît dans la scène.
func _ready() -> void:
	# Chaque fois que le Timer sonne (signal timeout), on appelle _on_timer_timeout.
	timer.timeout.connect(_on_timer_timeout)

# Lance une horde sans fin à une position donnée.
# Appelée par exam.gd au début de chaque palier.
func start(position_spawn: Vector2) -> void:
	# On supprime d'abord la horde du palier précédent.
	clear_enemies()
	# On retient où faire apparaître les nouveaux monstres.
	spawn_position = position_spawn
	# On règle la durée du Timer…
	timer.wait_time = spawn_interval
	# …et on le lance : les monstres commencent à arriver.
	timer.start()

# Arrête les apparitions (game over, victoire).
func stop() -> void:
	timer.stop()

# Supprime tous les monstres encore présents.
func clear_enemies() -> void:
	# Boucle sur chaque nœud du groupe « enemies »…
	for enemy in get_tree().get_nodes_in_group("enemies"):
		# …et on le supprime proprement.
		enemy.queue_free()
	# Il n'y a plus aucun monstre vivant : on remet le compteur à zéro.
	# (Supprimés ainsi, ils n'envoient pas « died » : il faut le faire à la main.)
	alive = 0

# Appelée à chaque fois que le Timer sonne.
func _on_timer_timeout() -> void:
	# S'il y a déjà assez de monstres à l'écran, on n'en crée pas de nouveau.
	if alive >= max_alive:
		return
	# Sinon, on en fait apparaître un.
	spawn_enemy()

# Crée un nouveau monstre.
func spawn_enemy() -> void:
	# On fabrique une copie de la scène du monstre.
	var enemy = enemy_scene.instantiate()
	# On lui donne ses points de vie AVANT de l'ajouter à la scène,
	# pour que son _ready() utilise cette valeur.
	enemy.max_health = enemy_health
	# On le place au point d'apparition du palier.
	enemy.global_position = spawn_position
	# On écoute sa mort : quand il enverra « died », _on_enemy_died sera appelée.
	enemy.died.connect(_on_enemy_died)
	# On le range dans le groupe « enemies », pour pouvoir le retrouver plus tard
	# (dans clear_enemies).
	enemy.add_to_group("enemies")
	# On l'ajoute dans la scène, à côté du spawner (dans Exam) : il apparaît.
	get_parent().add_child(enemy)
	# Un monstre vivant de plus.
	alive += 1

# Appelée quand un monstre créé par ce spawner meurt.
func _on_enemy_died() -> void:
	# Un monstre vivant de moins : une place se libère pour en créer un autre.
	alive -= 1
	# On prévient le niveau qu'un monstre a été tué.
	enemy_killed.emit()
