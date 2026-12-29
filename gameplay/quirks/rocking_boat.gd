class_name RockingBoat
extends Quirk
## A houseboat is never still. Lamps swing, and what lies on bare planks slides to and fro. When the ship's bell rings,
## a big wave is on its way: it sends everybody a step sideways. Crouch, and you keep your feet.
## The waves follow the clock of the night, so they come at the same moment on every computer.

const EVERY := Vector2(19.0, 31.0)
const FIRST := 16.0
const WARNING := 2.6
## How far the boat leans, in radians: always a little, and more in a wave.
const ROCK := 0.013
const HEEL := 0.06
## How fast a wave pushes, for how long, and how little the feet hold meanwhile.
const PUSH := 2.3
const PUSH_SECONDS := 0.5
const GRIP := 0.06
const BUMP_NOISE := 12.0
## Things slide slower than what makes a noise when they stop.
const SLIDE := 0.3
const FASTEST := 0.8
## What fell over lies with its origin this high at most.
const FLOOR := 0.15

## Seconds into the night, and the side it pushes to (1 is toward the quay).
var waves: Array[Vector2] = []
## How far the boat leans now.
var lean := 0.0

## What swings: "node", "rest" (its basis), "gain", "pace", "angle", "speed", and maybe a "light" with its place.
var _swinging: Array[Dictionary] = []
var _bells: Array[Node3D] = []
var _seas: Array[MeshInstance3D] = []
var _wheel: Node3D
var _rugs: Array[Node3D] = []
var _next := 0
var _is_warned := false
var _push_left := 0.0
var _push := Vector3.ZERO
var _speed := 0.0
var _since := 99.0


func begin(_skip: Array[RID]) -> void:
	var at := FIRST
	for i in 60:
		waves.append(Vector2(at, 1.0 if random.randf() < 0.5 else -1.0))
		at += random.randf_range(EVERY.x, EVERY.y)
	for room: Node3D in job.house.get_node("Rooms").get_children():
		var lights := room.get_node("Lights").get_children()
		for thing: Node3D in room.get_node("Decor").get_children():
			var kind: String = thing.get_script().resource_path.get_file().get_basename() if thing.get_script() else ""
			match kind:
				"lantern", "pendant":
					var near := lights.filter(func(light): return light is OmniLight3D and light.name != "Fill" and Vector2(light.position.x - thing.position.x, light.position.z - thing.position.z).length() < 0.1)
					_hang(thing, 3.4, 3.4, near[0] if near else null)
				"sock_line": _hang(thing.washing, 5.0, 4.2)
				"ship_bell": _bells.append(thing.bell)
				"porthole": _seas.append(thing.sea)
				"rug": _rugs.append(thing)
		for thing in room.get_node("Furniture").get_children():
			if thing.name.begins_with("ShipHelm"):
				_wheel = thing.get_node("Model").wheel


func _hang(node: Node3D, gain: float, pace: float, light: Light3D = null) -> void:
	_swinging.append({"node": node, "rest": node.global_basis, "gain": gain, "pace": pace * random.randf_range(0.9, 1.1), "angle": 0.0, "speed": 0.0, "light": light, "place": light.global_position if light else Vector3.ZERO})


## Seconds since the work began, the same for everybody.
func _worked() -> float:
	return job.night_length - job.time_left


func _process(delta: float) -> void:
	delta = minf(delta, 0.05)
	var worked := _worked()
	if job.phase == Job.Phase.WORK:
		_watch_waves(worked)
	_since += delta
	var wave := 0.0
	if _next > 0:
		var after := maxf(0.0, _since - 0.3)
		wave = waves[_next - 1].y * HEEL * smoothstep(0.0, 0.3, _since) * exp(-1.1 * after) * cos(2.3 * after)
	lean = ROCK * (sin(worked * 0.95) + 0.35 * sin(worked * 1.73)) + wave
	for one in _swinging:
		one["speed"] += (-lean * one["gain"] - one["angle"]) * one["pace"] * one["pace"] * delta
		one["speed"] *= exp(-0.5 * delta)
		one["angle"] += one["speed"] * delta
		var turned := Basis(Vector3.RIGHT, one["angle"])
		one["node"].global_basis = turned * one["rest"]
		if one["light"]:
			var top: Vector3 = one["node"].global_position
			one["light"].global_position = top + turned * (one["place"] - top)
	for sea in _seas:
		sea.set_instance_shader_parameter("tilt", lean * 3.5)
	if _wheel:
		_wheel.rotation.z = lean * 14.0
	_ring(worked)
	var player := job.player
	var is_aboard := HousePlan.is_indoors(job.house_id, player.global_position)
	var roll := lean * (player.global_basis * Vector3.FORWARD).x if is_aboard and not player.is_hidden and job.phase == Job.Phase.WORK else 0.0
	if player.slip >= 1.0:
		player.camera.rotation.z = lerpf(player.camera.rotation.z, roll, 1.0 - exp(-10.0 * delta))
	job.extras.sway(lean * 2.2)


