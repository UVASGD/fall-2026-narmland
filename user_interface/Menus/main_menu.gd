extends Control

@onready var hover_sound: AudioStreamPlayer = $HoverSound
@onready var play_sound: AudioStreamPlayer = $PlaySound
@onready var play_button: TextureButton = $PlayButton

func _ready() -> void:
	for button in get_children():
		if button is TextureButton:
			button.mouse_entered.connect(hover_sound.play)
			button.focus_entered.connect(hover_sound.play)

func _on_play_button_pressed() -> void:
	play_button.disabled = true
	play_sound.play()
	await play_sound.finished
	get_tree().change_scene_to_file("res://scenes/level_one.tscn")

func _on_option_button_pressed() -> void:
	get_tree().change_scene_to_file("res://user_interface/Menus/options.tscn")

func _on_exit_button_pressed() -> void:
	get_tree().quit()


func _on_credits_button_pressed() -> void:
	get_tree().change_scene_to_file("res://user_interface/Menus/credits_scene.tscn")
