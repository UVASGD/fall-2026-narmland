extends RigidBody2D

@onready var sprite_texture = $Sprite2D

const AWAKE = preload("res://assets/lightbug.png")
const SLEEP = preload("res://assets/lightbug_sleep.png")

@export var still_speed := 10.0


func _process(_delta: float) -> void:
	if linear_velocity.length() > still_speed:
		sprite_texture.texture = AWAKE
	else:
		sprite_texture.texture = SLEEP
