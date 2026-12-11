extends Area2D

## Where a frog that touches this area is sent (its torso lands here)
@export var respawn_position := Vector2(2950, -14400)


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	var frog := body.get_parent().get_parent() as Frog
	if frog:
		teleport_frog.call_deferred(frog)


func teleport_frog(frog: Frog) -> void:
	if not is_instance_valid(frog):
		return
	var offset := respawn_position - frog.torso.global_position
	for part in frog.bodies:
		part.global_position += offset
		part.linear_velocity = Vector2.ZERO
		part.angular_velocity = 0.0
	# A frog with lock_x_movement would otherwise snap back to its old column
	frog._locked_x_pos += offset.x
