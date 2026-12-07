@tool
extends Node2D

var _was_down := false

func _process(_delta: float) -> void:
		if not Engine.is_editor_hint():
				return
		var down := Input.is_physical_key_pressed(KEY_D)
		if down and not _was_down:
				print("World position: ", get_global_mouse_position())
		_was_down = down