## Rings in time, and starts each wave once.
func _watch_waves(worked: float) -> void:
	if _next >= waves.size():
		return
	var left := waves[_next].x - worked
	if left < WARNING and not _is_warned:
		_is_warned = true
		job.extras.hud.say("DING DING! A big wave! Crouch, or it takes you along." if _next < 2 else "DING DING! Crouch!")
		for bell in _bells:
			job.sounds.play_at("ship_bell", bell.global_position, 0.0, 0.0)
	if left <= 0.0:
		_is_warned = false
		_next += 1
		_start_wave(waves[_next - 1].y)


func _start_wave(side: float) -> void:
	_since = 0.0
	job.sounds.play("boat_wave", -7.0)
	if Net.is_host():
		job.extras.homeowner.stumble()
	var player := job.player
	if player.is_sneaking or player.is_climbing or player.is_hidden or not HousePlan.is_indoors(job.house_id, player.global_position):
		return
	_push = Vector3(0, 0, side)
	_push_left = PUSH_SECONDS
	_speed = 0.0
	player.velocity += _push * PUSH


func _ring(worked: float) -> void:
	var left := waves[_next].x - worked if _next < waves.size() else 99.0
	var loud := 1.0 if left < WARNING else exp(-1.6 * _since)
	for bell in _bells:
		bell.rotation.x = -lean * 2.5
		bell.rotation.z = sin(worked * 13.0) * 0.5 * loud


func _physics_process(delta: float) -> void:
	var player := job.player
	player.grip = 1.0
	if job.phase != Job.Phase.WORK:
		return
	if Net.is_host():
		_slide_things(delta)
	if _push_left <= 0.0:
		return
	_push_left -= delta
	player.grip = GRIP
	# A sudden stop means something was in the way.
	var speed := player.velocity.dot(_push)
	if _speed > 1.2 and speed < _speed * 0.4 and player.is_on_wall():
		_push_left = 0.0
		_bump.rpc_id(1)
	_speed = speed


## What lies on bare planks slides with the boat. Rugs hold on to things, and so does the furniture. Whatever is
## as good as home stays there, so nobody loses what they put down well.
func _slide_things(delta: float) -> void:
	if absf(lean) < ROCK * 0.35:
		return
	var holders := job.holders()
	for i in job.items.size():
		var item := job.items[i]
		var at := item.global_position
		if holders.has(i) or at.y > FLOOR or absf(item.linear_velocity.y) > 0.3 or at.distance_to(item.home) <= Job.CLOSE_DISTANCE or not HousePlan.is_indoors(job.house_id, at) or is_on_rug(at):
			continue
		item.sleeping = false
		item.linear_velocity.z = move_toward(item.linear_velocity.z, clampf(lean / ROCK * SLIDE, -FASTEST, FASTEST), 12.0 * delta)
		if item.global_basis.y.y > 0.95: # it slides, it does not fall over
			item.angular_velocity = Vector3(0, item.angular_velocity.y, 0)
			if item.global_basis.y.y < 0.99999:
				item.global_basis = Basis(Vector3.UP, item.global_basis.get_euler().y)


func is_on_rug(at: Vector3) -> bool:
	return _rugs.any(func(rug):
		var way: Vector3 = rug.to_local(at)
		return absf(way.y) < 0.3 and absf(way.x) < rug.size.x / 2.0 and absf(way.z) < rug.size.y / 2.0)


@rpc("any_peer", "call_local", "reliable")
func _bump() -> void:
	var somebody := job.crew.find(Net.sender())
	if Net.is_host() and somebody and job.phase == Job.Phase.WORK:
		job.play_for_all("thud", somebody.global_position, -2.0)
		job.extras.add_noise(BUMP_NOISE, somebody.global_position)
