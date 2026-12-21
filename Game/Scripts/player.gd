extends CharacterBody2D

const SPEED := 130.0
const JUMP_VELOCITY := -300.0

@export var damage := 1

var is_attacking := false

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var anim_player: AnimationPlayer = $AnimationPlayer
@onready var hitbox: Area2D = $Hitbox

func _ready() -> void:
	hitbox.body_entered.connect(_on_hitbox_body_entered)

func _physics_process(delta: float) -> void:
	# Gravité
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Saut
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Attaque
	if Input.is_action_just_pressed("attack") and not is_attacking:
		start_attack()

	# Déplacement (le héros s'arrête pour frapper au sol)
	var direction := Input.get_axis("move_left", "move_right")
	if is_attacking and is_on_floor():
		velocity.x = 0
	elif direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	# Orientation du sprite ET de l'épée (pas pendant une attaque)
	if direction and not is_attacking:
		sprite.flip_h = direction < 0
		hitbox.scale.x = -1 if direction < 0 else 1

	# Animations (l'attaque est prioritaire)
	if not is_attacking:
		if is_on_floor():
			sprite.play("idle" if direction == 0 else "run")
		else:
			sprite.play("jump" if velocity.y < 0 else "fall")
	if not $Hitbox/CollisionShape2D.disabled:
		print("dans la hitbox : ", hitbox.get_overlapping_bodies())
	move_and_slide()

func start_attack() -> void:
	print("attaque lancée")
	is_attacking = true
	sprite.play("attack")
	anim_player.play("attack")

# Appelée par l'AnimationPlayer à la fin de l'animation "attack"
func end_attack() -> void:
	is_attacking = false

func _on_hitbox_body_entered(body: Node2D) -> void:
	print("hitbox touche : ", body.name)
	if body.has_method("take_damage"):
		body.take_damage(damage)
