class_name Player
extends CharacterBody3D
## First-person un-burglar: walk, sneak, pick up, set down, throw, flashlight.

signal grabbed(item: Grabbable)
signal released(item: Grabbable)
signal placed(item: Grabbable)
signal thrown(item: Grabbable)
signal dropped(item: Grabbable)
signal stepped(sneaking: bool)

const CameraFeel := preload("res://shared/effects/camera_feel.gd")
const HandsView := preload("res://shared/effects/hands_view.gd")
const Highlight := preload("res://shared/effects/highlight.gd")

const WALK_SPEED := 3.2
const SNEAK_SPEED := 1.4
const RUN_SPEED := 5.0
const MOUSE_SENSITIVITY := 0.0025
const THROW_SPEED := 6.0
const HOLD_STRENGTH := 14.0
const MAX_HOLD_DISTANCE := 1.8
const STEP_LENGTH := 1.3
const STAND_HEIGHT := 1.55
const CROUCH_HEIGHT := 0.7
const FOLLOW_OFFSET := Vector3(0.55, 1.75, 0.0)
const FOLLOW_DISTANCE := 3.4

## Shows the burglar from behind, for walking around outside.
@export var third_person := false

var held_item: Grabbable
## Turned off while the photo or the results are on screen.
var can_act := true:
	set(value):
		can_act = value
		if value and hands:
			hands.refresh()
var is_sneaking := false
## On the way through a window.
var is_climbing := false
## In a wardrobe, or under a bed.
var is_hidden := false
## Steps taken so far, with the part of the next one.
var stride := 0.0
## The picture finish. Set grade.danger when somebody is awake.
var grade := ScreenGrade.new()
var hands: HandsView

var _walked := 0.0
var _crouch := 0.0
var _avatar: Avatar
var _highlight := Highlight.new()

@onready var camera: Camera3D = $Camera
@onready var ray: RayCast3D = $Camera/Ray
@onready var hold_point: Marker3D = $Camera/HoldPoint
@onready var flashlight: SpotLight3D = $Camera/Flashlight
@onready var place_marker: MeshInstance3D = $PlaceMarker
@onready var crosshair: Control = $HUD/Crosshair
@onready var hint: Label = $HUD/Hint


func _ready() -> void:
	add_to_group("player")
	add_child(grade)
	var feel := CameraFeel.new()
	feel.player = self
	add_child(feel)
	if third_person:
		_avatar = Avatar.new()
		_avatar.rotation.y = PI
		add_child(_avatar)
		_avatar.set_look(Career.look)
		flashlight.hide()
		crosshair.hide()
		return
	hands = HandsView.new()
	hands.player = self
	camera.add_child(hands)
	placed.connect(_show_puff)


func _process(delta: float) -> void:
	var target := look_target()
	crosshair.is_open = target != null
	_highlight.update(target, delta)


func _unhandled_input(event: InputEvent) -> void:
	if not can_act:
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * MOUSE_SENSITIVITY * Career.mouse_speed)
		camera.rotation.x = clampf(camera.rotation.x - event.relative.y * MOUSE_SENSITIVITY * Career.mouse_speed, -1.1 if third_person else -1.5, 0.5 if third_person else 1.5)
	elif event.is_action_pressed("grab"):
		if held_item:
			put_down()
		else:
			grab()
	elif event.is_action_pressed("throw") and held_item:
		release(-camera.global_basis.z * THROW_SPEED)
	elif event.is_action_pressed("flashlight") and not third_person and not is_hidden:
		flashlight.visible = not flashlight.visible


func _physics_process(delta: float) -> void:
	if is_climbing or is_hidden:
		velocity = Vector3.ZERO
		is_sneaking = true
		if is_climbing:
			_update_height(delta)
		_carry_held_item()
		_update_hint(delta)
		return
	var input := Vector2.ZERO
	if can_act:
		input = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := global_basis * Vector3(input.x, 0.0, input.y)
	is_sneaking = can_act and Input.is_action_pressed("sneak")
	var speed := SNEAK_SPEED if is_sneaking else (RUN_SPEED if third_person else WALK_SPEED)
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	if not is_on_floor():
		velocity += get_gravity() * delta
	move_and_slide()
	if third_person:
		_follow(delta, direction)
	else:
		_update_height(delta)
	_count_steps(delta)
	_carry_held_item()
	_update_hint(delta)


## Moves along the points, over whatever is in the way.
func climb(points: PackedVector3Array, seconds: float) -> void:
	is_climbing = true
	var curve := Curve3D.new()
	for i in points.size():
		var along := Vector3.ZERO
		if i > 0 and i < points.size() - 1:
			along = (points[i + 1] - points[i - 1]) / 6.0
		curve.add_point(points[i], -along, along)
	var tween := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_method(func(part: float): global_position = curve.sample_baked(part * curve.get_baked_length(), true), 0.0, 1.0, seconds).set_trans(Tween.TRANS_SINE)
	tween.tween_callback(func(): is_climbing = false)


## Disappears into a hiding spot, looking along -Z of view.
func hide_in(view: Transform3D, eyes: float) -> void:
	is_hidden = true
	flashlight.hide()
	if hands:
		hands.hide()
	global_position = view.origin
	rotation.y = view.basis.get_euler().y
	camera.rotation.x = 0.0
	camera.position.y = eyes


func come_out(at: Vector3) -> void:
	is_hidden = false
	global_position = at
	_crouch = 1.0
	if hands:
		hands.show()


