class_name Balloons
extends Node3D
## Left over from yesterday's birthday. Sneak and they bob out of the way. Run into one, and BANG.
## The host moves them and decides which ones burst.

const PER_ROOM := 4
const MOST := 26
const SIZE := 0.17
const TOUCH := 0.44
## Meters per second. Slower than this only pushes them.
const POP_SPEED := 2.0
const LOUD := 15.0
## Seconds between two squeaks of rubber.
const RUB_REST := 0.9
const SYNCS_PER_SECOND := 8.0
const COLORS: Array[Color] = [Color("ff5d5d"), Color("ffc640"), Color("4fcf95"), Color("5fb4ff"), Color("ff8fc4"), Color("b07bff")]

var job: Job
var balloons: Array[Node3D] = []
var popped := 0

var _moves: Array[Vector3] = []
var _goals := PackedVector3Array()
var _before := {}
var _time := 0.0
var _sync_timer := 0.0
var _rub_rest := 0.0


## Same places on every computer.
func begin(night_seed: int) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = hash([night_seed, "balloons"])
	var ball := SphereMesh.new()
	ball.radius = SIZE
	ball.height = SIZE * 2.35
	ball.radial_segments = 20
	ball.rings = 12
	var knot := CylinderMesh.new()
	knot.top_radius = 0.0
	knot.bottom_radius = 0.028
	knot.height = 0.045
	knot.radial_segments = 8
	var string := CylinderMesh.new()
	string.top_radius = 0.0025
	string.bottom_radius = 0.0025
	string.height = 0.34
	string.radial_segments = 4
	for room: Node3D in job.house.get_node("Rooms").get_children():
		var size: Vector2 = room.get_node("Shell").size
		for i in PER_ROOM:
			if balloons.size() >= MOST:
				return
			var at := room.global_position + Vector3(random.randf_range(-0.36, 0.36) * size.x, 0.0, random.randf_range(-0.36, 0.36) * size.y)
			var color := COLORS[random.randi() % COLORS.size()]
			var turn := random.randf() * TAU
			at.y += random.randf_range(0.35, 0.8)
			if not _is_free(at):
				continue
			var balloon := Node3D.new()
			for part: Array in [[ball, 0.0, _rubber(color)], [knot, -SIZE * 1.23, _rubber(color)], [string, -SIZE * 1.23 - 0.18, _rubber(Color("efe6d0"))]]:
				var mesh := MeshInstance3D.new()
				mesh.mesh = part[0]
				mesh.position.y = part[1]
				mesh.material_override = part[2]
				balloon.add_child(mesh)
			add_child(balloon)
			balloon.global_position = at
			balloon.rotation.y = turn
			balloons.append(balloon)
			_moves.append(Vector3.ZERO)
			_goals.append(at)


func _rubber(color: Color) -> StandardMaterial3D:
	var look := StandardMaterial3D.new()
	look.albedo_color = color
	look.roughness = 0.22
	look.rim_enabled = true
	look.rim = 0.5
	return look


func _is_free(at: Vector3) -> bool:
	var query := PhysicsShapeQueryParameters3D.new()
	var shape := SphereShape3D.new()
	shape.radius = SIZE + 0.05
	query.shape = shape
	query.transform.origin = at
	return get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty()


func _physics_process(delta: float) -> void:
	_time += delta
	if job.phase != Job.Phase.WORK:
		return
	if not Net.is_host():
		for i in balloons.size():
			if balloons[i].visible:
				balloons[i].global_position = balloons[i].global_position.lerp(_goals[i], minf(1.0, delta * 9.0))
		return
	_rub_rest -= delta
	for somebody: Node3D in job.crew.everyone():
		var at := somebody.global_position
		var speed: float = Vector2(at.x, at.z).distance_to(Vector2(_before.get(somebody, at).x, _before.get(somebody, at).z)) / delta
		_before[somebody] = at
		if somebody.is_hidden or speed > 12.0:
			continue
		for i in balloons.size():
			_meet(i, at, speed, somebody.is_sneaking)
	for i in balloons.size():
		if balloons[i].visible:
			_drift(i, delta)
	_sync_timer -= delta
	if Net.is_online and _sync_timer <= 0.0:
		_sync_timer = 1.0 / SYNCS_PER_SECOND
		for i in balloons.size():
			_goals[i] = balloons[i].global_position
		_receive.rpc(_goals)


