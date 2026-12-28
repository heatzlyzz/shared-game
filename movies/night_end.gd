class_name NightEnd
extends Movie
## The last seconds of a night: driving off together, or being caught red-handed.

const CHEER_SECONDS := 1.7
const DRIVE_SECONDS := 2.5
const SCOLD_SECONDS := 1.7
const SORRY_SECONDS := 1.8

var job: Job

var _crew: Array[Avatar] = []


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
	end()
	_hide_players(false)
	for burglar in _crew:
		burglar.queue_free()
	_crew.clear()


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
	job.sounds.play("truck_start", -3.0)
	var parts := job.yard.truck_parts.duplicate()
	for item in job.items:
		if item.global_position.distance_to(Yard.TRUCK_AT) < 3.6:
			item.freeze = true
			item.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
			parts.append(item)
	var homes := parts.map(func(part): return part.global_position)
	var roll := func(part: float):
		var way := 11.0 * pow(part, 2.0)
		for i in parts.size():
			parts[i].global_position = homes[i] + Vector3(0, 0.025 * absf(sin(way * 3.0)), way)
	var truck := Yard.TRUCK_AT
	await shoot(DRIVE_SECONDS, truck + Vector3(-4.7, 1.3, -3.1), truck + Vector3(-4.2, 1.9, -2.9), truck + Vector3(-0.2, 1.4, 1.2), truck + Vector3(0, 1.5, 7.0), 66, 46, roll)


func _caught() -> void:
	var grandpa := job.extras.homeowner
	var who := _culprit()
	var at := Vector3(who.global_position.x, 0.0, who.global_position.z)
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
		await shoot(SCOLD_SECONDS, face + way * 1.7 + Vector3.UP * 0.05, face + way * 1.25, face, face + Vector3.UP * 0.02, 46, 40)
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
	var reach := _free_way(head, way * -1.0, 2.2)
	await shoot(SORRY_SECONDS, head - way * reach + Vector3.UP * 0.15, head - way * maxf(0.9, reach - 0.4) + Vector3.UP * 0.12, head, head + Vector3.UP * 0.05, 50, 46)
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


## How far the camera can back away before it meets a wall.
func _free_way(from: Vector3, way: Vector3, most: float) -> float:
	var query := PhysicsRayQueryParameters3D.create(from, from + way * most)
	query.exclude = [job.player.get_rid()]
	var hit := job.get_world_3d().direct_space_state.intersect_ray(query)
	return most if hit.is_empty() else maxf(0.9, from.distance_to(hit["position"]) - 0.2)


func _hide_players(is_hidden: bool) -> void:
	for somebody: Node3D in job.crew.everyone():
		somebody.visible = not is_hidden
