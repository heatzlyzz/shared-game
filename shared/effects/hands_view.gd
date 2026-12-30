extends Node3D
## What the player sees of themself: gloved hands, the torch, and the carried item gently swaying.
## Only the item's Model is moved here. Its physics body still goes where the physics takes it.

const Models := preload("res://shared/effects/hand_models.gd")
## Render layer for things in the hands, so the flashlight does not burn them out.
const LAYER := 1 << 19
const SETTLE_TIME := 0.13
const TORCH_POSE := Vector3(0.25, -0.235, -0.44)
const REACH_POSE := Vector3(-0.21, -0.27, -0.5)
const HAUL_POSE := Vector3(0.0, -0.33, -0.62)
const HAUL_GRIP := Vector2(0.26, 0.0)
const DOWN := Vector3(0.0, -0.34, 0.1)

## Held by the foot, because the middle is too thin or in the way.
const HOLD_LOW := ["flamingo"]

static var _grips := {}

var player: Player

var _right := MeshInstance3D.new()
var _left := MeshInstance3D.new()
var _torch_hand := MeshInstance3D.new()
var _item: Grabbable
var _item_place := Transform3D.IDENTITY # in camera space
var _held_for := 0.0
var _grip := Vector2.ZERO
## Each from 0 to 1.
var _raise := 0.0
var _holding := 0.0
var _reach := 0.0
var _torch_up := 1.0
var _fling := 0.0
var _sway := Vector2.ZERO
var _lean := 0.0
## 0 standing, 1 walking, without a jolt in between.
var _walking := 0.0
var _last_turn := Vector2.ZERO
var _time := 0.0
## Items gliding from the hands back to their body: [item, start, time].
var _settling: Array[Array] = []


func _ready() -> void:
	_right.mesh = Models.open_hand()
	_left.mesh = Models.open_hand()
	_torch_hand.mesh = Models.fist()
	var torch := MeshInstance3D.new()
	torch.mesh = Models.torch()
	torch.position.z = -0.035
	_torch_hand.add_child(torch)
	for part: MeshInstance3D in [_right, _left, _torch_hand, torch]:
		part.layers = LAYER
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for hand: MeshInstance3D in [_right, _left, _torch_hand]:
		add_child(hand)
	# A little glow on the hands only, so they can be made out in the dark.
	var glow := OmniLight3D.new()
	glow.light_color = Color(1.0, 0.9, 0.78)
	glow.light_energy = 0.35
	glow.omni_range = 1.8
	glow.light_cull_mask = LAYER
	glow.light_specular = 0.2
	glow.position = Vector3(0.05, 0.15, 0.05)
	add_child(glow)
	player.flashlight.light_cull_mask &= ~LAYER
	player.flashlight.shadow_caster_mask &= ~LAYER
	player.thrown.connect(func(_thrown): _fling = 1.0)
	_last_turn = _turn()
	refresh()
	_let_lamps_reach_hands.call_deferred()


func refresh() -> void:
	Models.set_look(Career.look)


## Rooms limit which layers their lamps shine on. What is carried should still be lit by them.
func _let_lamps_reach_hands() -> void:
	for light: Light3D in get_tree().current_scene.find_children("*", "Light3D", true, false) if get_tree().current_scene else []:
		if light != player.flashlight and light.light_cull_mask & 1:
			light.light_cull_mask |= LAYER


func _process(delta: float) -> void:
	delta = minf(delta, 0.05)
	_time += delta
	visible = player.can_act and not player.is_hidden
	_raise = _ease_to(_raise, 1.0 if player.can_act else 0.0, 7.0, delta) if visible else 0.0
	_update_sway(delta)
	_update_item(delta)
	_settle(delta)
	if visible:
		_pose_hands(delta)


func _turn() -> Vector2:
	return Vector2(player.rotation.y, player.camera.rotation.x)


func _update_sway(delta: float) -> void:
	var turn := _turn()
	var speed := Vector2(angle_difference(_last_turn.x, turn.x), turn.y - _last_turn.y) / delta
	_last_turn = turn
	_sway = _sway.lerp((speed * 0.022).limit_length(0.13), 1.0 - exp(-9.0 * delta))
	var sideways := player.velocity.dot(player.global_basis.x) / Player.WALK_SPEED
	_lean = _ease_to(_lean, clampf(sideways, -1.0, 1.0) * 0.06, 6.0, delta)
	_walking = _ease_to(_walking, clampf(Vector2(player.velocity.x, player.velocity.z).length() / Player.WALK_SPEED, 0.0, 1.0), 7.0, delta)
	_fling = move_toward(_fling, 0.0, delta * 3.2)


## A small figure of eight, in step with the feet.
func _bob() -> Vector3:
	var step := player.stride * PI
	# A moment after the feet, like something with weight.
	return Vector3(sin(step - 0.35) * 0.01, -pow(cos(step - 0.35), 2.0) * 0.014, -sin(step * 2.0 - 0.5) * 0.004) * _walking + Vector3(0, sin(_time * 1.7) * 0.002, 0)


