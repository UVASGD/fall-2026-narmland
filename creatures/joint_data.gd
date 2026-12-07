class_name JointData
extends Resource

@export var body_index_1: int
@export var body_index_2: int

@export var rest: Vector2

@export var stiffness: float = 1000.0
@export var damping: float = 10.0
@export var max_linear_displacement: float = 100

@export var angular_stiffness: float = 1000.0
@export var angular_damping: float = 10.0
@export_range(0.0, 360, 0.1, "radians_as_degrees")
var max_angular_displacement: float = deg_to_rad(15.0)
