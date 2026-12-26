# Script du héros. Il hérite de CharacterBody2D : un corps contrôlé par le code
# (on règle sa vitesse, puis move_and_slide() le déplace avec les collisions).
extends CharacterBody2D

# Signal envoyé quand les PV changent (pour le HUD) : PV actuels et PV max.
signal health_changed(current: int, max_health: int)
# Signal envoyé quand le héros meurt (exam.gd affiche le game over).
signal died

# Constantes : elles ne changent jamais pendant le jeu.
const SPEED := 130.0                # vitesse de marche en pixels par seconde
const JUMP_VELOCITY := -300.0       # saut de combat (négatif = vers le haut)

# Réglages modifiables dans l'Inspector.
@export var damage := 1                 # dégâts d'un coup d'épée
@export var max_health := 3             # PV au départ
@export var invincibility_time := 1.0   # secondes d'invincibilité après un coup reçu

# --- État du héros ---
var health: int                         # PV actuels
var level_jump_velocity := 0.0          # saut de palier : calculé par exam.gd à chaque niveau gagné
var can_level_jump := false             # vrai quand le saut de palier est débloqué
var is_attacking := false               # en train de donner un coup d'épée
var is_hurt := false                    # en train de jouer l'animation de blessure
var is_invincible := false              # intouchable juste après un coup reçu
var is_dead := false                    # mort : plus aucun contrôle

# Références vers les nœuds enfants (remplies quand le nœud est prêt).
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var anim_player: AnimationPlayer = $AnimationPlayer
@onready var hitbox: Area2D = $Hitbox

# Appelée une seule fois, quand le héros apparaît.
func _ready() -> void:
	# Le héros commence avec tous ses PV.
	health = max_health
	# Quand un corps entre dans la zone de l'épée, on appelle _on_hitbox_body_entered.
	hitbox.body_entered.connect(_on_hitbox_body_entered)
	# On annonce les PV de départ, un peu plus tard (call_deferred), pour laisser
	# le temps au HUD de se connecter au signal.
	health_changed.emit.call_deferred(health, max_health)

# Appelée à chaque pas de physique (60 fois par seconde).
func _physics_process(delta: float) -> void:
	# S'il ne touche pas le sol, la gravité le fait tomber.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Mort : il ne bouge plus horizontalement, il continue juste de tomber,
	# et on quitte la fonction (return) pour ignorer toutes les commandes.
	if is_dead:
		velocity.x = 0
		move_and_slide()
		return

	# Saut de combat : seulement s'il est au sol.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Saut de palier : seulement s'il est débloqué et que le héros est au sol.
	# Il ne sert qu'une fois : on le rebloque juste après.
	if Input.is_action_just_pressed("level_jump") and can_level_jump and is_on_floor():
		velocity.y = level_jump_velocity
		can_level_jump = false

	# Attaque : impossible pendant une autre attaque ou pendant une blessure.
	if Input.is_action_just_pressed("attack") and not is_attacking and not is_hurt:
		start_attack()

	# Direction voulue : -1 (gauche), 0 (rien) ou 1 (droite).
	var direction := Input.get_axis("move_left", "move_right")
	# Il s'arrête pour frapper quand il est au sol.
	if is_attacking and is_on_floor():
		velocity.x = 0
	# Sinon il avance dans la direction voulue…
	elif direction:
		velocity.x = direction * SPEED
	# …ou il freine en douceur jusqu'à s'arrêter.
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	# On retourne le dessin et la zone de l'épée selon la direction
	# (pas pendant une attaque, pour ne pas changer de côté en plein coup).
	if direction and not is_attacking:
		sprite.flip_h = direction < 0
		hitbox.scale.x = -1 if direction < 0 else 1

	# Choix de l'animation, sauf pendant une attaque ou une blessure (prioritaires).
	if not is_attacking and not is_hurt:
		if is_on_floor():
			# Au sol : immobile ou en train de courir.
			sprite.play("idle" if direction == 0 else "run")
		else:
			# En l'air : en train de monter ou de retomber.
			sprite.play("jump" if velocity.y < 0 else "fall")

	# Déplace le héros selon sa vitesse, en glissant sur le sol et les murs.
	move_and_slide()

# --- Attaque ---
# Lance un coup d'épée.
func start_attack() -> void:
	is_attacking = true
	# Animation du dessin.
	sprite.play("attack")
	# L'AnimationPlayer allume la hitbox au bon moment, puis appelle end_attack().
	anim_player.play("attack")

# Fin du coup d'épée, appelée par l'AnimationPlayer à la fin de « attack ».
func end_attack() -> void:
	is_attacking = false

# Appelée quand un corps entre dans la zone de l'épée.
func _on_hitbox_body_entered(body: Node2D) -> void:
	# L'épée ne touche jamais le héros lui-même.
	if body == self:
		return
	# Si ce corps sait encaisser des dégâts (un monstre), on le blesse.
	if body.has_method("take_damage"):
		body.take_damage(damage)

# --- Dégâts reçus ---
# Appelée par les monstres qui touchent le héros.
func take_damage(amount: int) -> void:
	# Mort ou invincible : il n'encaisse rien.
	if is_dead or is_invincible:
		return
	# On retire les dégâts et on prévient le HUD.
	health -= amount
	health_changed.emit(health, max_health)
	# Plus de PV : il meurt. Sinon, il est seulement blessé.
	if health <= 0:
		die()
	else:
		hurt()

# Le héros est blessé (mais pas mort).
func hurt() -> void:
	is_hurt = true
	# Il devient invincible un moment, pour ne pas perdre tous ses PV d'un coup.
	is_invincible = true
	# Un coup reçu interrompt son attaque…
	is_attacking = false
	# …et éteint son épée.
	$Hitbox/CollisionShape2D.set_deferred("disabled", true)
	# Animation de blessure du dessin.
	sprite.play("hurt")
	# Clignotement rouge, puis appel de end_hurt() à la fin.
	anim_player.play("hurt")
	# On attend la fin de l'invincibilité…
	await get_tree().create_timer(invincibility_time).timeout
	# …puis il peut de nouveau être touché.
	is_invincible = false

# Fin de l'animation de blessure, appelée par l'AnimationPlayer.
func end_hurt() -> void:
	is_hurt = false

# Mort du héros.
func die() -> void:
	is_dead = true
	is_attacking = false
	# On arrête l'AnimationPlayer : une attaque en cours ne doit pas
	# rallumer l'épée après la mort.
	anim_player.stop()
	# On éteint l'épée.
	$Hitbox/CollisionShape2D.set_deferred("disabled", true)
	# Animation de mort.
	sprite.play("die")
	# On prévient exam.gd, qui affichera le game over.
	died.emit()
