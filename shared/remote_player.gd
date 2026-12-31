class_name RemotePlayer
extends Node3D
## A friend: their burglar, name, flashlight and whatever they carry.

const SMOOTHING := 14.0
const STAND_EYES := 1.55
const CROUCH_EYES := 0.7
const TOO_CLOSE := 0.85
const HOLD_OFFSET := Vector3(0.22, -0.5, -0.95)

var id := 0
var is_sneaking := false
var is_hidden := false
var pitch := 0.0
## The funny move they are doing, or "".
var emote := ""
## Something both hands are busy with, one of Emotes.WORK.
var work := ""
## How far they tip over on the zipline. See Player.tilt.
var tilt := 0.0
var sounds: SoundBox

var _avatar := Avatar.new()
var _name := Label3D.new()
var _light := SpotLight3D.new()
var _seen := false
var _walked := 0.0
var _zip: ZipHandle


func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_ON
	# Players look along -Z, but models face +Z.
	_avatar.rotation.y = PI
	_avatar.steps_to_turn = true
	add_child(_avatar)
	_name.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_name.position.y = 2.05
	_name.font_size = 40
	_name.outline_size = 12
	_name.pixel_size = 0.004
	add_child(_name)
	_light.light_color = Color(1, 0.95, 0.82)
	_light.light_energy = 3.0
	_light.spot_range = 11.0
	_light.spot_angle = 32.0
	add_child(_light)
	hide()
	refresh()


func refresh() -> void:
	var info: Dictionary = Net.players.get(id, {})
	if not info.is_empty():
		_name.text = info["name"]
		_avatar.set_look(info["look"])


func _physics_process(delta: float) -> void:
	var move: Array = Net.moves.get(id, [])
	if move.is_empty():
		return
	var before := global_position
	var weight := minf(1.0, delta * SMOOTHING)
	var jumped := not _seen or global_position.distance_to(move[0]) > 4.0
	global_position = move[0] if jumped else global_position.lerp(move[0], weight)
	rotation.y = move[1] if jumped else lerp_angle(rotation.y, move[1], weight)
	emote = Emotes.clean(move[7])
	tilt = lerpf(tilt, move[2], weight) if emote == "zip" else 0.0
	pitch = 0.0 if emote == "zip" else float(move[2])
	is_sneaking = bool(move[3])
	is_hidden = move.size() > 6 and bool(move[6])
	_avatar.visible = not is_hidden and not _is_in_the_way()
	_avatar.emotes.goal = emote if emote != "" else work
	_seen = true
	show()
	if jumped:
		reset_physics_interpolation()
	_light.visible = bool(move[4])
	_light.position = Vector3(0.2, _eyes() - 0.15, -0.25)
	_light.rotation.x = pitch
	var speed := 0.0 if jumped else Vector2(global_position.x - before.x, global_position.z - before.z).length() / delta
	if emote == "zip" or _zip:
		speed = 0.0
		_hang(delta)
	_avatar.animate(delta, speed, is_sneaking and _zip == null, bool(move[5]))
	if _zip:
		_zip.grip(_avatar)
	_walked += speed * delta
	if _walked > Player.STEP_LENGTH and sounds:
		_walked = 0.0
		sounds.play_at("footstep_%d" % randi_range(1, 4), global_position, -14.0 if is_sneaking else -4.0, 0.08)


## On the zipline the grips hold them, and a moment longer until they stand again.
func _hang(delta: float) -> void:
	if _zip == null:
		_zip = ZipHandle.new()
		add_child(_zip)
	var stand := Transform3D(global_basis * Basis(Vector3.UP, PI), global_position)
	_zip.hang(_avatar, stand, TreeHouse.wheel_at(global_position), tilt, emote == "zip", delta)
	if emote != "zip" and _zip.hold <= 0.0:
		_zip.queue_free()
		_zip = null


## Somebody looks out of a wardrobe, right into the inside of this head.
func _is_in_the_way() -> bool:
	var camera := get_viewport().get_camera_3d()
	var player := camera.get_parent() as Player if camera else null
	if player == null or not player.is_hidden:
		return false
	var way := global_position - camera.global_position
	return Vector2(way.x, way.z).length() < TOO_CLOSE and absf(way.y) < 2.0


## Moves the mouth. 0 is silent, 1 is shouting.
func talk(how_loud: float) -> void:
	_avatar.face.is_talking = how_loud > 0.02


## Sits down facing this way, or gets up with NAN.
func seat(turn: float) -> void:
	_avatar.seat_turn = turn


## One arm goes up to throw a snowball.
func throw_pose(is_up: bool) -> void:
	_avatar.one_arm = is_up
	_avatar.gesture = "lob" if is_up else ""


## A point on the inside of a glove. See Avatar.palm.
func palm(side: String, far := 0.8) -> Vector3:
	return _avatar.palm(side, far)


## Where the body is and which way it faces (+Z), as drawn.
func body_frame() -> Transform3D:
	return _avatar.get_global_transform_interpolated()


func eye_position() -> Vector3:
	return global_position + Vector3.UP * _eyes()


func is_light_on() -> bool:
	return _light.visible


func hold_position() -> Vector3:
	if emote == "zip":
		return Player.between_knees(self)
	var at: Vector3 = eye_position() + Basis.from_euler(Vector3(pitch, rotation.y, 0.0)) * HOLD_OFFSET
	return Vector3(at.x, maxf(at.y, global_position.y + Player.LOWEST_HOLD), at.z)


func _eyes() -> float:
	return CROUCH_EYES if is_sneaking else STAND_EYES
