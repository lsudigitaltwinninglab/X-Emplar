extends CharacterBody3D

@export_category("Character")
@export var npc_name: String = "NPC"

@export_category("Animations")
@export var starting_animation: String = "idle_front"
@export var walk_animation: String = "walk_side"
@export var flip_sprite: bool = false

@export_category("Patrol")
@export var patrol_enabled: bool = false
@export var idle_duration: float = 5.0
@export var patrol_distance: float = 3.0
@export var walk_speed: float = 1.0
@export var acceleration: float = 2.0
@export var deceleration: float = 2.0

@onready var sprite: AnimatedSprite3D = $AnimatedSprite3D
@onready var area = $Area3D
@onready var prompt = $Label3D

var start_position: Vector3
var end_position: Vector3
var target_position: Vector3

var walking: bool = false
var moving_right: bool = true
var idle_timer: float = 0.0


func _ready():
	prompt.visible = false

	start_position = global_position
	end_position = start_position + Vector3(patrol_distance, 0, 0)
	target_position = end_position

	idle_timer = idle_duration
	sprite.flip_h = flip_sprite

	play_animation(starting_animation)


func _physics_process(delta):
	if not patrol_enabled:
		return

	if walking:
		var direction = target_position - global_position
		direction.y = 0

		var distance = direction.length()

		if distance <= 0.02:
			stop_walking()
			return

		#Helps blend walk and idle like with the player 
		var braking_speed = sqrt(2.0 * deceleration * distance)
		var target_speed = min(walk_speed, braking_speed)

		var target_velocity = direction.normalized() * target_speed

		# Accelerate or decelerate gradually.
		if velocity.length() < target_speed:
			velocity = velocity.move_toward(
				target_velocity, acceleration * delta
			)
		else:
			velocity = velocity.move_toward(
				target_velocity, deceleration * delta
			)

		# Prevent overshooting the destination
		if velocity.length() * delta > distance:
			velocity = direction.normalized() * (distance / delta)

		move_and_slide()

		# Match animation speed to movement speed
		sprite.speed_scale = clamp(
			velocity.length() / max(walk_speed, 0.001),
			0.3,
			1.0
		)

	else:
		idle_timer -= delta

		if idle_timer <= 0.0:
			start_walking()


func start_walking():
	walking = true

	if moving_right:
		target_position = end_position
		sprite.flip_h = flip_sprite
	else:
		target_position = start_position
		sprite.flip_h = not flip_sprite

	sprite.speed_scale = 0.3
	play_animation(walk_animation)


func stop_walking():
	velocity = Vector3.ZERO
	walking = false
	idle_timer = idle_duration

	sprite.speed_scale = 1.0
	play_animation(starting_animation)

	moving_right = not moving_right


func play_animation(animation_name: String):
	if sprite.sprite_frames == null:
		return

	if sprite.sprite_frames.has_animation(animation_name):
		sprite.play(animation_name)
	else:
		print(npc_name, ": Animation not found: ", animation_name)
