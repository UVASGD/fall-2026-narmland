extends Node2D

@onready var narmScene = preload("res://scenes/narm.tscn")
@onready var narm2Scene = preload("res://scenes/Narm2.0/narm_2_0.tscn")
var cam_node
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Global.level = 1
	narm_revive() # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("revive"):
		for child in get_tree().get_nodes_in_group("narm"):
			# queue_free waits until the end of the frame, so stop the old Narm now,
			# or it can set Global.narmDead again and kill the new one
			child.process_mode = Node.PROCESS_MODE_DISABLED
			child.queue_free()
		Global.narmDead = false
		narm_revive()
	Global.camYPos = cam_node.global_position.y

func narm_revive() -> void:
	print("revive")
	var narmInstance = narmScene.instantiate()
	narmInstance.z_index = 10
	for child in narmInstance.get_children():
		if child is RigidBody2D:
			for cam in child.get_children():
				if cam is Camera2D:
					cam_node = cam 
	add_child(narmInstance)


func _on_end_area_body_entered(body: Node2D) -> void:
	if body.name.begins_with("narmbody"):
		go_to_end_screen()


func _on_end_area_2_body_entered(body: Node2D) -> void:
	if body.name.begins_with("narmbody"):
		go_to_end_screen()


func go_to_end_screen() -> void:
	# change_scene_to_file removes this level from the tree right away, so a
	# second trigger in the same frame would find get_tree() == null
	if not is_inside_tree():
		return
	get_tree().change_scene_to_file("res://user_interface/Menus/end_screen.tscn")


	
