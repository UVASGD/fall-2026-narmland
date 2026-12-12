extends Control

@onready var hover_sound: AudioStreamPlayer = $HoverSound

func _on_back_button_pressed() -> void:
	# Removed but not freed, so the pause menu can show this same copy again
	get_parent().remove_child(self)

func _on_back_button_mouse_entered() -> void:
	hover_sound.play()
