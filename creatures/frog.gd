extends "res://creatures/creature.gd"
class_name Frog

@onready var timer = $Timer
@onready var torso: RigidBody2D = $Bodies/Torso
@onready var feet: RigidBody2D = $Bodies/Feet
@onready var feet2: RigidBody2D = $Bodies/Feet2

@export var small_hop_strength := 450
@export var big_hop_strength := 1300
@export var crouch_amount := 0.5
@export var small_crouch_time := 0.1
@export var big_crouch_time := 0.3
## How hard a Narm touching the frog is launched on a big hop,
## relative to the frog's own big hop (1.0 = same speed as the frog)
@export var narm_launch_multiplier := 1.2
## When on, the frog only hops straight up and down and never drifts sideways
@export var lock_x_movement := false

var _locked_x_pos: float   # world x the torso is held at while locked
var hop_count := 0
var hops_till_big_hop := randi_range(2,4)
var hop_queued := false
var hopping := false

var leg_joint: JointData
var leg2_joint: JointData
var leg_rest: Vector2
var leg2_rest: Vector2
var direction := 1
var is_landed: bool

# Cached leg sprite transforms
var leg_sprites: Array[Sprite2D] = []
var leg_sprite_rest_transforms: Array[Transform2D] = []


func _ready() -> void:
	super._ready()
	_locked_x_pos = torso.global_position.x

	for i in joint_data.size():
		joint_data[i] = joint_data[i].duplicate()

	leg_joint = joint_data[0]
	leg2_joint = joint_data[1]
	leg_rest = leg_joint.rest
	leg2_rest = leg2_joint.rest

	# Cache leg sprites and their original transforms
	leg_sprites = [
		feet.get_node("Sprite2D") as Sprite2D,
		feet2.get_node("Sprite2D") as Sprite2D
	]

	for sprite in leg_sprites:
		leg_sprite_rest_transforms.append(sprite.transform)

	for b in bodies:
		b.contact_monitor = true
		b.max_contacts_reported = 8   # room for ground, own parts and a Narm on top

	# To allow for crouching, although crouching not working for some reason
	# torso.add_collision_exception_with(feet)

	timer.one_shot = true
	timer.timeout.connect(func(): hop_queued = true)
	timer.start(randf_range(2, 5))


func _process(_delta: float) -> void:
	for i in range(leg_sprites.size()):
		var sprite := leg_sprites[i]
		var parent := sprite.get_parent() as Node2D

		# Reconstruct the sprite's normal world transform
		var sprite_transform := parent.global_transform * leg_sprite_rest_transforms[i]

		if direction < 0:
			# Reflect the sprite across the world Y axis
			var x_axis := sprite_transform.x
			var y_axis := sprite_transform.y

			x_axis.x = -x_axis.x
			y_axis.x = -y_axis.x

			sprite_transform.x = x_axis
			sprite_transform.y = y_axis

		sprite.global_transform = sprite_transform


func _physics_process(delta: float) -> void:
	super._physics_process(delta)

	if lock_x_movement:
		# Hold the torso on its column; the feet are sprung to it and follow
		torso.linear_velocity.x = 0.0
		torso.global_position.x = _locked_x_pos

	var is_big_hop = (hop_count >= hops_till_big_hop)

	if hop_queued and not hopping and is_landed:
		hop_queued = false

		if is_big_hop:
			hop(big_hop_strength, big_crouch_time, is_big_hop)
			hop_count = 0
			hops_till_big_hop = randi_range(2, 4)
		else:
			hop(small_hop_strength, small_crouch_time, false)
			hop_count += 1

		timer.start(randf_range(2,4))


func hop(strength: float, crouch_time: float, big_hop: bool) -> void:
	hopping = true

	if randf() < 0.5:
		set_direction(-direction)

	leg_joint.rest = leg_rest * crouch_amount
	await get_tree().create_timer(crouch_time, false, true).timeout

	leg_joint.rest = leg_rest

	var impulse := Vector2(direction, -1.5).normalized() * strength

	if big_hop:
		impulse = Vector2(direction * 0.25, -1.5).normalized() * strength

	if lock_x_movement:
		impulse = Vector2(0, -strength)   # straight up, same total strength

	torso.apply_central_impulse(impulse * torso.mass)
	feet.apply_central_impulse(impulse * feet.mass)

	if big_hop:
		launch_riders(impulse * narm_launch_multiplier)

	hopping = false


# Launch any Narm touching the frog along with it. The whole Narm gets the
# same velocity change, so it flies as one piece instead of being torn apart.
func launch_riders(velocity_change: Vector2) -> void:
	var riders: Array[Narm] = []
	for b in bodies:
		for other in b.get_colliding_bodies():
			var narm := other.get_parent() as Narm
			if narm and not riders.has(narm):
				riders.append(narm)

	for narm in riders:
		for part in narm.get_children():
			if part is RigidBody2D:
				part.apply_central_impulse(velocity_change * part.mass)


# For springy physics. Can use base creature physics if thats preferred but
# Made this for now to fit frog
#func apply_springs() -> void:
#	for j in joint_data:
#		var b1: RigidBody2D = bodies[j.body_index_1]
#		var b2: RigidBody2D = bodies[j.body_index_2]
#
#		var offset = b2.global_position - b1.global_position
#		var rel_vel = b2.linear_velocity - b1.linear_velocity
#
#		var force = (j.rest - offset) * j.stiffness - rel_vel * j.damping
#		b2.apply_central_force(force)
#		b1.apply_central_force(-force)


func set_direction(new_direction: int) -> void:
	if new_direction == direction:
		return

	direction = new_direction

	(torso.find_child("Sprite2D") as Sprite2D).flip_h = direction < 0

	leg_rest.x = -leg_rest.x
	leg2_rest.x = -leg2_rest.x
	leg_joint.rest.x = -leg_joint.rest.x
	leg2_joint.rest.x = -leg2_joint.rest.x


func _on_feet_2_body_entered(body: Node) -> void:
	is_landed = true
