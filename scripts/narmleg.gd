class_name NarmLeg
extends RigidBody2D

enum Side { LEFT, RIGHT }

@export var side : Side
@onready var face : Sprite2D = $"../narmbody/face"

@export var hinge_joint : PinJoint2D 
@export var kick_impulse : float = 2000     # one-time burst on press (mass * speed)
@export var spring_strength : float = 40.0   # higher = snappier, springier
@export var damping : float = 1.0            # lower = more bounce, higher = smoother
@export var hold_force : float = 100000.0      # hard cap on the sustained pull
@export var kick_cooldown : float = 1.0   # seconds before the kick can fire again
@export var other_leg : RigidBody2D          

var trapped;
var mouseEntered;
var held := false

func _ready() -> void:
	mouseEntered = false; 

func _physics_process(_delta: float) -> void:
	pass

func _integrate_forces(state: PhysicsDirectBodyState2D) -> void:
	# Use our own held flag: in the web build the browser can lose a button
	# release, and Input.is_mouse_button_pressed() then stays true forever
	if not held:
		return

	var to_target := get_global_mouse_position() - state.transform.origin
	state.apply_central_force(-state.total_gravity * mass)

	var force := to_target * spring_strength - state.linear_velocity * damping * mass
	state.apply_central_force(force.limit_length(hold_force))


func _my_button() -> MouseButton:
	return MOUSE_BUTTON_LEFT if side == Side.LEFT else MOUSE_BUTTON_RIGHT


func _my_button_mask() -> MouseButtonMask:
	return MOUSE_BUTTON_MASK_LEFT if side == Side.LEFT else MOUSE_BUTTON_MASK_RIGHT


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == _my_button():
		face.change_face("curious")
		if event.pressed:
			grab()
		else:
			release()
	
	elif event is InputEventMouseMotion and held and not (event.button_mask & _my_button_mask()):
		release()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and held:
		release()


func grab() -> void:
	# Only add weight if that foot isn't already on a hinge,
	# and never save an inflated mass as the base
	if other_leg and not other_leg.has_meta("base_mass"):
		var other_joint = other_leg.get("hinge_joint")
		var anchored : bool = is_instance_valid(other_joint) and not other_joint.node_b.is_empty()
		if not anchored:
			other_leg.set_meta("base_mass", other_leg.mass)
			other_leg.mass *= 10.0   # 100 is very hard on the solver
	held = true

	if is_instance_valid(hinge_joint) and not trapped:
		hinge_joint.node_b = NodePath("")


func release() -> void:
	face.change_face("smile")
	held = false
	if other_leg and other_leg.has_meta("base_mass"):
		other_leg.mass = other_leg.get_meta("base_mass")
		other_leg.remove_meta("base_mass")
	# The leg may still be inside a hinge area, where body_entered won't fire again
	for area in get_tree().get_nodes_in_group("hinge"):
		if area.overlaps_body(self):
			attach_to(area)
			break


func attach_to(hinge: Area2D) -> void:
	# Don't let a hinge take the foot out of a Venus fly trap
	if not is_instance_valid(hinge_joint) or trapped:
		return
	hinge_joint.global_position = hinge.global_position
	hinge_joint.node_b = hinge.get_parent().get_path()


#func _on_mouse_entered() -> void:
#	mouseEntered = true;
#	Global.mouseSelect = self
#	face.change_face("curious");
	

#func _on_mouse_exited() -> void:
#	mouseEntered = false;
#	Global.mouseSelect = null
#	face.change_face("smile");


func _on_area_2d_body_entered(body: Node2D) -> void:
	mouseEntered = false
