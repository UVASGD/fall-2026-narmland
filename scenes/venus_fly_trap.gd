extends Node2D

## Seconds a trapped foot has before the Narm dies
@export var kill_time := 10.0

@onready var cooldown = $CooldownTimer

enum state {OPEN, CLOSED, RELEASING}
var trapped_leg: RigidBody2D = null
var trapped_joint: PinJoint2D = null
var current_state: state = state.OPEN
var kill_timer := Timer.new()

func _ready() -> void:
	cooldown.timeout.connect(_on_timer_timeout)
	kill_timer.one_shot = true
	kill_timer.wait_time = kill_time
	kill_timer.timeout.connect(_on_kill_timer_timeout)
	add_child(kill_timer)

func _physics_process(_delta: float) -> void:
	if current_state != state.CLOSED:
		return
	# The Narm died some other way or was revived: the trapped foot is gone, so
	# open again and stop the countdown before it kills the new Narm
	if Global.narmDead or not is_instance_valid(trapped_leg) or trapped_leg.is_queued_for_deletion():
		release()

func _on_trigger_box_body_entered(body: Node2D) -> void:
	# A potato touching a closed trap frees the foot
	if body is Potato:
		if current_state == state.CLOSED:
			release()
		return
	if current_state != state.OPEN or Global.narmDead:
		return
	if not body is NarmLeg or not is_instance_valid(body.hinge_joint):
		return
	# Only the feet have a hinge joint, so this skips the other leg segments
	catch(body)

func catch(body: NarmLeg):
	current_state = state.CLOSED
	body.trapped = true
	trapped_leg = body
	trapped_joint = body.hinge_joint
	trapped_joint.global_position = global_position
	trapped_joint.node_b = get_path()
	kill_timer.start()

func release():
	current_state = state.RELEASING
	kill_timer.stop()
	if is_instance_valid(trapped_joint) and trapped_joint.node_b == get_path():
		trapped_joint.node_b = NodePath("")
	if is_instance_valid(trapped_leg):
		trapped_leg.trapped = false
	trapped_leg = null
	trapped_joint = null
	cooldown.start()

func _on_kill_timer_timeout():
	if current_state == state.CLOSED:
		Global.narmDead = true
		release()

func _on_timer_timeout():
	current_state = state.OPEN
