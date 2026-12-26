# class_name donne un nom à ce script : « Enemy » devient un type utilisable
# partout dans le projet (comme CharacterBody2D). Les futures variantes
# de monstres (ogre, minotaure…) pourront hériter de ce script.
class_name Enemy
# Le monstre est un corps contrôlé par le code : on règle sa vitesse,
# puis move_and_slide() le déplace en tenant compte des collisions.
extends CharacterBody2D

# Signal envoyé quand le monstre meurt.
# Le spawner l'écoute pour compter les monstres tués.
signal died

# @export = réglable dans l'Inspector.
# Points de vie au départ (le spawner les change selon la difficulté).
@export var max_health := 1
# Vitesse de marche en pixels par seconde.
@export var speed := 20.0
# Dégâts infligés au joueur quand il touche le monstre.
@export var contact_damage := 1

# Points de vie actuels (int = nombre entier).
var health: int
# Vrai quand le monstre est mort (il ne bouge plus et ne blesse plus).
var is_dead := false
# Référence vers le joueur, pour savoir dans quelle direction marcher.
var player: Node2D

# @onready = ces variables sont remplies quand le nœud est prêt.
# Le dessin animé du monstre.
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
# Le « chef d'orchestre » des animations hurt (clignotement) et death.
@onready var anim_player: AnimationPlayer = $AnimationPlayer

# Appelée une seule fois, quand le monstre apparaît.
func _ready() -> void:
	# Le monstre commence avec toute sa vie.
	health = max_health
	# On cherche le premier nœud du groupe « player » : le héros.
	player = get_tree().get_first_node_in_group("player")

# Appelée à chaque pas de physique (60 fois par seconde).
# delta = temps écoulé depuis le pas précédent.
func _physics_process(delta: float) -> void:
	# S'il ne touche pas le sol, la gravité le fait tomber.
	if not is_on_floor():
		velocity += get_gravity() * delta
	# S'il ne touche pas le sol ET qu'il est vivant, la gravité le fait tomber.
	if not is_on_floor() and not is_dead:
		velocity += get_gravity() * delta
	# Mort : il ne bouge plus horizontalement.
	if is_dead:
		velocity.x = 0
	# Vivant, et le joueur existe :
	elif player:
		# Direction vers le joueur : 1 s'il est à droite, -1 à gauche.
		var direction := signf(player.global_position.x - global_position.x)
		# Vitesse horizontale vers le joueur.
		velocity.x = direction * speed
		# On retourne le dessin pour qu'il regarde vers le joueur.
		# scale.x = -1 retourne autour de l'origine du nœud (le corps reste en place).
		if direction != 0:
			sprite.scale.x = -1 if direction > 0 else 1
		# On joue l'animation de course, sauf si l'animation « hurt » est en cours.
		if sprite.animation != "hurt" or not sprite.is_playing():
			sprite.play("run")
	# Tant qu'il est vivant, il blesse ce qu'il touche :
	if not is_dead:
		# Boucle sur chaque corps présent dans sa zone de dégâts (DamageArea)…
		for body in $DamageArea.get_overlapping_bodies():
			# …et si ce corps sait encaisser des dégâts (le joueur), on le blesse.
			# L'invincibilité du joueur limite à 1 dégât par seconde.
			if body.has_method("take_damage"):
				body.take_damage(contact_damage)

	# Déplace le monstre selon sa vitesse, en glissant sur le sol et les murs.
	move_and_slide()

# Appelée par la hitbox de l'épée du joueur.
# amount = nombre de points de vie à retirer.
func take_damage(amount: int) -> void:
	# Un monstre déjà mort n'encaisse plus de coups.
	if is_dead:
		return
	# On retire les dégâts à sa vie.
	health -= amount
	# Plus de vie : il meurt.
	if health <= 0:
		die()
	# Sinon : animation de blessure et clignotement rouge.
	else:
		sprite.play("hurt")
		anim_player.play("hurt")

# Mort du monstre.
func die() -> void:
	# On marque le monstre comme mort.
	is_dead = true
	# On arrête tout mouvement : il reste sur place pendant son animation de mort.
	velocity = Vector2.ZERO
	# On marque le monstre comme mort.
	is_dead = true
	# On prévient le spawner (qui compte les kills).
	died.emit()
	# On coupe sa collision pour que l'épée ne le touche plus.
	# set_deferred : la modification se fait juste après le calcul physique en cours.
	$CollisionShape2D.set_deferred("disabled", true)
	# Animation de mort.
	sprite.play("death")
	# L'AnimationPlayer joue « death », puis appelle queue_free() à la fin
	# pour supprimer le monstre une fois l'animation terminée.
	anim_player.play("death")
	# Sa zone de dégâts arrête de détecter : un monstre mort ne blesse plus.
	$DamageArea.set_deferred("monitoring", false)
