extends CharacterBody3D

@export var npc_name: String = "NPC"
@export var starting_animation: String = "idle_front"

@onready var sprite: AnimatedSprite3D = $AnimatedSprite3D
@onready var area = $Area3D
@onready var prompt = $Label3D

func _ready():
	prompt.visible = false

	print("NPC loaded: ", npc_name)
	print("Starting animation: ", starting_animation)

	if sprite.sprite_frames == null:
		print("ERROR: No SpriteFrames assigned!")
		return

	print("Available animations: ", sprite.sprite_frames.get_animation_names())

	if sprite.sprite_frames.has_animation(starting_animation):
		sprite.play(starting_animation)
		print("Playing: ", sprite.animation)
	else:
		print("ERROR: Starting animation not found!")