func _update_item(delta: float) -> void:
	var item := player.held_item if is_instance_valid(player.held_item) else null
	if item != _item:
		if is_instance_valid(_item):
			_let_go(_item)
		_item = item
		if item:
			_take(item)
	if item == null:
		return
	_held_for += delta
	var eyes := player.camera.global_transform
	# The body trails behind while walking. Hide that, unless something is really in its way.
	var trail := player.velocity / Player.HOLD_STRENGTH * Vector3(1, 0, 1)
	var behind := player.hold_position().distance_to(item.global_position)
	trail *= clampf(1.0 - (behind - trail.length() - 0.05) / 0.15, 0.0, 1.0) * 0.85
	var turned := Basis.from_euler(Vector3(_sway.y * 0.8, player.rotation.y - _sway.x, _sway.x * 0.7 - _lean))
	var goal := eyes.affine_inverse() * Transform3D(turned, item.global_position + trail)
	goal.origin += _bob() + Vector3(-_sway.x, -_sway.y, 0.0) * 0.12
	var speed := lerpf(8.0, 24.0, smoothstep(0.0, 0.35, _held_for))
	_item_place = _item_place.interpolate_with(goal, 1.0 - exp(-speed * delta))
	_model(item).global_transform = eyes * _item_place


func _take(item: Grabbable) -> void:
	_settling = _settling.filter(func(entry): return is_instance_valid(entry[0]) and entry[0] != item)
	var model := _model(item)
	_item_place = player.camera.global_transform.affine_inverse() * model.global_transform
	model.layers = LAYER
	# Something this close that moves all the time would make every lamp draw its shadows again.
	model.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_grip = _find_grip(item)
	_held_for = 0.0


func _let_go(item: Grabbable) -> void:
	_model(item).layers = 1
	_model(item).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	_settling.append([item, _model(item).global_transform, 0.0])


## Glides the picture of an item to where its body went.
func _settle(delta: float) -> void:
	for entry in _settling.duplicate():
		if not is_instance_valid(entry[0]):
			_settling.erase(entry)
			continue
		var item: Grabbable = entry[0]
		entry[2] += delta
		var done := smoothstep(0.0, SETTLE_TIME, entry[2])
		if done >= 1.0 or not player.can_act:
			_model(item).transform = Transform3D.IDENTITY
			_settling.erase(entry)
		else:
			_model(item).global_transform = entry[1].interpolate_with(item.global_transform, done)


func _pose_hands(delta: float) -> void:
	var is_hauling := player.hauling != null
	var is_holding := _item != null or is_hauling
	_holding = _ease_to(_holding, 1.0 if is_holding else 0.0, 11.0 if is_holding else 8.0, delta)
	_torch_up = _ease_to(_torch_up, 0.0 if is_holding else 1.0, 9.0, delta)
	var target := player.look_target()
	_reach = _ease_to(_reach, 1.0 if target and not is_holding else 0.0, 7.0, delta)
	var is_lit := player.is_light_on()
	Models.set_torch_lit(is_lit)
	var bob := _bob()
	var drift := Vector3(-_sway.x, -_sway.y, 0.0) * 0.22
	# Torch in the right hand while nothing is carried.
	var rest := TORCH_POSE + (Vector3.ZERO if is_lit else Vector3(0.02, -0.06, 0.05))
	_torch_hand.position = rest + bob + drift + DOWN * (2.0 - _torch_up - _raise)
	_torch_hand.rotation = Vector3(0.06 - _sway.y * 0.6 - (0.0 if is_lit else 0.5), 0.1 + _sway.x * 0.8, _lean * 1.5)
	_torch_hand.visible = _torch_up > 0.02
	player.flashlight.cone_strength = _torch_up * _raise
	# Both hands hug the item at its real outline, or drop out of view.
	var throw := Vector3(0, 0.05, -0.16) * sin(_fling * PI) * float(not is_holding)
	for side: float in [1.0, -1.0]:
		var hand := _right if side > 0.0 else _left
		var idle := Transform3D(Basis.from_euler(Vector3(0.5, 0.3 * side, 0.0)), Vector3(0.24 * side, -0.36, -0.55) + DOWN * 0.7)
		if side < 0.0:
			idle.origin = idle.origin.lerp(REACH_POSE + bob + drift, _reach * _raise)
		var place := Transform3D(Basis.IDENTITY, HAUL_POSE + bob + drift) if is_hauling and _item == null else _item_place
		var grip := HAUL_GRIP if is_hauling and _item == null else _grip
		var hug := place * Transform3D(Basis.from_euler(Vector3(0.62, 0.6 * side, -0.1 * side)), Vector3((grip.x + 0.02) * side, grip.y, 0.012))
		var pose := idle.interpolate_with(hug, _holding)
		pose.origin += throw + DOWN * (1.0 - _raise)
		if side < 0.0:
			pose.basis = pose.basis * Basis.from_scale(Vector3(-1, 1, 1))
		hand.transform = pose
		hand.visible = _holding > 0.02 or _fling > 0.0 or (side < 0.0 and _reach > 0.02)


## Half the width of the item where the hands go, and how high that is: at its widest low part.
static func _find_grip(item: Grabbable) -> Vector2:
	if not _grips.has(item.kind):
		var size: Vector3 = ItemKinds.ALL[item.kind]["size"]
		var widths := PackedFloat32Array([0.02, 0.02, 0.02, 0.02])
		for point in _model(item).mesh.get_faces():
			var band := roundi((point.y / size.y - 0.15) / 0.1)
			if band >= 0 and band < widths.size() and absf(point.z) < 0.06:
				widths[band] = maxf(widths[band], absf(point.x))
		var best := 1
		if item.kind in HOLD_LOW:
			best = 0
			widths.resize(1)
		for band in widths.size():
			if band != best and widths[band] > widths[best] + 0.012:
				best = band
		_grips[item.kind] = Vector2(widths[best], size.y * (0.15 + best * 0.1))
	return _grips[item.kind]


static func _model(item: Grabbable) -> MeshInstance3D:
	return item.get_node("Model")


static func _ease_to(from: float, to: float, speed: float, delta: float) -> float:
	return lerpf(from, to, 1.0 - exp(-speed * delta))
