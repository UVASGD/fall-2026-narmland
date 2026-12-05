extends Creature
class_name Honse
@export_category("Setup")
@export var BodyF: RigidBody2D;
@export var BodyB: RigidBody2D;
@export var Legs: Array[RigidBody2D];

@export_category("Behavior")
@export var minStrideLength: float;

const LEG_L_REST : Vector2 = Vector2(-10,10);
const LEG_R_REST : Vector2 = Vector2(10,10);

var grounded: bool;

var body: RigidBody2D;
# Called when the node enters the scene tree for the first time.
func _process(_delta) -> void:
	if(Input.get_axis("ui_left","ui_right") < 0):
		print("attempt stide left");
		_stride(false);
	if(Input.get_axis("ui_left","ui_right") > 0):
		print("attempt stide right");
		_stride(true);
	pass # Replace with function body.


func _stride(right: bool) -> void:
	var stride_direction := Vector2.RIGHT if right else Vector2.LEFT

	var back_leg := get_bp_in_direction(Legs, -stride_direction) as RigidBody2D
	var front_leg := get_bp_in_direction(Legs, stride_direction) as RigidBody2D

	if back_leg == null or front_leg == null:
		return

	# Check whether the legs are far enough apart along the stride direction
	if (front_leg.global_position - back_leg.global_position).dot(stride_direction) < minStrideLength:
		return

	print("stride")

	var back_joint = get_joint_from_bp(back_leg, BodyB)
	var front_joint = get_joint_from_bp(front_leg, BodyF)

	if back_joint == null or front_joint == null:
		return

	# Release both legs, then anchor the front leg
	unanchor_bodypart(back_leg)
	unanchor_bodypart(front_leg)
	anchor_bodypart(front_leg)

	# Swap the legs' resting positions in the direction of movement
	var forward_rest := LEG_R_REST if right else LEG_L_REST
	var backward_rest := LEG_L_REST if right else LEG_R_REST

	back_joint.rest = forward_rest
	front_joint.rest = backward_rest
	
func _physics_process(delta: float) -> void:
	super._physics_process(delta)
