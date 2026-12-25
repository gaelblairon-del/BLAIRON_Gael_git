extends CharacterBody2D

signal health_changed(current: int, max_health: int)
signal died

const SPEED := 130.0
const JUMP_VELOCITY := -300.0       # saut de combat : ne change jamais

@export var damage := 1
@export var max_health := 3
@export var invincibility_time := 1.0

var health: int
var level_jump_velocity := 0.0      # saut de palier : calculé à chaque niveau gagné
var can_level_jump := false
var is_attacking := false
var is_hurt := false
var is_invincible := false
var is_dead := false

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var anim_player: AnimationPlayer = $AnimationPlayer
@onready var hitbox: Area2D = $Hitbox

func _ready() -> void:
	health = max_health
	hitbox.body_entered.connect(_on_hitbox_body_entered)
	health_changed.emit.call_deferred(health, max_health)

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	if is_dead:
		velocity.x = 0
		move_and_slide()
		return

	# Saut de combat
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Saut de palier (une seule fois par niveau gagné)
	if Input.is_action_just_pressed("level_jump") and can_level_jump and is_on_floor():
		velocity.y = level_jump_velocity
		can_level_jump = false

	# Attaque
	if Input.is_action_just_pressed("attack") and not is_attacking and not is_hurt:
		start_attack()

	# Déplacement
	var direction := Input.get_axis("move_left", "move_right")
	if is_attacking and is_on_floor():
		velocity.x = 0
	elif direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	# Orientation du sprite et de l'épée
	if direction and not is_attacking:
		sprite.flip_h = direction < 0
		hitbox.scale.x = -1 if direction < 0 else 1

	# Animations
	if not is_attacking and not is_hurt:
		if is_on_floor():
			sprite.play("idle" if direction == 0 else "run")
		else:
			sprite.play("jump" if velocity.y < 0 else "fall")

	move_and_slide()

# --- Attaque ---
func start_attack() -> void:
	is_attacking = true
	sprite.play("attack")
	anim_player.play("attack")

func end_attack() -> void:   # appelée par l'AnimationPlayer
	is_attacking = false

func _on_hitbox_body_entered(body: Node2D) -> void:
	if body == self:
		return
	if body.has_method("take_damage"):
		body.take_damage(damage)

# --- Dégâts reçus ---
func take_damage(amount: int) -> void:
	if is_dead or is_invincible:
		return
	health -= amount
	health_changed.emit(health, max_health)
	if health <= 0:
		die()
	else:
		hurt()

func hurt() -> void:
	is_hurt = true
	is_invincible = true
	is_attacking = false
	$Hitbox/CollisionShape2D.set_deferred("disabled", true)
	sprite.play("hurt")
	anim_player.play("hurt")
	await get_tree().create_timer(invincibility_time).timeout
	is_invincible = false

func end_hurt() -> void:   # appelée par l'AnimationPlayer
	is_hurt = false

func die() -> void:
	is_dead = true
	is_attacking = false
	$Hitbox/CollisionShape2D.set_deferred("disabled", true)
	sprite.play("die")
	died.emit()
