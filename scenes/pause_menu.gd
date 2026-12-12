extends Control

## The button that opened this menu; pause_button.gd sets it
var pause_button: Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _on_unpause_button_pressed() -> void:
	print("game unpaused")
	hide()
	get_tree().paused = false
	if is_instance_valid(pause_button):
		pause_button.show()
	# Removed (not freed) so pause_button.gd can add the same menu again next time
	get_parent().remove_child(self)
