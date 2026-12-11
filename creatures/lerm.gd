extends Creature
class_name Lerm
@export_category("Setup")
@export var head_index : int
@export var target : Node2D

@export_category("Behavior")
@export var burrow_thrust: float = 1000.0
@export var launch_speed_boost: float = 1000.0
@export var recover_time: float = 10
@export var burrow_drag: float = 5

@export_category("Chase Zone")
## When on, the lerm only chases its target while the target is between
## chase_min_y and chase_max_y (level 2 of level_one by default).
@export var restrict_chase_to_zone: bool = false
@export var chase_min_y: float = -15000.0
@export var chase_max_y: float = -7000.0

enum LermState
{
	BURROW,
	AIRBORNE,
	RECOVER
}

var currentState : LermState
var head : RigidBody2D
var recovery_timer : float

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super._ready()

	head = bodies[head_index]
	recovery_timer = recover_time
	currentState = LermState.BURROW


	for i in range(bodies.size()):
		var sprite: Sprite2D = null

		for child in bodies[i].get_children():
			if child is Sprite2D:
				sprite = child
				break

		body_sprites.append(sprite)

		if sprite == null:
			sprite_rotation_offsets.append(0.0)
			continue

		var facing := get_body_facing_direction(i)

		# Preserve the sprite's original orientation relative to its facing direction
		var offset := angle_difference(facing.angle(), sprite.global_rotation)
		sprite_rotation_offsets.append(offset)
func _process(_delta: float) -> void:
	for i in range(body_sprites.size()):
		var sprite := body_sprites[i]

		if not is_instance_valid(sprite):
			continue

		var facing := get_body_facing_direction(i)

		if facing.length_squared() < 0.001:
			continue

		sprite.global_rotation = (
			facing.angle() + sprite_rotation_offsets[i]
		)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	apply_burrow_buoyancy()
	match currentState:
		LermState.BURROW:
			if (!check_bodypart_grounded(head)):
				switch_state(LermState.AIRBORNE)
			propel_head()
		LermState.AIRBORNE:
			if (check_bodypart_grounded(head)):
					switch_state(LermState.RECOVER)
					recovery_timer = recover_time
		LermState.RECOVER:
			recovery_timer -= delta
			if(recovery_timer <= 0):
				switch_state(LermState.BURROW)
	super._physics_process(delta)

func switch_state(newState : LermState):
	if newState == currentState:
				return
	if debug_force_scale:
			print("Switched Lerm State to " + str(newState))
	currentState = newState
	if newState == LermState.AIRBORNE:
			launch_head()

func apply_burrow_buoyancy() -> void:
	var gravity: float = ProjectSettings.get_setting(
		"physics/2d/default_gravity"
	)
	for bp in bodies:
		if not check_bodypart_grounded(bp):
			return
	for bp in bodies:
		var upward_force := (
			Vector2.UP
			* bp.mass
			* gravity
		)

		var drag_force := (
			-bp.linear_velocity
			* bp.mass
			* burrow_drag
		)

		bp.apply_central_force(upward_force + drag_force)

func ensure_target() -> bool:
		if is_instance_valid(target):
				return true
		var narm := get_tree().get_first_node_in_group("narm") as Narm
		if narm == null or not narm.is_inside_tree():
				return false
		target = narm.narm_body
		return target != null


func target_in_chase_zone() -> bool:
	if not restrict_chase_to_zone:
		return true
	var y := target.global_position.y
	return y > chase_min_y and y < chase_max_y


func propel_head() -> void:
	if not ensure_target():
				return
	if not target_in_chase_zone():
		return

	var direction := target.global_position - head.global_position

	if direction.length_squared() < 0.001:
		return

	# Do not accelerate beyond the configured speed
	# in the target direction.
	var heading := direction.normalized()
	var forward_speed := head.linear_velocity.dot(heading)


	head.apply_central_force(heading * burrow_thrust)
func launch_head() -> void:
	var direction := head.linear_velocity.normalized()

	if direction == Vector2.ZERO:
		return

	head.apply_central_impulse(
		direction * head.mass * launch_speed_boost +
		Vector2.UP * head.mass * 10
	)

var body_sprites: Array[Sprite2D] = []
var sprite_rotation_offsets: Array[float] = []

func get_body_facing_direction(index: int) -> Vector2:
	if bodies.size() < 2:
		return Vector2.RIGHT

	# Determine which direction through the array leads toward the tail
	var tail_step := 1 if head_index == 0 else -1

	var toward_tail := index + tail_step
	var toward_head := index - tail_step

	# Head faces away from the next segment
	if index == head_index:
		if toward_tail < 0 or toward_tail >= bodies.size():
			return Vector2.RIGHT

		return bodies[index].global_position - bodies[toward_tail].global_position

	# Tail faces toward the previous segment
	if toward_tail < 0 or toward_tail >= bodies.size():
		return bodies[toward_head].global_position - bodies[index].global_position

	# Middle segments face toward the head
	return bodies[toward_head].global_position - bodies[toward_tail].global_position

func _on_body_entered(body: Node) -> void:
	if body.get_collision_layer_value(3):
		Global.narmDead = true;
