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


var mouseEntered;
var held := false

func _ready() -> void:
	mouseEntered = false; 

func _physics_process(_delta: float) -> void:
	pass



#func _input(event: InputEvent) -> void:
	#if event is InputEventMouseButton and event.button_index == _my_button():
		#face.change_face("curious")
		#if event.pressed:
			## Only add weight if that foot isn't already on a hinge,
			## and never save an inflated mass as the base
			#if other_leg and not other_leg.has_meta("base_mass"):
				#var other_joint : PinJoint2D = other_leg.get("hinge_joint")
				#var anchored := other_joint != null and not other_joint.node_b.is_empty()
				#if not anchored:
					#other_leg.set_meta("base_mass", other_leg.mass)
					#other_leg.mass *= 10.0   # 100 is very hard on the solver
			#held = true
			#if hinge_joint:
				#hinge_joint.node_b = NodePath("")
		#else:
			#face.change_face("smile")
			#held = false
			#if other_leg and other_leg.has_meta("base_mass"):
				#other_leg.mass = other_leg.get_meta("base_mass")
				#other_leg.remove_meta("base_mass")
			## The leg may still be inside a hinge area, where body_entered won't fire again
			#for area in get_tree().get_nodes_in_group("hinge"):
				#if area.overlaps_body(self):
					#attach_to(area)
					#break


func attach_to(hinge: Area2D) -> void:
	if hinge_joint == null:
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
