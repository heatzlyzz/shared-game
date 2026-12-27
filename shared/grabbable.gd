@tool
extends RigidBody3D
## Something the player can pick up. Hard bumps emit noise_made.

signal noise_made(loudness: float, at: Vector3)

const QUIET_SPEED := 1.0
const SETTLE_TIME := 1.0

@export var item_name := "item"
@export var size := Vector3(0.2, 0.2, 0.2)
@export var color := Color.WHITE

var _last_speed := 0.0
var _age := 0.0


func _ready() -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	mesh.material = material
	$Mesh.mesh = mesh
	var shape := BoxShape3D.new()
	shape.size = size
	$Shape.shape = shape
	if Engine.is_editor_hint():
		return
	add_to_group("grabbable")
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	_age += delta
	_last_speed = linear_velocity.length()


func _on_body_entered(_body: Node) -> void:
	# Ignore items settling into place when the level loads.
	if _age > SETTLE_TIME and _last_speed > QUIET_SPEED:
		noise_made.emit(_last_speed * mass, global_position)
