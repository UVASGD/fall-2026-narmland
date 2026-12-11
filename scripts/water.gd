extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


var submerged_bodies: Array[Node2D] = []


func _on_area_2d_body_shape_entered(body_rid: RID, body: Node2D, body_shape_index: int, local_shape_index: int) -> void:
	print("body ENTERed water ", body.name)
	submerged_bodies.append(body)


func _on_area_2d_body_shape_exited(body_rid: RID, body: Node2D, body_shape_index: int, local_shape_index: int) -> void:
	print("body EXITed water ", body.name)
	submerged_bodies.erase(body)


func _physics_process(delta: float) -> void:
	for body in submerged_bodies:
		if body is RigidBody2D:
			var body_rect: Rect2 = _get_rect(body)
			if body_rect.get_area() <= 0.0:
				continue   # no usable shape; avoid dividing by zero
			var self_rect: Rect2 = _get_rect(self.get_node("Area2D"))
			var multiplier: float = self_rect.intersection(body_rect).get_area() / body_rect.get_area()
			body.apply_central_force(Vector2(0, -1500 * body.mass * multiplier))
			body.apply_central_force(Vector2(0, -0.2 * body.linear_velocity.y))


func _get_rect(node: Node2D) -> Rect2:
	var col_shape: CollisionShape2D = node.get_node_or_null("CollisionShape2D")
	if col_shape == null:
		return Rect2()
	var size: Vector2 = col_shape.shape.get_rect().size * col_shape.global_scale
	var top_left: Vector2 = col_shape.global_position - (size / 2.0)
	# A flipped (negative) scale gives a negative size, which Rect2 can't
	# intersect; abs() turns it back into a normal rectangle
	return Rect2(top_left, size).abs()
