class_name MoonLamps
extends Quirk
## Galileo built lamps that notice movement, so that he never trips over his telescopes at night. Walk past a paper
## moon and it lights the whole room. Sneak and it stays dark.

const COUNT := 7
const NOTICES := 2.3
const LIT_SECONDS := 6.0
const NOISE := 7.0
const ENERGY := 3.2
const MOON := Color(1.0, 0.93, 0.72)

var lamps: Array[Dictionary] = []
var _last := {}


func begin(_skip: Array[RID]) -> void:
	var lights: Array[Light3D] = []
	for room: Node3D in job.house.get_node("Rooms").get_children():
		var size: Vector2 = room.get_node("Shell").size
		var spots := [Vector2.ZERO] if lamps.size() >= COUNT or size.length() < 7.0 else [Vector2(-0.22, 0.2), Vector2(0.22, -0.2)]
		for spot: Vector2 in spots:
			# Nothing hangs in the hole for the stairs.
			var below := room.global_position + Vector3(spot.x * size.x, 0.0, spot.y * size.y)
			if not tools.has_floor(below, 0.35):
				spot.x = 0.25 if spot.x <= 0.0 else -0.25
			var at := room.global_position + Vector3(spot.x * size.x, 2.32, spot.y * size.y)
			lights.append(_add_lamp(at))
	tools.add_lights(lights)


func _add_lamp(at: Vector3) -> OmniLight3D:
	var ball := MeshInstance3D.new()
	ball.mesh = SphereMesh.new()
	ball.mesh.radius = 0.17
	ball.mesh.height = 0.34
	var paper := StandardMaterial3D.new()
	paper.albedo_color = Color("d9d3c0")
	paper.emission_enabled = true
	paper.emission = MOON
	paper.emission_energy_multiplier = 0.12
	ball.material_override = paper
	ball.position = at
	ball.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(ball)
	var cord := MeshInstance3D.new()
	cord.mesh = CylinderMesh.new()
	cord.mesh.top_radius = 0.008
	cord.mesh.bottom_radius = 0.008
	cord.mesh.height = 0.6
	cord.position.y = 0.45
	ball.add_child(cord)
	var light := OmniLight3D.new()
	light.light_color = MOON
	light.light_energy = ENERGY
	light.omni_range = 5.5
	light.shadow_enabled = true
	light.position.y = -0.25
	light.visible = false
	ball.add_child(light)
	lamps.append({"ball": ball, "light": light, "paper": paper, "left": 0.0})
	return light


func _physics_process(delta: float) -> void:
	for i in lamps.size():
		var lamp := lamps[i]
		if lamp["left"] > 0.0:
			lamp["left"] -= delta
			if lamp["left"] <= 0.0:
				_show(lamp, false)
	if job.phase != Job.Phase.WORK or not Net.is_host():
		return
	for somebody in job.crew.everyone():
		if somebody.is_sneaking or somebody.is_hidden or not _is_walking(somebody):
			continue
		for i in lamps.size():
			var way: Vector3 = somebody.global_position - lamps[i]["ball"].global_position
			if way.y > -2.6 and way.y < 0.0 and Vector2(way.x, way.z).length() < NOTICES and lamps[i]["left"] < LIT_SECONDS - 1.0 and _is_same_room(somebody, lamps[i]):
				var is_new: bool = lamps[i]["left"] <= 0.0
				_light_up.rpc(i)
				if is_new:
					job.play_for_all("switch", lamps[i]["ball"].global_position, 2.0)
					job.extras.add_noise(NOISE, lamps[i]["ball"].global_position, true)


func _is_walking(somebody: Node3D) -> bool:
	var key := somebody.get_instance_id()
	var before: Vector3 = _last.get(key, somebody.global_position)
	_last[key] = somebody.global_position
	return before.distance_to(somebody.global_position) > 0.02


func _is_same_room(somebody: Node3D, lamp: Dictionary) -> bool:
	var ray := PhysicsRayQueryParameters3D.create(lamp["ball"].global_position, somebody.global_position + Vector3.UP * 1.3)
	ray.exclude = [job.player.get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(ray)
	return hit.is_empty() or hit["collider"] is Grabbable


@rpc("authority", "call_local", "reliable")
func _light_up(index: int) -> void:
	if index < lamps.size():
		if lamps[index]["left"] <= 0.0:
			_show(lamps[index], true)
		lamps[index]["left"] = LIT_SECONDS


func _show(lamp: Dictionary, is_on: bool) -> void:
	lamp["light"].visible = is_on
	lamp["paper"].emission_energy_multiplier = 1.6 if is_on else 0.12
