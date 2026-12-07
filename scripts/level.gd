extends Node2D

@onready var narmScene = preload("res://scenes/narm.tscn")
@onready var narm2Scene = preload("res://scenes/Narm2.0/narm_2_0.tscn")
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	narm_revive() # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("revive"):
		for child in get_tree().get_nodes_in_group("narm"):
			child.queue_free()
		Global.narmDead = false
		narm_revive()
	

func narm_revive() -> void:
	print("revive")
	var narmInstance = narmScene.instantiate()
	#var narmInstance2 = narm2Scene.instantiate()
	narmInstance.z_index = 10
	add_child(narmInstance)
	#add_child(narmInstance2)
