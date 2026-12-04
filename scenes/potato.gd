class_name Potato
extends RigidBody2D


func _ready() -> void:
	pass # Replace with function body.


func _process(delta: float) -> void:
	pass


func respawn(respawn_position: Vector2):
	print("Respawn")
	global_position = respawn_position
	linear_velocity =Vector2.ZERO
	angular_velocity = 0.0
