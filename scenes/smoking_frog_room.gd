extends Area2D

@export var main_sound: AudioStream
@export var cough_sounds: Array[AudioStream]

@export var min_interval = 3.0
@export var max_interval = 8.0

@onready var main_player = $MainSound
@onready var cough_player = $CoughSound
@onready var timer = $CoughSoundTimer

var player_inside = true

func _ready() -> void:
	main_player.stream = main_sound
	timer.one_shot = true
	timer.timeout.connect(play_cough_sound)
	cough_player.finished.connect(schedule_cough_sound)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node2D) -> void:
	if body.name.begins_with("legsegment8"):
		player_inside = true
		main_player.play()
		schedule_cough_sound()
		
func schedule_cough_sound() -> void:
	if player_inside and not cough_sounds.is_empty():
		timer.start(randf_range(min_interval, max_interval))
		
func play_cough_sound() -> void:
	if player_inside:
		cough_player.stream = cough_sounds.pick_random()
		cough_player.play()

func _on_body_exited(body: Node2D) -> void:
	if body.name.begins_with("legsegment8"):
		player_inside = false
		main_player.stop()
		cough_player.stop()
		timer.stop()
