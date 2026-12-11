extends CanvasModulate


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	visible = false


func _is_narm_body(body: Node2D) -> bool:
	return body.name == "narmbody" and body.get_parent() is Narm


func _on_area_2d_body_entered(body: Node2D) -> void:
	if _is_narm_body(body):
		visible = true


func _on_area_2d_body_exited(body: Node2D) -> void:
	if _is_narm_body(body):
		visible = false
