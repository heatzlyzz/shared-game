class_name NightEnd
extends Movie
## The last seconds of a night: driving off together, or being caught red-handed.

const CHEER_SECONDS := 1.7
const SHUT_SECONDS := 2.2
const TURN_SECONDS := 4.2
const AWAY_SECONDS := 2.6
## The way out: meters straight on, the size of the bend, and how the truck gets going.
const STRAIGHT := 5.65
const CORNER := 5.5
const GAIN := 2.3
const TOP_SPEED := 6.5
const SCOLD_SECONDS := 1.7
const SORRY_SECONDS := 1.8
const READ_SECONDS := 4.6

var job: Job
## What MorningPaper wrote, or nothing.
var news := {}

var _crew: Array[Avatar] = []
var _truck: Truck
var _home := Transform3D.IDENTITY
## What rides along -> its place in the truck.
var _cargo := {}
## Part of the shot -> [sound, volume].
var _cues := {}
## How much of the end of a shot goes to black.
var _leave_at := 0.0


func _process(delta: float) -> void:
	super(delta)
	for burglar in _crew:
		burglar.animate(delta, 0.0)
	if job.extras.homeowner.visible:
		job.extras.homeowner.model.animate(delta, 0.0, false)


func play(caught: bool) -> void:
	_hide_players(true)
	begin()
	if caught:
		await _caught()
	else:
		await _drive_off()
	if not news.is_empty():
		await _read_paper()
	end()
	_hide_players(false)
	for burglar in _crew:
		burglar.queue_free()
	_crew.clear()


## The front page of the next morning. Skipping the movie before does not skip this.
func _read_paper() -> void:
	is_skipped = false
	_time = 0.0
	_line_left = 0.0
	var table := ColorRect.new()
	table.color = Color("1b2147")
	table.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(table)
	table.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var holder := CenterContainer.new()
	add_child(holder)
	holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	put_behind(holder)
	put_behind(table)
	var paper := Newspaper.new(Career.look, news)
	holder.add_child(paper)
	await _next_frame()
	paper.arrive()
	job.sounds.play("whoosh", -3.0)
	fade(false, 0.15)
	await wait(READ_SECONDS * 0.55)
	if not is_skipped:
		paper.apologize()
		job.sounds.play("bump_hard", -4.0)
	await wait(READ_SECONDS * 0.45)
	_black.modulate.a = 1.0
	holder.queue_free()
	table.queue_free()


func _drive_off() -> void:
	var door := job.yard.exit_point()
	var eye := door + Vector3(-3.4, 1.35, -2.6)
	var ids := Net.players.keys()
	for i in ids.size():
		var burglar := _add_burglar(ids[i], door + Vector3(-0.15 - 0.25 * (i % 2), 0, 0.3 - 0.85 * i), eye)
		burglar.gesture = "cheer" if i % 2 == 0 else "hero"
		burglar.face.mood = "happy"
	focus(6.0)
	await shoot(CHEER_SECONDS, eye, eye + Vector3(0.5, 0.0, 0.4), door + Vector3.UP * 1.05, door + Vector3.UP * 1.15, 44, 40)
	if is_skipped:
		return
	for burglar in _crew:
		burglar.hide()
	focus(0.0)
	_load_truck()
	# The door rattles down and the ramp folds up, seen from the garden path.
	var at := Yard.TRUCK_AT
	job.sounds.play("computer", -8.0)
	_cues = {0.05: ["window", -4.0], 0.5: ["put_down", 2.0], 0.93: ["door", 0.0]}
	await shoot(SHUT_SECONDS, at + Vector3(-3.0, 1.75, -6.9), at + Vector3(-2.4, 1.6, -6.3), at + Vector3(0, 1.45, -3.0), at + Vector3(0, 1.5, -3.0), 50, 47, func(part):
		_truck.shut(clampf(part * 1.12, 0.0, 1.0))
		_play_cues(part))
	if not is_skipped:
		# Out of the drive and around the corner, from beside the gate.
		job.sounds.play("truck_start", -2.0)
		_truck.light_up(true)
		await _ride(0.0, TURN_SECONDS, Vector3(-3.6, 2.3, 21.4), Vector3(-2.6, 2.5, 22.6), 56, 50)
	if not is_skipped:
		# And away, down the middle of the road.
		_leave_at = 0.45
		await _ride(TURN_SECONDS, AWAY_SECONDS, Vector3(4.6, 1.5, 24.4), Vector3(5.2, 2.2, 23.6), 48, 40)
	await _to_black()
	_unload_truck()


