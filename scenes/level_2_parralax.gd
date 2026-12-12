extends Parallax2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	scroll_scale = Vector2(1.0, 1.0)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Global.camYPos < -7000 and Global.camYPos > -15000:
		Global.level = 2
		scroll_scale = Vector2(0.5, 0.5)
	else:
		scroll_scale = Vector2(1.0, 1.0)
