extends Button

const PAUSE_SCENE = preload("res://scenes/pause.tscn")
var pause_scene = PAUSE_SCENE.instantiate()


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pause_scene.name = "pauseScene"
	pause_scene.position = Vector2(0, 0)
	pause_scene.pause_button = self


func _on_pressed() -> void:
	print("game paused")
	hide()
	pause_scene.show()
	get_parent().add_child(pause_scene)
	get_tree().paused = true


func _exit_tree() -> void:
	if is_instance_valid(pause_scene) and not pause_scene.is_inside_tree():
		pause_scene.queue_free()