func _meet(index: int, at: Vector3, speed: float, is_sneaking: bool) -> void:
	var balloon := balloons[index]
	if not balloon.visible or balloon.global_position.y < at.y or balloon.global_position.y > at.y + 1.9:
		return
	var way := balloon.global_position - at
	way.y = 0.0
	if way.length() > TOUCH:
		return
	if speed > POP_SPEED and not is_sneaking:
		job.play_for_all("pop", balloon.global_position, 3.0)
		job.extras.add_noise(LOUD, balloon.global_position)
		_pop.rpc(index)
		return
	if _rub_rest <= 0.0 and speed > 0.2:
		_rub_rest = RUB_REST
		job.play_for_all("balloon_rub", balloon.global_position, -4.0)
	_moves[index] += (way.normalized() if way.length() > 0.02 else Vector3.RIGHT) * 0.12 + Vector3.UP * 0.02


## Slow and floaty, and off the walls.
func _drift(index: int, delta: float) -> void:
	var balloon := balloons[index]
	var move := _moves[index]
	var floor_y := HousePlan.UPSTAIRS * HousePlan.story_at(balloon.global_position.y)
	var height := floor_y + 0.52 + 0.1 * sin(_time * 0.7 + index * 1.9) + 0.16 * float(index % 3)
	move.y += (height - balloon.global_position.y) * 1.4 * delta
	move = move.limit_length(1.3) * exp(-0.9 * delta)
	if move.length() > 0.02:
		var ray := PhysicsRayQueryParameters3D.create(balloon.global_position, balloon.global_position + move.normalized() * (SIZE + 0.04 + move.length() * delta))
		ray.exclude = [job.player.get_rid()]
		var hit := get_world_3d().direct_space_state.intersect_ray(ray)
		if not hit.is_empty():
			move = move.bounce(hit["normal"]) * 0.6 if hit["normal"] != Vector3.ZERO else -move
	_moves[index] = move
	balloon.global_position += move * delta
	balloon.rotation = Vector3(move.z * 0.35, balloon.rotation.y + delta * 0.2, -move.x * 0.35)


@rpc("authority", "call_remote", "unreliable_ordered")
func _receive(places: PackedVector3Array) -> void:
	if places.size() == balloons.size():
		_goals = places


@rpc("authority", "call_local", "reliable")
func _pop(index: int) -> void:
	if index >= balloons.size() or not balloons[index].visible:
		return
	popped += 1
	balloons[index].hide()
	var bits := CPUParticles3D.new()
	var scrap := QuadMesh.new()
	scrap.size = Vector2(0.05, 0.035)
	var look := StandardMaterial3D.new()
	look.vertex_color_use_as_albedo = true
	look.cull_mode = BaseMaterial3D.CULL_DISABLED
	scrap.material = look
	bits.mesh = scrap
	bits.amount = 26
	bits.lifetime = 1.3
	bits.one_shot = true
	bits.explosiveness = 1.0
	bits.direction = Vector3.UP
	bits.spread = 180.0
	bits.initial_velocity_min = 1.0
	bits.initial_velocity_max = 2.8
	bits.gravity = Vector3(0, -3.0, 0)
	bits.damping_min = 1.0
	bits.damping_max = 2.0
	bits.angle_max = 360.0
	bits.angular_velocity_max = 500.0
	bits.particle_flag_rotate_y = true
	bits.color = COLORS[index % COLORS.size()]
	bits.finished.connect(bits.queue_free)
	add_child(bits)
	bits.global_position = balloons[index].global_position
	bits.emitting = true
