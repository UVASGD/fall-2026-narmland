extends Area2D

@export var dark_color := Color(0.05, 0.05, 0.08)
@export var fade_time := 0.6

@onready var darkness: CanvasModulate = $"../../CanvasModulate"
var tween: Tween

func _ready() -> void:
		darkness.color = Color.WHITE   # normal brightness until the Narm enters
		body_entered.connect(_on_body_entered)
		body_exited.connect(_on_body_exited)

func _is_player(body: Node) -> bool:
		# Only the player's head counts, not each leg segment or the NPC
		return body.name == "narmbody" and body.get_parent() is Narm

func _on_body_entered(body: Node2D) -> void:
		if _is_player(body):
				_fade_to(dark_color, true)

func _on_body_exited(body: Node2D) -> void:
		if _is_player(body):
				_fade_to(Color.WHITE, false)

func _fade_to(color: Color, flashlight_on: bool) -> void:
		if tween:
				tween.kill()
		tween = create_tween()
		tween.tween_property(darkness, "color", color, fade_time)
		get_tree().call_group("flashlight", "set", "enabled", flashlight_on)
