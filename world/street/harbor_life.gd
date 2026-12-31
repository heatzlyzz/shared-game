extends "res://world/street/street_life.gd"
## What rocks, flies and blinks in Soggy Bottom: three odd homes, boats, a bell buoy, a lighthouse that leans,
## and a gull that borrows the captain's hair.

const Harbor := preload("res://world/street/harbor_decor.gd")
const MeshKit := preload("res://world/lib/mesh_kit.gd")
const SEA := Harbor.SEA
## Model -> where it lies, its turn, where one stands before its door, and how much it rocks.
const HOMES := {
	"houseboat": [Vector3(-10.35, 0, -3.0), PI / 2.0, Vector3(-6.6, 0, -3.0), 1.0],
	"fishhouse": [Vector3(0, 0, -18.0), 0.0, Vector3(0, 0, -13.0), 0.0],
	"submarine": [Vector3(11.6, 0, -3.0), -PI / 2.0, Vector3(7.4, 0, -3.0), 0.0],
}
## Boats: model, place on the water, turn, how much each rocks.
const BOATS := [["trawler", Vector3(-20.5, 0, -9.0), 0.5, 1.0], ["rowboat", Vector3(-13.4, 0, 5.6), 1.9, 1.7], ["rowboat", Vector3(4.6, 0, 5.4), -1.3, 1.6], ["sunk_boat", Vector3(5.2, 0, 1.2), 0.7, 0.35], ["trawler", Vector3(23.0, 0, -15.0), 2.5, 1.0], ["buoy", Vector3(-6.0, 0, -22.5), 0.0, 2.6], ["buoy", Vector3(15.5, 0, -21.0), 1.0, 2.6], ["rowboat", Vector3(-26.0, 0, 2.0), 0.3, 1.5]]
const LIGHT := Vector3(-24.0, -1.0, -52.0)
const CAPTAIN := Vector3(-5.6, 0, 12.2)
const HEAD := Vector3(0, 3.02, 0.02)
const PERCH := Vector3(1.75, 4.12, 9.15)
## The thief's round: seconds at which it takes off, lands, and so on.
const THEFT := 34.0

var _boats: Array = []
var _gull := Node3D.new()
var _wings: Array[Node3D] = []
var _toupee: Node3D
var _circling: Array[Node3D] = []
var _fish: Node3D
var _light := Node3D.new()


func _ready() -> void:
	name = "HarborLife"
	_set = get_parent()
	_random.seed = 12
	for model: String in HOMES:
		var home: Array = HOMES[model]
		var node := _set.piece(model, home[0], home[1])
		if home[3] > 0.0:
			_boats.append([node, home[0], home[1], 0.35, 0.4])
		if _set.order().has(model):
			_set.doors[model] = home[2]
		_warm(home[2] + Vector3.UP * 2.3, 1.7, 6.5)
		if not _set.order().has(model):
			_gone_fishing(home[2])
	_set.piece("dry_dock", HOMES["submarine"][0], HOMES["submarine"][1])
	for boat: Array in BOATS:
		var node := _set.piece(boat[0], boat[1] + Vector3.UP * SEA, boat[2])
		_boats.append([node, boat[1] + Vector3.UP * SEA, boat[2], boat[3], _random.randf() * 9.0])
	_add_light()
	_add_gulls()
	_fish = _set.piece("jump_fish", Vector3.DOWN * 5.0, 0.0)
	_add_mist()


func _process(delta: float) -> void:
	_time += delta
	for boat: Array in _boats:
		var node: Node3D = boat[0]
		var t: float = _time + boat[4]
		var much: float = boat[3]
		node.position = boat[1] + Vector3.UP * (0.07 * much * sin(t * 0.9) + 0.02 * much * sin(t * 2.1))
		node.rotation = Vector3(0.022 * much * sin(t * 0.8 + 1.0), boat[2] + 0.012 * much * sin(t * 0.3), 0.03 * much * sin(t * 1.05))
	_set.lighthouse_beam.global_position = _light.global_position
	_steal(delta)
	for i in _circling.size():
		var turned := _time * (0.32 + 0.06 * i) + i * 2.1
		var wide := 9.0 + 4.0 * i
		var gull := _circling[i]
		gull.position = Vector3(cos(turned) * wide - 3.0, 9.5 + 1.7 * i + sin(_time * 0.7 + i), sin(turned) * wide * 0.8 - 8.0)
		gull.rotation = Vector3(0, -turned + PI, -0.35)
		_flap(gull, 0.18 + 0.3 * maxf(0.0, sin(_time * 0.9 + i * 2.0)), 9.0)
	_jump()


