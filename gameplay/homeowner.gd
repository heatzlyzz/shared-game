class_name Homeowner
extends Walker
## Sleeps down the hall. Wakes up when it gets too noisy, then searches with a flashlight.

signal spoke(line: String)
signal caught_somebody
signal went_to_bed

enum State { ASLEEP, WAKING, SEARCHING, LEAVING }

const WAKE_SECONDS := 3.0
const SEARCH_STOPS := 4
const LOOK_SECONDS := 2.2
const VIEW_ANGLE := 32.0
## How far he sees somebody in the dark, and somebody in full light.
const VIEW_DISTANCE := 2.6
const LIT_VIEW_DISTANCE := 7.5
const MODEL := preload("res://gameplay/models/homeowner.glb")

var state := State.ASLEEP
## Whether he had to get up at all tonight.
var was_woken := false
var job: Job
## Who he is looking at.
var watched: Node3D
var bedroom := Vector3.ZERO
## Rises from 0 to 1 while the player is in the flashlight beam.
var suspicion := 0.0
## Set for each house: his name, pajamas and how fast he notices people.
var info: Dictionary = Houses.ALL["cottage"]

var _timer := 0.0
var _stops_left := 0
var _noise_at := Vector3.ZERO
var _last_step := 0.0
var _speech: Label3D
var _body: Node3D
var _left_leg: Node3D
var _right_leg: Node3D
var _left_arm: Node3D
var _light: SpotLight3D


func _ready() -> void:
	speed = info["speed"]
	_build()
	hide()


## Something loud happened. Starts waking up, with a warning first.
func wake(noise_at: Vector3) -> void:
	_noise_at = noise_at
	if state != State.ASLEEP:
		return
	state = State.WAKING
	was_woken = true
	_timer = WAKE_SECONDS
	spoke.emit("%s: Mmmh? Is somebody there?   HIDE!" % info["grandpa"])
	job.play_for_all("mumble", bedroom, 4.0)


func fall_silent() -> void:
	set_physics_process(false)


func _physics_process(delta: float) -> void:
	if is_puppet:
		if visible:
			_follow_host(delta)
			_animate(delta)
		return
	match state:
		State.WAKING:
			_timer -= delta
			if _timer <= 0.0:
				_enter_room()
		State.SEARCHING:
			_search(delta)
			_look_for_player(delta)
		State.LEAVING:
			_follow_path(delta)
			_look_for_player(delta)
			if not is_moving:
				state = State.ASLEEP
				hide()
				went_to_bed.emit()
	if visible:
		_animate(delta)


func _enter_room() -> void:
	state = State.SEARCHING
	global_position = bedroom
	suspicion = 0.0
	_stops_left = SEARCH_STOPS
	_timer = LOOK_SECONDS
	show()
	job.play_for_all("door", global_position)
	walk_to(_noise_at)


## He heard something while he was up: goes there next, without counting it as one of his stops.
func investigate(at: Vector3) -> void:
	if state != State.SEARCHING or suspicion > 0.0:
		return
	_speech.text = "What was that?!"
	_timer = LOOK_SECONDS
	walk_to(at)


func _search(delta: float) -> void:
	if suspicion > 0.0 and is_instance_valid(watched):
		# Stop and stare at whatever that is.
		turn_toward(watched.global_position, delta, 2.0)
		return
	if is_moving:
		_follow_path(delta)
		return
	# Stand still and sweep the flashlight around.
	_timer -= delta
	rotation.y += sin(_timer * 2.6) * 1.3 * delta
	if _timer > 0.0:
		return
	_timer = LOOK_SECONDS
	_stops_left -= 1
	if _stops_left > 0:
		_speech.text = ["Hello?", "Must be the wind...", "%s? Is that you?" % info["dog"], "I heard that!"].pick_random()
		walk_to(random_floor_point())
	else:
		_speech.text = "Hmph. Back to bed."
		state = State.LEAVING
		walk_to(bedroom)


func _look_for_player(delta: float) -> void:
	var seen: Node3D = null
	for somebody in job.crew.everyone():
		if can_see(somebody):
			seen = somebody
	if seen:
		watched = seen
		if suspicion == 0.0:
			job.play_for_all("alert", watched.eye_position(), 2.0)
		suspicion += delta / info["spot"]
		_speech.text = "!"
		if suspicion >= 1.0:
			_speech.text = "PUT THAT... back?"
			caught_somebody.emit()
	else:
		suspicion = maxf(0.0, suspicion - delta)


func can_see(somebody: Node3D) -> bool:
	if somebody.is_hidden:
		return false
	var eyes := global_position + Vector3.UP * 1.5
	var target: Vector3 = somebody.eye_position()
	var to_player := target - eyes
	var reach := lerpf(VIEW_DISTANCE, LIT_VIEW_DISTANCE, job.tools.visibility(somebody))
	if to_player.length() > reach:
		return false
	var flat := Vector3(to_player.x, 0.0, to_player.z)
	if flat.length() > 0.4 and rad_to_deg(global_basis.z.angle_to(flat)) > VIEW_ANGLE:
		return false
	var query := PhysicsRayQueryParameters3D.create(eyes, target)
	query.exclude = [job.player.get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	return hit.is_empty() or hit["collider"] is Grabbable


func _animate(delta: float) -> void:
	var swing := sin(walked * 7.0) * 0.45 if is_moving else 0.0
	_left_leg.rotation.x = lerpf(_left_leg.rotation.x, swing, delta * 12.0)
	_right_leg.rotation.x = lerpf(_right_leg.rotation.x, -swing, delta * 12.0)
	_left_arm.rotation.x = lerpf(_left_arm.rotation.x, -swing * 0.8, delta * 12.0)
	_body.position.y = absf(sin(walked * 7.0)) * 0.035
	_body.rotation.z = sin(walked * 7.0) * 0.05
	if walked - _last_step > 0.45:
		_last_step = walked
		job.sounds.play_at("slipper_step", global_position, -4.0)


func _build() -> void:
	_body = Node3D.new()
	add_child(_body)
	var upper := _take_parts(MODEL, ["Body", "ArmL", "ArmR"], _body)
	var legs := _take_parts(MODEL, ["LegL", "LegR"], self)
	_paint(upper, "Pajamas", info["pajamas"])
	_paint(legs, "Pajamas", info["pajamas"])
	_left_arm = upper[1]
	_left_leg = legs[0]
	_right_leg = legs[1]
	_light = SpotLight3D.new()
	_light.position = Vector3(-0.05, -0.075, 0.54)
	_light.rotation_degrees = Vector3(-8, 180, 0)
	_light.light_color = Color(1, 0.9, 0.65)
	_light.light_energy = 6.0
	_light.spot_range = 8.0
	_light.spot_angle = VIEW_ANGLE
	_light.shadow_enabled = true
	upper[2].add_child(_light)
	_speech = _speech_label(2.05)


## What guests need to know to show him.
func get_sync() -> Array:
	return [global_position, rotation.y, state, suspicion, is_moving, _speech.text]


func apply_sync(data: Array) -> void:
	_target_position = data[0]
	_target_yaw = data[1]
	state = data[2]
	suspicion = data[3]
	is_moving = data[4]
	_speech.text = data[5]
	var is_up := state in [State.SEARCHING, State.LEAVING]
	if is_up and not visible:
		global_position = _target_position
	visible = is_up
