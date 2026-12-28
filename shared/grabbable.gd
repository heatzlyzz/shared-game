class_name Grabbable
extends RigidBody3D
## A stolen item. Its origin is at the bottom, so it can be set straight on a surface.

signal noise_made(loudness: float, at: Vector3)

const ItemModels := preload("res://shared/items/item_models.gd")
const QUIET_SPEED := 1.0
## Stops one bump from being heard twice, and covers items settling after being set down.
const QUIET_TIME := 0.12

@export var kind := "vase"

var item_name := "item"
## Where the owner had it. Set by the job at the start of a round.
var home := Vector3.ZERO

var _last_speed := 0.0
var _quiet_left := QUIET_TIME


func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_ON
	var info: Dictionary = ItemKinds.ALL[kind]
	item_name = info["name"]
	mass = info["mass"]
	var shape := BoxShape3D.new()
	shape.size = info["size"]
	$Shape.shape = shape
	$Shape.position.y = shape.size.y / 2.0
	# A low center of weight keeps tall items from tipping over.
	center_of_mass_mode = CENTER_OF_MASS_MODE_CUSTOM
	center_of_mass = Vector3.UP * shape.size.y * 0.35
	$Model.mesh = ItemModels.get_mesh(kind)
	add_to_group("grabbable")
	body_entered.connect(_on_body_entered)


## Moves the item instantly and leaves it standing upright and still.
func set_down(at: Vector3, yaw := 0.0) -> void:
	global_transform = Transform3D(Basis(Vector3.UP, yaw), at + Vector3.UP * 0.005)
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	_last_speed = 0.0
	_quiet_left = QUIET_TIME
	reset_physics_interpolation()


func _physics_process(delta: float) -> void:
	_quiet_left -= delta
	# Bumps are reported after the item has already bounced, so remember how fast it was going.
	_last_speed = linear_velocity.length()


func _on_body_entered(_body: Node) -> void:
	if _quiet_left <= 0.0 and _last_speed > QUIET_SPEED:
		_quiet_left = QUIET_TIME
		noise_made.emit(_last_speed * mass, global_position)