## Nobody home: a board on a post beside the door, and nothing to break into.
func _gone_fishing(door: Vector3) -> void:
	var board := Node3D.new()
	board.position = door + Vector3(1.25, 0, -0.1)
	board.rotation = Vector3(0, -0.2, 0.04)
	add_child(board)
	var kit := MeshKit.new(3)
	kit.box("wood", Vector3(0.1, 1.5, 0.1), Vector3(0, 0.75, 0), Color("8a5f3c"), 0.02)
	kit.box("wood", Vector3(1.06, 0.62, 0.06), Vector3(0, 1.42, 0.05), Color("a8703f"), 0.03)
	kit.box("paint", Vector3(0.96, 0.52, 0.02), Vector3(0, 1.42, 0.085), Color("f4ead2"), 0.02)
	kit.rod("wood", Vector3(0.42, 0.0, 0.12), Vector3(0.62, 2.1, -0.05), 0.018, Color("c98f58"), 8, 0.008) # his spare rod
	kit.rod("fabric", Vector3(0.62, 2.1, -0.05), Vector3(0.68, 0.95, 0.1), 0.004, Color("f4ead2"), 4)
	kit.ball("paint", 0.045, Vector3(0.68, 0.93, 0.1), Color("c94f3f"), Vector3.ONE, 10)
	kit.commit(board)
	var words := Label3D.new()
	words.text = "GONE FISHING\nback: never, maybe"
	words.font_size = 64
	words.pixel_size = 0.0017
	words.outline_size = 0
	words.modulate = Color("23425c")
	words.position = Vector3(0, 1.42, 0.1)
	board.add_child(words)


## For the movie: the gull takes off right now.
func start_theft() -> void:
	_time = THEFT * 4.0 - 24.0 + 6.3


func _warm(at: Vector3, energy: float, far: float) -> void:
	_set.lamp_at(at, energy, far)


func _add_light() -> void:
	StreetSet.keep_cheap(_set.piece("leaning_light", LIGHT, 0.25, 1.25))
	_light.position = LIGHT + Basis(Vector3.UP, 0.25) * Vector3(4.33, 16.2, 0) * 1.25
	add_child(_light)
	var beam := _set.lighthouse_beam
	beam.light_color = Color(1, 0.9, 0.66)
	beam.light_energy = 14.0
	beam.light_volumetric_fog_energy = 12.0
	beam.spot_range = 75.0
	beam.spot_angle = 7.0
	beam.rotation.x = -0.1
	_set.add_child(beam)


func _make_gull(size: float) -> Node3D:
	var gull := Node3D.new()
	add_child(gull)
	var body := _set.piece("gull_body", Vector3.ZERO, 0.0)
	body.reparent(gull)
	for side: float in [1.0, -1.0]:
		var wing := _set.piece("gull_wing", Vector3.ZERO, 0.0)
		wing.reparent(gull)
		wing.position = Vector3(0.07 * side, 0.2, 0)
		wing.set_meta("side", side)
		wing.name = "Wing" + ("L" if side > 0.0 else "R")
		if side < 0.0:
			wing.scale.x = -1.0
	gull.scale = Vector3.ONE * size
	return gull


func _add_gulls() -> void:
	_gull = _make_gull(1.35)
	_toupee = _set.piece("toupee", CAPTAIN + HEAD, 0.0)
	for i in 3:
		_circling.append(_make_gull(1.1))
	for at: Vector3 in [Vector3(-2.75, 4.3, 9.15), Vector3(12.0, 4.5, 10.6), Vector3(-9.4, 2.02, 11.35), Vector3(2.62, 0.62, -9.9)]:
		_set.piece("gull_sit", at, _random.randf() * TAU, 1.25)


func _flap(gull: Node3D, much: float, speed: float) -> void:
	for side: String in ["WingL", "WingR"]:
		var wing: Node3D = gull.get_node(side)
		wing.rotation.z = float(wing.get_meta("side")) * (sin(_time * speed) * much * 2.2 + 0.12)


