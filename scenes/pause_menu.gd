extends Control

const OPTIONS_SCENE = preload("res://user_interface/Menus/options.tscn")
const START_MENU_SCENE = preload("res://user_interface/Menus/menu.tscn")
## The button that opened this menu; pause_button.gd sets it
var pause_button: Control
## Made once and reused, so the slider positions stay as you left them
var options: Control = OPTIONS_SCENE.instantiate()

@onready var hover_sound: AudioStreamPlayer = $HoverSound


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	# Every button in the menu plays the hover sound when the mouse moves onto it
	for button in find_children("*", "BaseButton"):
		button.mouse_entered.connect(_on_button_mouse_entered)


func _on_unpause_button_pressed() -> void:
	print("game unpaused")
	hide()
	get_tree().paused = false
	if is_instance_valid(pause_button):
		pause_button.show()
	get_parent().remove_child(self)


func _on_options_button_pressed() -> void:
	# A child of this menu, so it draws on top and keeps running while the game
	# is paused. Its Back button removes it again without freeing it
	if not options.is_inside_tree():
		add_child(options)


func _on_start_menu_button_pressed() -> void:
	# The pause would carry over into the start menu and freeze it
	get_tree().paused = false
	get_tree().change_scene_to_packed(START_MENU_SCENE)


func _on_button_mouse_entered() -> void:
	hover_sound.play()


func _notification(what: int) -> void:
	# While closed, Options isn't a child, so it isn't freed with this menu
	if what == NOTIFICATION_PREDELETE and is_instance_valid(options) and not options.is_inside_tree():
		options.free()


func _on_quit_button_pressed() -> void:
	get_tree().quit()
