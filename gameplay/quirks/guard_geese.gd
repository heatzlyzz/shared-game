class_name GuardGeese
extends Quirk
## Three geese patrol the manor, one of them upstairs. Walk near one and it honks the house down. Sneak past and it does not care.
## They hate stairs: each goose stays on its own floor.

const ROOMS := ["Hallway", "Study", "Gallery"]
const SENDS_PER_SECOND := 12.0

var geese: Array[GuardGoose] = []
var _send_timer := 0.0


func begin(skip: Array[RID]) -> void:
	var rooms := job.house.get_node("Rooms")
	for room_name: String in ROOMS:
		var room := rooms.get_node_or_null(room_name)
		if room == null:
			continue
		var goose := GuardGoose.new()
		goose.job = job
		goose.is_puppet = not Net.is_host()
		var spot: Variant = free_floor(room, Vector3(0.5, 0.8, 0.5), skip)
		add_child(goose)
		goose.place(spot if spot != null else room.global_position)
		geese.append(goose)


func _physics_process(delta: float) -> void:
	_send_timer -= delta
	if job.phase == Job.Phase.WORK and Net.is_online and Net.is_host() and _send_timer <= 0.0:
		_send_timer = 1.0 / SENDS_PER_SECOND
		_receive.rpc(geese.map(func(goose): return goose.get_sync()))


@rpc("authority", "call_remote", "unreliable_ordered")
func _receive(data: Array) -> void:
	for i in mini(data.size(), geese.size()):
		geese[i].apply_sync(data[i])


class GuardGoose extends Walker:
	const HEAR_WALKING := 2.0
	const HEAR_SNEAKING := 0.55
	const NOISE := 24.0
	const REST := 7.0
	const WALK := 0.55
	const CHARGE := 1.45
	## A charge ends here, right in front of the burglar. Geese are all talk.
	const CLOSE := 0.75
	const CHARGE_SECONDS := 2.6

	var job: Job
	var _rest := 0.0
	var _wait := 2.0
	var _body := GooseModel.new(true)
	var _was_loud := false
	var _victim: Node3D
	var _speech: Label3D

	func _ready() -> void:
		speed = WALK
		_body.scale = Vector3.ONE * 0.85
		add_child(_body)
		_speech = _speech_label(1.15)

	func place(at: Vector3) -> void:
		global_position = at
		_target_position = at

	func _physics_process(delta: float) -> void:
		if is_puppet:
			_follow_host(delta)
		elif job.phase == Job.Phase.WORK:
			_patrol(delta)
		if not _speech.text.is_empty() and not _was_loud:
			_body.honk()
		_was_loud = not _speech.text.is_empty()
		_body.pose = "charge" if _was_loud and is_moving else ("stare" if _was_loud else "calm")
		_body.face.target = _nearest_eyes() if _was_loud else Vector3.INF
		_body.animate(delta, (CHARGE if _was_loud else WALK) if is_moving else 0.0)

	## Everybody gets the evil eye, on every computer.
	func _nearest_eyes() -> Vector3:
		var best := Vector3.INF
		for somebody in job.crew.everyone():
			var eyes: Vector3 = somebody.global_position + Vector3.UP * 1.3
			if not best.is_finite() or global_position.distance_to(eyes) < global_position.distance_to(best):
				best = eyes
		return best

	func _patrol(delta: float) -> void:
		_rest -= delta
		if _rest < REST - CHARGE_SECONDS:
			_speech.text = ""
			speed = WALK
		elif is_instance_valid(_victim) and is_moving and global_position.distance_to(_victim.global_position) < CLOSE:
			stop()
			_wait = CHARGE_SECONDS
		var somebody := _hears()
		if somebody and _rest <= 0.0:
			_rest = REST
			_speech.text = "HONK!"
			job.play_for_all("honk", global_position, 3.0)
			job.extras.add_noise(NOISE, global_position, true)
			_victim = somebody
			speed = CHARGE
			_waddle_to(somebody.global_position)
		if is_moving:
			_follow_path(delta)
			_wait = randf_range(1.5, 4.0)
		else:
			_wait -= delta
			if _wait <= 0.0:
				_waddle_to(random_floor_point())

	## Only goes where no stairs are on the way.
	func _waddle_to(at: Vector3) -> void:
		walk_to(at)
		for point in PackedVector3Array([at]) + _path:
			if absf(point.y - global_position.y) > 0.3:
				stop()

	func _hears() -> Node3D:
		for somebody in job.crew.everyone():
			if somebody.is_hidden:
				continue
			var reach := HEAR_SNEAKING if somebody.is_sneaking else HEAR_WALKING
			if global_position.distance_to(somebody.global_position) < reach and not _is_wall_between(somebody):
				return somebody
		return null

	func _is_wall_between(somebody: Node3D) -> bool:
		var ray := PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 1.3, somebody.global_position + Vector3.UP * 1.3)
		ray.exclude = [job.player.get_rid()]
		var hit := get_world_3d().direct_space_state.intersect_ray(ray)
		return not hit.is_empty() and hit["collider"] is StaticBody3D

	func get_sync() -> Array:
		return [global_position, rotation.y, is_moving, _speech.text]

	func apply_sync(data: Array) -> void:
		_target_position = data[0]
		_target_yaw = data[1]
		is_moving = data[2]
		_speech.text = data[3]
