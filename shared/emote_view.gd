class_name EmoteView
extends Node3D
## Does the funny moves of the player at this computer: opens the wheel, and looks at them from the front meanwhile.
## The eyes of the player stay where they are, so nothing changes for who can see them.

const GLIDE_SECONDS := 0.32
const DISTANCE := 2.7
const LOOK_AT := Vector3(0, 1.08, 0)
## Closer than this to the eyes, the camera would be inside the head.
const HEAD_ROOM := 0.75
## On the zipline: a little to the side of straight behind, and how much the picture tips along.
const BESIDE := 0.42
const TIP := 0.16
const RIDE_DISTANCE := 3.0
## Parts of the cable: where the camera may leave the head, and where the whole distance is out of the leaves.
const LEAVES := Vector2(0.08, 0.4)
## And the part that goes along under the roof: how far the camera goes around, and down.
const EAVES := Vector2(0.38, 0.8)
const ROUND := 0.5
const DUCK := 0.4

var player: Player
var wheel := EmoteWheel.new()

var _camera := Camera3D.new()
var _light := OmniLight3D.new()
## Only needed when nobody sees the player otherwise.
var _avatar: Avatar
var _out := 0.0
var _wait := 0.0
var _turn := 0.0
var _height := 0.35
var _left := 0.0
var _last := "dance"
var _zip: ZipHandle
var _tip := 0.0
var _far := DISTANCE
## How far the ride has moved the camera away from _turn and _height.
var _led := Vector2.ZERO


func _ready() -> void:
	top_level = true
	_camera.fov = 52.0
	_camera.current = false
	add_child(_camera)
	_light.light_energy = 0.55
	_light.omni_range = 5.0
	_light.light_color = Color(1.0, 0.93, 0.82)
	_camera.add_child(_light)
	_light.hide()
	add_child(wheel)
	wheel.can_open = func(): return player.can_act and not player.is_hidden and not player.is_climbing
	wheel.has_full_hands = func(): return player.held_item != null
	wheel.picked.connect(func(id): start(id if id != "" else _last))


func start(id: String) -> void:
	if player.held_item or not player.can_act or player.is_hidden or player.is_climbing or not Emotes.ALL.has(id):
		return
	if player.emote == "" and _out == 0.0:
		_turn = _best_side()
		_height = 0.35
	_last = id
	player.emote = id
	_left = Emotes.ALL[id]["seconds"]
	if not player.third_person and _avatar == null:
		_avatar = Avatar.new()
		_avatar.steps_to_turn = true
		_avatar.hide()
		add_child(_avatar)
	if _avatar and _out == 0.0:
		_avatar.set_look(Career.look)
	_camera.make_current()


## Shows a fall, whatever the player wants.
func fall(id: String) -> void:
	# On the zipline from behind, or the house would get in between. What happens after it is seen from the same side.
	if id == "zip":
		_turn = player.ride.tree.turn + PI + BESIDE
		_height = 0.42
		_led = Vector2.ZERO
	elif _out == 0.0:
		_turn = _best_side()
		_height = 0.5
		_led = Vector2.ZERO
	player.emote = id
	if not player.third_person and _avatar == null:
		_avatar = Avatar.new()
		_avatar.hide()
		add_child(_avatar)
	if _avatar:
		_avatar.set_look(Career.look)
	# The first bit of the ride is seen through the own eyes, or the camera would be in the tree.
	_wait = 0.55 if id == "zip" else 0.0


func stop() -> void:
	player.emote = ""


## The mouse walks around the burglar instead of turning them.
func look(by: Vector2) -> void:
	_turn -= by.x
	_height = clampf(_height + by.y, -0.05, 1.1)


func is_showing() -> bool:
	return _out > 0.0


func _physics_process(delta: float) -> void:
	if player.emote == "":
		return
	if Emotes.FALLS.has(player.emote):
		return # player.gd decides when that is over
	_left -= delta
	var is_leaving := player.can_act and Input.get_vector("move_left", "move_right", "move_forward", "move_back") != Vector2.ZERO
	if _left <= 0.0 or is_leaving or not player.can_act or player.is_hidden or player.is_climbing or player.held_item:
		stop()


func _process(delta: float) -> void:
	var was_out := _out
	_wait -= delta
	_out = move_toward(_out, 1.0 if player.emote != "" and _wait <= 0.0 else 0.0, delta / GLIDE_SECONDS)
	if was_out == 0.0 and _out > 0.0:
		_camera.make_current()
	if _out == 0.0:
		if was_out > 0.0:
			player.camera.make_current()
			_light.hide()
			if player.hands and not player.is_hidden:
				player.hands.show()
			if _avatar:
				_avatar.hide()
			if _zip:
				_zip.queue_free()
				_zip = null
		return
	var feet := player.seen_position()
	var is_riding := player.emote == "zip" and player.ride != null
	var middle := feet + LOOK_AT * (0.55 if player.emote == "dead" else 1.0)
	if is_riding: # around to the garden side and down, or the gutter would be in the picture
		var near := smoothstep(EAVES.x, EAVES.y, player.ride.part)
		_led = Vector2(angle_difference(player.ride.tree.turn + PI, player.ride.end_turn()) * ROUND, -DUCK) * near
	var way := Vector3(sin(_turn + _led.x), _height + _led.y, cos(_turn + _led.x)).normalized()
	if is_riding: # not back into the leaves
		_far = clampf((player.ride.part - LEAVES.x) / (LEAVES.y - LEAVES.x), 0.0, 1.0) * RIDE_DISTANCE
	else:
		_far = lerpf(_far, DISTANCE, 1.0 - exp(-5.0 * delta)) if was_out > 0.0 else DISTANCE
	var goal := Transform3D(Basis.IDENTITY, middle + way * maxf(0.5, player.free_part(middle, way * _far) * _far)).looking_at(middle)
	_tip = lerpf(_tip, -clampf(player.tilt, -1.2, 1.2) * TIP if is_riding else 0.0, 1.0 - exp(-8.0 * delta))
	goal.basis = goal.basis * Basis(Vector3.BACK, _tip)
	_camera.global_transform = player.camera.global_transform.interpolate_with(goal, smoothstep(0.0, 1.0, _out))
	if player.hands:
		player.hands.hide()
	_light.visible = not player.third_person
	if _avatar:
		var stand := Transform3D(Basis(Vector3.UP, player.global_rotation.y + PI), feet)
		_avatar.global_transform = stand.scaled_local(_avatar.build)
		if is_riding or _zip:
			_hang(stand, delta)
		_avatar.emotes.goal = player.emote
		_avatar.animate(delta, 0.0)
		if _zip:
			_zip.grip(_avatar)
		_avatar.visible = _camera.global_position.distance_to(player.camera.global_position) > HEAD_ROOM


func _hang(stand: Transform3D, delta: float) -> void:
	if _zip == null:
		_zip = ZipHandle.new()
		add_child(_zip)
	_zip.hang(_avatar, stand, TreeHouse.wheel_at(player.seen_position()), player.tilt, player.emote == "zip", delta)
	if player.emote != "zip" and _zip.hold <= 0.0:
		_zip.queue_free()
		_zip = null


## In front of the burglar when there is room, or else as close to it as possible.
func _best_side() -> float:
	var front := player.facing()
	var middle := player.global_position + LOOK_AT
	var best := front
	var most := -INF
	for i in 12:
		var side := front + i * TAU / 12.0
		var room := player.free_part(middle, Vector3(sin(side), 0.35, cos(side)).normalized() * DISTANCE)
		var score := room + 0.35 * cos(side - front)
		if score > most:
			most = score
			best = side
	return best