## Everything that goes along keeps its place in the truck.
func _load_truck() -> void:
	_truck = job.yard.truck
	_home = _truck.global_transform
	var parts: Array[Node3D] = job.yard.truck_parts.duplicate()
	for item in job.items:
		if item.global_position.distance_to(Yard.TRUCK_AT) < 3.6:
			item.freeze = true
			item.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
			parts.append(item)
	for part in parts:
		if part != _truck:
			_cargo[part] = _home.affine_inverse() * part.global_transform


func _unload_truck() -> void:
	_truck.shut(0.0)
	_truck.roll(0.0)
	_truck.light_up(false)
	_put_truck(_home)
	_cargo.clear()


func _put_truck(at: Transform3D) -> void:
	_truck.global_transform = at
	for part: Node3D in _cargo:
		if is_instance_valid(part):
			part.global_transform = at * _cargo[part]


## One shot of the drive, starting this many seconds into it. The camera keeps looking at the truck.
func _ride(start: float, seconds: float, from: Vector3, to: Vector3, fov: float, fov_to: float) -> void:
	var passed := 0.0
	while not is_skipped:
		var part := clampf(passed / seconds, 0.0, 1.0)
		var meters := _driven(start + passed)
		_put_truck(_on_road(meters))
		var bend := clampf((meters - STRAIGHT + 1.0) / 1.6, 0.0, 1.0) * clampf((STRAIGHT + CORNER * PI / 2.0 + 0.4 - meters) / 1.6, 0.0, 1.0)
		_truck.roll(meters, atan(Truck.WHEELBASE / CORNER) * smoothstep(0.0, 1.0, bend))
		var seat := _truck.to_global(Vector3(0, 1.5, 0.9))
		camera.look_at_from_position(from.lerp(to, smoothstep(0.0, 1.0, part)), seat)
		camera.fov = lerpf(fov, fov_to, part)
		if _leave_at > 0.0 and part > 1.0 - _leave_at:
			_black.modulate.a = (part - 1.0 + _leave_at) / _leave_at
		if passed >= seconds:
			return
		await _next_frame()
		passed += get_process_delta_time()


## Picks up speed gently, then keeps going.
static func _driven(seconds: float) -> float:
	var ramp := TOP_SPEED / GAIN
	return 0.5 * GAIN * seconds * seconds if seconds < ramp else 0.5 * GAIN * ramp * ramp + TOP_SPEED * (seconds - ramp)


## Where the truck is after this many meters: down the drive, a quarter circle to the left, then along the road.
static func _on_road(meters: float) -> Transform3D:
	var axle := Yard.TRUCK_AT + Vector3(0, 0, Truck.BACK_AXLE)
	var yaw := 0.0
	if meters < STRAIGHT:
		axle.z += meters
	else:
		var turned := minf((meters - STRAIGHT) / CORNER, PI / 2.0)
		yaw = turned
		axle += Vector3(CORNER * (1.0 - cos(turned)), 0, STRAIGHT + CORNER * sin(turned))
		axle.x += maxf(0.0, meters - STRAIGHT - CORNER * PI / 2.0)
	# It sways a little on its old springs, and leans out of the bend.
	var lean := 0.03 * sin(clampf(yaw / (PI / 2.0), 0.0, 1.0) * PI)
	var basis := Basis(Vector3.UP, yaw) * Basis(Vector3.BACK, lean + 0.006 * sin(meters * 1.7)) * Basis(Vector3.RIGHT, 0.007 * sin(meters * 2.3) - 0.012 * exp(-meters))
	return Transform3D(basis, axle + Vector3.UP * (0.012 + 0.012 * sin(meters * 2.9))) * Transform3D(Basis.IDENTITY, Vector3(0, 0, -Truck.BACK_AXLE))


func _to_black() -> void:
	if not is_skipped:
		_black.modulate.a = 1.0
		await get_tree().process_frame


