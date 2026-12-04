extends Area2D

@export var potato_scene: PackedScene
@export var respawn_position_x: int
@export var respawn_position_y: int


func _ready() -> void:
	pass


func _process(delta: float) -> void:
	pass
	

func _on_body_entered(body: Node2D) -> void:
	print("BODY ENTERED")
	if body is Potato:
		respawn_potato(body)
		

func respawn_potato(body):
	var parent = body.get_parent()
	
	body.queue_free()
	
	var respawn_position = Vector2(respawn_position_x, respawn_position_y)
	var new_potato = potato_scene.instantiate()
	parent.add_child(new_potato)
	new_potato.global_position = respawn_position
	print("RESPAWN")
