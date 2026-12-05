extends Camera2D

@onready var narm: Node2D = get_parent()

# Maximum distance the camera can lean toward the cursor
@export var max_pan: Vector2 = Vector2(150, 100)
# Cursor distance from center to ignore (0 = center, 1 = edge)
@export_range(0.0, 0.9) var dead_zone: float = 0.1
# Higher values = snappier
@export var follow_speed: float = 6.0
@export var pan_speed: float = 3.0

var narm_leg_grabbed: bool = false
var narm_visible: bool = true
var debug_mode: bool = false
var debug_cam_speed: float


func _ready() -> void:
	# Detach from the Narm so we can smooth the movement ourselves
	top_level = true
	# Start centered
	global_position = narm.global_position


func _process(delta: float) -> void:
	# Follow the narm. Hold still during a leg grab, unless it goes off screen
	if not debug_mode:
		if not narm_leg_grabbed or not narm_visible:
			global_position = global_position.lerp(narm.global_position, smooth_weight(follow_speed, delta))

		# Always lean toward the cursor
		var target_offset: Vector2 = get_pan_amount() * max_pan
		offset = offset.lerp(target_offset, smooth_weight(pan_speed, delta))
		if Input.is_action_just_pressed("debug"):
			debug_mode = true
	else:
		debug_cam()
		if Input.is_action_just_pressed("debug"):
			debug_mode = false

# Smoothing that behaves consistently across frame rates
func smooth_weight(speed: float, delta: float) -> float:
	return 1.0 - exp(-speed * delta)


# Returns a vector with a length from 0 to 1, pointing toward the cursor
func get_pan_amount() -> Vector2:
	var half_size: Vector2 = get_viewport().get_visible_rect().size / 2.0
	var from_center: Vector2 = (get_viewport().get_mouse_position() - half_size) / half_size
	from_center = from_center.limit_length(1.0)

	var distance: float = from_center.length()
	if distance <= dead_zone:
		return Vector2.ZERO

	# Ramp up gradually from the edge of the dead zone
	return from_center.normalized() * inverse_lerp(dead_zone, 1.0, distance)

func debug_cam():
	var direction := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	
	position += direction * debug_cam_speed
	
	if Input.is_action_just_pressed("debug_zoom_in"):
		zoom = Vector2(0.3, 0.3)
		debug_cam_speed = 10
	if Input.is_action_just_pressed("debug_zoom_out"):
		zoom = Vector2(0.9, 0.9)
		debug_cam_speed = 5



func on_narm_grab(_narm_leg: NarmLeg):
	narm_leg_grabbed = true


func on_narm_release(_narm_leg: NarmLeg):
	narm_leg_grabbed = false


func _on_visible_on_screen_notifier_2d_screen_entered() -> void:
	narm_visible = true


func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	narm_visible = false
