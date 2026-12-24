class_name Enemy
extends CharacterBody2D

signal died   # servira au compteur de monstres tués

@export var max_health := 1
@export var speed := 20.0
@export var contact_damage := 1

var health: int
var is_dead := false
var player: Node2D

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var anim_player: AnimationPlayer = $AnimationPlayer

func _ready() -> void:
	health = max_health
	player = get_tree().get_first_node_in_group("player")

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	if is_dead:
		velocity.x = 0
	elif player:
		# Marche vers le joueur
		var direction := signf(player.global_position.x - global_position.x)
		velocity.x = direction * speed
		if direction != 0:
			sprite.scale.x = -1 if direction > 0 else 1
		if sprite.animation != "hurt" or not sprite.is_playing():
			sprite.play("run")
	if not is_dead:
		for body in $DamageArea.get_overlapping_bodies():
			if body.has_method("take_damage"):
				body.take_damage(contact_damage)

	move_and_slide()

# Appelée par la hitbox de l'épée du joueur
func take_damage(amount: int) -> void:
	if is_dead:
		return
	health -= amount
	if health <= 0:
		die()
	else:
		sprite.play("hurt")
		anim_player.play("hurt")

func die() -> void:
	is_dead = true
	died.emit()
	$CollisionShape2D.set_deferred("disabled", true)  # l'épée ne le touche plus
	sprite.play("death")
	anim_player.play("death")  # appelle queue_free() à la fin
	$DamageArea.set_deferred("monitoring", false)
