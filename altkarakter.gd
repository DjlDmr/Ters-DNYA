extends CharacterBody2D

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@export var player_id: int = 2 

const SPEED = 300.0
const JUMP_VELOCITY = +400.0
var damage_cooldown = 0.0

func _physics_process(delta: float) -> void:
	# Damage cooldown sayacı
	if damage_cooldown > 0:
		damage_cooldown -= delta
	
	# Add the gravity.
	if not is_on_ceiling():
		velocity -= get_gravity() * delta
	
	# Handle jump.
	if Input.is_action_just_pressed("ui_accept") and is_on_ceiling():
		velocity.y = JUMP_VELOCITY
	
	# Get the input direction and handle the movement/deceleration.
	var direction := Input.get_axis("ui_left", "ui_right")
	if direction:
		if direction > 0.0:
			animated_sprite_2d.flip_h = false
		else:
			animated_sprite_2d.flip_h = true
		velocity.x = direction * SPEED
		animated_sprite_2d.play("Walk")
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		animated_sprite_2d.play("default")
	
	move_and_slide()

func _on_area_2d_body_entered(body):
	if body.is_in_group("obstacles") and damage_cooldown <= 0:
		var game_manager = get_tree().get_first_node_in_group("game_manager")
		if game_manager:
			if player_id == 1:
				game_manager.player1_take_damage(10)  # Game manager fonksiyonunu çağır
			else:
				game_manager.player2_take_damage(10)  # Game manager fonksiyonunu çağır
			damage_cooldown = 1.0