## Sits on the arch, looks innocent, takes the hair, wears it for a while, and brings it back.
func _steal(delta: float) -> void:
	var now := fmod(_time + 24.0, THEFT)
	var top := CAPTAIN + Basis(Vector3.UP, deg_to_rad(20.0)) * HEAD
	var from := PERCH
	var to := PERCH
	var part := 0.0
	var is_flying := false
	var has_hair := now > 9.0 and now < 26.0
	if now < 6.0: # innocent
		pass
	elif now < 8.4:
		from = PERCH; to = top + Vector3.UP * 0.12; part = (now - 6.0) / 2.4; is_flying = true
	elif now < 9.0:
		from = top + Vector3.UP * 0.12; to = from; is_flying = true
	elif now < 12.6:
		from = top + Vector3.UP * 0.12; to = PERCH; part = (now - 9.0) / 3.6; is_flying = true
	elif now < 23.0: # vain
		pass
	elif now < 26.0:
		from = PERCH; to = top + Vector3.UP * 0.12; part = (now - 23.0) / 3.0; is_flying = true
	elif now < 29.0:
		from = top + Vector3.UP * 0.12; to = PERCH; part = (now - 26.0) / 3.0; is_flying = true
	var before := _gull.position
	var smooth := smoothstep(0.0, 1.0, part)
	var round_ := Vector3(0, 1.5, -2.8) * 4.0 * smooth * (1.0 - smooth) if now > 9.0 and now < 12.6 else Vector3(0, 0.9, 0) * 4.0 * smooth * (1.0 - smooth)
	_gull.position = from.lerp(to, smooth) + round_
	if is_flying:
		var way := _gull.position - before
		if Vector2(way.x, way.z).length() > 0.002:
			_gull.rotation.y = lerp_angle(_gull.rotation.y, atan2(way.x, way.z), minf(1.0, delta * 9.0))
		_flap(_gull, 0.42, 15.0)
	else:
		# Turns to admire itself from both sides.
		var look := 0.9 * sin(now * 1.3) if has_hair else 0.35 * signf(sin(now * 1.9))
		_gull.rotation.y = lerp_angle(_gull.rotation.y, look, minf(1.0, delta * 5.0))
		for side: String in ["WingL", "WingR"]:
			_gull.get_node(side).rotation.z = lerpf(_gull.get_node(side).rotation.z, -1.25 * float(_gull.get_node(side).get_meta("side")), minf(1.0, delta * 8.0))
	if has_hair:
		var worn := now > 12.6 and now < 23.0
		_toupee.position = _gull.position + _gull.basis * (Vector3(0, 0.36, 0.17) if worn else Vector3(0, -0.12, 0.1))
		_toupee.rotation = Vector3(0, _gull.rotation.y, 0.12 * sin(_time * 6.0))
		_toupee.scale = Vector3.ONE * (0.62 if worn else 0.9)
	else:
		_toupee.position = top
		_toupee.rotation = Vector3(0, deg_to_rad(20.0), 0)
		_toupee.scale = Vector3.ONE


## A fish has a look at the town every few seconds.
func _jump() -> void:
	var turn := floorf(_time / 6.5)
	var part := fmod(_time, 6.5) / 1.1
	_fish.visible = part < 1.0
	if part >= 1.0:
		return
	var way := turn * 2.4
	var at: Vector3 = [Vector3(5.6, 0, 7.2), Vector3(-5.0, 0, 2.6), Vector3(-10.5, 0, 6.0), Vector3(-5.2, 0, -7.5)][int(turn) % 4]
	_fish.position = at + Vector3(cos(way), 0, -sin(way)) * (part - 0.5) * 1.7 + Vector3.UP * (SEA - 0.4 + 6.2 * part * (1.0 - part))
	_fish.rotation = Vector3(0, way, lerpf(1.1, -1.1, part))


## Low banks of mist that drift over the water.
func _add_mist() -> void:
	var node := GPUParticles3D.new()
	node.amount = 16
	node.lifetime = 22.0
	node.preprocess = 22.0
	node.visibility_aabb = AABB(Vector3(-60, -4, -50), Vector3(120, 12, 80))
	var flight := ParticleProcessMaterial.new()
	flight.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	flight.emission_box_extents = Vector3(34, 0.3, 14)
	flight.direction = Vector3(1, 0, 0)
	flight.spread = 8.0
	flight.initial_velocity_min = 0.25
	flight.initial_velocity_max = 0.6
	flight.gravity = Vector3.ZERO
	flight.scale_min = 0.7
	flight.scale_max = 1.5
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, 0.3, 0.7, 1.0])
	fade.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 1), Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
	flight.color_ramp = GradientTexture1D.new()
	flight.color_ramp.gradient = fade
	node.process_material = flight
	var puff := QuadMesh.new()
	puff.size = Vector2(15.0, 2.6)
	var soft := GradientTexture2D.new()
	soft.fill = GradientTexture2D.FILL_RADIAL
	soft.fill_from = Vector2(0.5, 0.5)
	soft.fill_to = Vector2(0.5, 0.0)
	soft.gradient = Gradient.new()
	soft.gradient.colors = PackedColorArray([Color(1, 1, 1, 0.9), Color(1, 1, 1, 0)])
	var paint := StandardMaterial3D.new()
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	paint.albedo_color = Color(0.45, 0.56, 0.8, 0.13)
	paint.albedo_texture = soft
	paint.vertex_color_use_as_albedo = true
	paint.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	paint.proximity_fade_enabled = true
	paint.proximity_fade_distance = 1.5
	puff.material = paint
	node.draw_pass_1 = puff
	node.position = Vector3(0, SEA + 0.8, -24.0)
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