func grab() -> void:
	if is_hidden:
		return
	var target := ray.get_collider() as Grabbable
	if target == null:
		return
	_highlight.clear()
	held_item = target
	add_collision_exception_with(target)
	ray.add_exception(target)
	target.gravity_scale = 0.0
	target.sleeping = false
	grabbed.emit(target)


## Sets the item exactly where the player is looking, or drops it if that is not a flat surface.
func put_down() -> void:
	var item := held_item
	var has_surface := _is_looking_at_surface()
	var at := ray.get_collision_point()
	release()
	if not has_surface:
		dropped.emit(item)
		return
	# Moving a physics item only sticks when done in step with the physics engine.
	await get_tree().physics_frame
	if is_instance_valid(item):
		item.set_down(at, rotation.y)
		placed.emit(item)


func release(throw_velocity := Vector3.ZERO) -> void:
	var item := held_item
	held_item = null
	if not is_instance_valid(item):
		return
	remove_collision_exception_with(item)
	ray.remove_exception(item)
	item.gravity_scale = 1.0
	if throw_velocity != Vector3.ZERO:
		item.linear_velocity = throw_velocity
		thrown.emit(item)
	released.emit(item)


func _is_looking_at_surface() -> bool:
	return ray.is_colliding() and not ray.get_collider() is Grabbable and ray.get_collision_normal().y > 0.7


func _carry_held_item() -> void:
	if held_item == null:
		return
	if not is_instance_valid(held_item):
		held_item = null
		return
	var offset := hold_point.global_position - held_item.global_position
	if offset.length() > MAX_HOLD_DISTANCE:
		var item := held_item
		release()
		dropped.emit(item)
		return
	# A guest's copy is frozen: the job moves it, and it has no speed of its own.
	if held_item.freeze:
		return
	# Moving it with physics means it can still bump into things.
	held_item.linear_velocity = offset * HOLD_STRENGTH
	held_item.angular_velocity *= 0.8


func _update_hint(delta: float) -> void:
	$HUD.visible = can_act
	var can_place := can_act and held_item != null and _is_looking_at_surface()
	if can_place:
		place_marker.show_at(held_item, ray.get_collision_point(), rotation.y, delta)
	else:
		place_marker.hide_ghost()
	if not can_act:
		hint.text = ""
	elif held_item:
		hint.text = "Left click: %s    Right click: throw" % ("put it here" if can_place else "drop")
	else:
		var target := look_target()
		hint.text = "Left click: pick up the %s" % target.item_name if target else ""
	hint.visible = hint.text != ""
	_place_hint()


## Under the crosshair when there is something to pick up, out of the way in the corner while carrying.
func _place_hint() -> void:
	var is_carrying := held_item != null
	var spot := 1.0 if is_carrying else 0.5
	hint.anchor_left = spot
	hint.anchor_right = spot
	hint.anchor_top = spot
	hint.anchor_bottom = spot
	hint.grow_horizontal = Control.GROW_DIRECTION_BEGIN if is_carrying else Control.GROW_DIRECTION_BOTH
	hint.offset_right = -22.0 if is_carrying else 0.0
	hint.offset_left = hint.offset_right
	hint.offset_top = -58.0 if is_carrying else 46.0
	hint.offset_bottom = hint.offset_top + 36.0


func _count_steps(delta: float) -> void:
	if not is_on_floor():
		return
	_walked += Vector2(velocity.x, velocity.z).length() * delta
	stride += Vector2(velocity.x, velocity.z).length() * delta / STEP_LENGTH
	if _walked >= STEP_LENGTH:
		_walked -= STEP_LENGTH
		stepped.emit(is_sneaking)


func _update_height(delta: float) -> void:
	_crouch = move_toward(_crouch, 1.0 if is_sneaking else 0.0, delta * 4.7)
	camera.position.y = lerpf(STAND_HEIGHT, CROUCH_HEIGHT, smoothstep(0.0, 1.0, _crouch))


## The item that a click would pick up, or null.
func look_target() -> Grabbable:
	return ray.get_collider() as Grabbable if can_act and held_item == null and not third_person and not is_hidden else null


## Dust from under something that was just put down, once it has settled into place.
func _show_puff(item: Grabbable) -> void:
	var size: Vector3 = ItemKinds.ALL[item.kind]["size"]
	create_tween().tween_callback(func():
		if is_instance_valid(item):
			Effects.puff(get_parent(), item.global_position, size.x)).set_delay(0.09)


func eye_position() -> Vector3:
	return camera.global_position


func is_light_on() -> bool:
	return flashlight.visible


func hold_position() -> Vector3:
	return hold_point.global_position


## Keeps the camera over the burglar's shoulder, and in front of walls.
func _follow(delta: float, direction: Vector3) -> void:
	var pivot := global_position + global_basis * FOLLOW_OFFSET
	var back := camera.global_basis.z * FOLLOW_DISTANCE
	var query := PhysicsRayQueryParameters3D.create(pivot, pivot + back)
	query.exclude = [get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	camera.global_position = pivot + back if hit.is_empty() else pivot + back * maxf(0.15, pivot.distance_to(hit["position"]) / FOLLOW_DISTANCE - 0.08)
	if direction.length() > 0.1:
		_avatar.global_rotation.y = lerp_angle(_avatar.global_rotation.y, atan2(direction.x, direction.z), minf(1.0, delta * 12.0))
	_avatar.animate(delta, Vector2(velocity.x, velocity.z).length(), is_sneaking)
