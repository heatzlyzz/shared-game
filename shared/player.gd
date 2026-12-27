extends CharacterBody3D
## First-person player used by both games.

signal grabbed(item: RigidBody3D)
signal released(item: RigidBody3D)

const WALK_SPEED := 3.0
const SNEAK_SPEED := 1.3
const MOUSE_SENSITIVITY := 0.0025
const THROW_SPEED := 6.0
const HOLD_STRENGTH := 12.0
const MAX_HOLD_DISTANCE := 1.6

var held_item: RigidBody3D

@onready var camera: Camera3D = $Camera
@onready var ray: RayCast3D = $Camera/Ray
@onready var hold_point: Marker3D = $Camera/HoldPoint
@onready var hint: Label = $HUD/Hint


func _ready() -> void:
	add_to_group("player")
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * MOUSE_SENSITIVITY)
		camera.rotation.x = clampf(camera.rotation.x - event.relative.y * MOUSE_SENSITIVITY, -1.5, 1.5)
	elif event.is_action_pressed("grab"):
		if held_item:
			release()
		else:
			grab()
	elif event.is_action_pressed("throw") and held_item:
		release(-camera.global_basis.z * THROW_SPEED)


func _physics_process(delta: float) -> void:
	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := global_basis * Vector3(input.x, 0.0, input.y)
	var speed := SNEAK_SPEED if Input.is_action_pressed("sneak") else WALK_SPEED
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	if not is_on_floor():
		velocity += get_gravity() * delta
	move_and_slide()
	_carry_held_item()
	_update_hint()


func grab() -> void:
	var target := _item_in_view()
	if target == null:
		return
	held_item = target
	add_collision_exception_with(target)
	target.gravity_scale = 0.0
	target.sleeping = false
	grabbed.emit(target)


func release(throw_velocity := Vector3.ZERO) -> void:
	var item := held_item
	held_item = null
	if not is_instance_valid(item):
		return
	remove_collision_exception_with(item)
	item.gravity_scale = 1.0
	if throw_velocity != Vector3.ZERO:
		item.linear_velocity = throw_velocity
	released.emit(item)


func _item_in_view() -> RigidBody3D:
	var target := ray.get_collider() as RigidBody3D
	return target if target and target.is_in_group("grabbable") else null


func _carry_held_item() -> void:
	if held_item == null:
		return
	if not is_instance_valid(held_item):
		held_item = null
		return
	var offset := hold_point.global_position - held_item.global_position
	if offset.length() > MAX_HOLD_DISTANCE:
		release()
		return
	# Moving it with physics means it can still bump into things.
	held_item.linear_velocity = offset * HOLD_STRENGTH
	held_item.angular_velocity *= 0.8


func _update_hint() -> void:
	if held_item:
		hint.text = "Left click: drop    Right click: throw"
	else:
		var target := _item_in_view()
		hint.text = "Left click: pick up %s" % target.item_name if target else ""
