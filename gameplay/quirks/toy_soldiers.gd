class_name ToySoldiers
extends Quirk
## Gunther's wind-up soldiers march through the rooms. They are deaf, but they drum when they see somebody.

const COUNT := 3
const SENDS_PER_SECOND := 12.0
const ROOMS := ["Hallway", "LivingRoom", "Study"]

var soldiers: Array[Soldier] = []
var _send_timer := 0.0


func begin(skip: Array[RID]) -> void:
	var rooms := job.house.get_node("Rooms")
	for i in COUNT:
		var soldier := Soldier.new()
		soldier.job = job
		soldier.is_puppet = not Net.is_host()
		var spot: Variant = free_floor(rooms.get_node(ROOMS[i]), Vector3(0.5, 0.8, 0.5), skip)
		add_child(soldier)
		soldier.place(spot if spot != null else rooms.get_node("Hallway").global_position)
		soldiers.append(soldier)


func _physics_process(delta: float) -> void:
	_send_timer -= delta
	if job.phase == Job.Phase.WORK and Net.is_online and Net.is_host() and _send_timer <= 0.0:
		_send_timer = 1.0 / SENDS_PER_SECOND
		_receive.rpc(soldiers.map(func(soldier): return soldier.get_sync()))


@rpc("authority", "call_remote", "unreliable_ordered")
func _receive(data: Array) -> void:
	for i in mini(data.size(), soldiers.size()):
		soldiers[i].apply_sync(data[i])


class Soldier extends Walker:
	const SEES := 2.7
	const SEES_SNEAKING := 1.8
	const VIEW := 34.0
	const NOISE := 26.0
	const REST := 7.0
	const SIZE := 0.42
	const MODEL := preload("res://world/street/models/nutcracker.glb")
	const MeshKit := preload("res://world/lib/mesh_kit.gd")

	var job: Job
	var _rest := 0.0
	var _wait := 2.0
	var _body := Node3D.new()
	var _key := Node3D.new()
	var _beam := SpotLight3D.new()
	var _speech: Label3D
	var _time := 0.0

	func _ready() -> void:
		speed = 0.5
		var model := MODEL.instantiate()
		model.scale = Vector3.ONE * SIZE
		_body.add_child(model)
		add_child(_body)
		var kit := MeshKit.new(2)
		kit.rod("metal", Vector3.ZERO, Vector3(0, 0, -0.1), 0.01, Color("d8b04c"))
		for side: float in [-1.0, 1.0]:
			kit.ball("metal", 0.04, Vector3(side * 0.04, 0, -0.12), Color("d8b04c"), Vector3(1, 1, 0.3), 12)
		kit.commit(_key)
		_key.position = Vector3(0, 0.4, -0.08)
		_body.add_child(_key)
		# Shows where he is looking.
		_beam.light_color = Color(1.0, 0.45, 0.35)
		_beam.light_energy = 1.4
		_beam.spot_range = SEES + 0.4
		_beam.spot_angle = VIEW
		_beam.position = Vector3(0, 0.62, 0.12)
		_beam.rotation = Vector3(deg_to_rad(-16.0), PI, 0)
		add_child(_beam)
		_speech = _speech_label(1.0)

	func place(at: Vector3) -> void:
		global_position = at
		_target_position = at

	func _physics_process(delta: float) -> void:
		_time += delta
		if is_puppet:
			_follow_host(delta)
		elif job.phase == Job.Phase.WORK:
			_patrol(delta)
		var step := sin(walked * 30.0)
		_body.rotation.z = lerpf(_body.rotation.z, step * 0.09 if is_moving else 0.0, delta * 14.0)
		_body.position.y = absf(step) * 0.02 if is_moving else 0.0
		_key.rotation.z += delta * (3.5 if is_moving else 0.6)
		_beam.light_energy = 3.5 if _speech.text != "" and fmod(_time, 0.3) < 0.15 else 1.4

	func _patrol(delta: float) -> void:
		_rest -= delta
		if _rest < REST - 1.6:
			_speech.text = ""
		var somebody := _sees() if _rest <= 0.0 else null
		if somebody:
			_rest = REST
			_speech.text = "HALT!"
			job.play_for_all("toy_drum", global_position, 3.0)
			job.extras.add_noise(NOISE, global_position, true)
			stop()
			_wait = 2.5
			turn_toward(somebody.global_position, 1.0)
		if is_moving:
			_follow_path(delta)
			_wait = randf_range(0.8, 2.5)
		else:
			_wait -= delta
			if _wait <= 0.0:
				walk_to(random_floor_point())

	func _sees() -> Node3D:
		for somebody in job.crew.everyone():
			if somebody.is_hidden:
				continue
			var way: Vector3 = somebody.global_position - global_position
			if absf(way.y) > 1.5:
				continue
			way.y = 0.0
			if way.length() > (SEES_SNEAKING if somebody.is_sneaking else SEES) or rad_to_deg(global_basis.z.angle_to(way)) > VIEW:
				continue
			var ray := PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 0.65, somebody.global_position + Vector3.UP * 0.65)
			ray.exclude = [job.player.get_rid()]
			var hit := get_world_3d().direct_space_state.intersect_ray(ray)
			if hit.is_empty() or hit["collider"] is Grabbable:
				return somebody
		return null

	func get_sync() -> Array:
		return [global_position, rotation.y, is_moving, _speech.text]

	func apply_sync(data: Array) -> void:
		_target_position = data[0]
		_target_yaw = data[1]
		is_moving = data[2]
		_speech.text = data[3]
