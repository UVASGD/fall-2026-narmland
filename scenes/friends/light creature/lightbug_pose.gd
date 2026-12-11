extends RigidBody2D

@onready var sprite_texture = $Sprite2D

const AWAKE = preload("res://assets/lightbug.png")
const SLEEP = preload("res://assets/lightbug_sleep.png")
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if linear_velocity != Vector2(0, 0):
		sprite_texture.texture = SLEEP
	else:
		sprite_texture.texture = AWAKE