func _play_cues(part: float) -> void:
	for at: float in _cues.keys():
		if part >= at:
			job.sounds.play(_cues[at][0], _cues[at][1])
			_cues.erase(at)


func _caught() -> void:
	var grandpa := job.extras.homeowner
	var who := _culprit()
	var at := who.global_position
	var id: int = who.id if who is RemotePlayer else Net.my_id()
	var from_grandpa := at - grandpa.global_position
	from_grandpa.y = 0.0
	var way := from_grandpa.normalized() if grandpa.visible and from_grandpa.length() > 0.2 else -who.global_basis.z
	var burglar := _add_burglar(id, at, at - way)
	burglar.gesture = "hands_up"
	burglar.face.mood = "scared"
	if grandpa.visible:
		grandpa.scold(at)
		var face := grandpa.global_position + Vector3.UP * 1.42
		burglar.hide()
		job.sounds.play("mumble", -2.0)
		say("%s: Put that... back?!" % grandpa.info["grandpa"], SCOLD_SECONDS, UiLook.SKY)
		var side := _clear_side(face, way, 1.7)
		await shoot(SCOLD_SECONDS, face + side + Vector3.UP * 0.05, face + side * 0.74, face, face + Vector3.UP * 0.02, 46, 40)
		grandpa.hide()
		burglar.show()
	if is_skipped:
		return
	var lamp := SpotLight3D.new()
	lamp.light_color = Color(1, 0.9, 0.65)
	lamp.light_energy = 4.0
	lamp.spot_angle = 32.0
	camera.add_child(lamp)
	job.sounds.play("alert", -3.0)
	say("We were just... tidying up!", SORRY_SECONDS, UiLook.SUN)
	var head := at + Vector3.UP * 1.25
	var front := _clear_side(head, way * -1.0, 2.2)
	await shoot(SORRY_SECONDS, head + front + Vector3.UP * 0.15, head + front * 0.82 + Vector3.UP * 0.12, head, head + Vector3.UP * 0.05, 50, 46)
	lamp.queue_free()


## Whoever grandpa was looking at. Guests only know who stands closest.
func _culprit() -> Node3D:
	var grandpa := job.extras.homeowner
	if is_instance_valid(grandpa.watched):
		return grandpa.watched
	var best: Node3D = job.player
	for somebody: Node3D in job.crew.everyone():
		if grandpa.visible and somebody.global_position.distance_to(grandpa.global_position) < best.global_position.distance_to(grandpa.global_position):
			best = somebody
	return best


func _add_burglar(id: int, at: Vector3, looks_at: Vector3) -> Avatar:
	var burglar := Avatar.new()
	burglar.set_look(Net.players[id]["look"] if Net.players.has(id) else Career.look)
	job.add_child(burglar)
	burglar.global_position = at
	burglar.rotation.y = atan2(looks_at.x - at.x, looks_at.z - at.z)
	burglar.face.target = looks_at if looks_at.y > 0.5 else Vector3.INF
	_crew.append(burglar)
	return burglar


## Where the camera can stand to see a face: as straight in front as possible, with no wall or door post in the way.
func _clear_side(from: Vector3, way: Vector3, most: float) -> Vector3:
	var best := way * 0.6
	var farthest := 0.0
	for turn: float in [0.0, 25.0, -25.0, 50.0, -50.0, 75.0, -75.0]:
		var side := way.rotated(Vector3.UP, deg_to_rad(turn))
		var free := _free_way(from, side, most)
		if free > farthest + 0.35:
			farthest = free
			best = side * free
	return best


## How far the camera can back away before it meets a wall. A ball, because the picture is wider than a line.
func _free_way(from: Vector3, way: Vector3, most: float) -> float:
	var query := PhysicsShapeQueryParameters3D.new()
	var ball := SphereShape3D.new()
	ball.radius = 0.24
	query.shape = ball
	query.transform.origin = from
	query.motion = way * most
	query.collision_mask = 1
	query.exclude = [job.player.get_rid()]
	return maxf(0.6, most * job.get_world_3d().direct_space_state.cast_motion(query)[0])


func _hide_players(is_hidden: bool) -> void:
	for somebody: Node3D in job.crew.everyone():
		somebody.visible = not is_hidden
