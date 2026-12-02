extends CharacterBody3D

@export var npc_name: String = "NPC"
@export var starting_animation: String = "idle_front"

@onready var sprite = $AnimatedSprite3D
@onready var area = $Area3D
@onready var prompt = $Label3D

func _ready():
	prompt.visible = false

	if sprite.sprite_frames.has_animation(starting_animation):
		sprite.play(starting_animation)
