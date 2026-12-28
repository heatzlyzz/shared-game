extends Node3D
## Everything that moves by itself: water, geese, a raccoon, moths, fireflies, leaves, smoke, shadows behind curtains.

const Decor := preload("res://world/street/street_decor.gd")
const DRIFT := preload("res://world/street/drift.gdshader")
const GOOSE_LAWN := TAU / 6.0 * 4.0
const STARE := 7.0
## Windows where a grandpa may pass: house, right of the door, height, size, how far in front of the house's middle.
const SHADOWS := [["cottage", -2.75, 1.65, Vector2(1.35, 1.25), 3.2], ["townhouse", 2.2, 6.3, Vector2(0.95, 1.15), 3.1], ["manor", -2.2, 4.45, Vector2(0.95, 1.4), 3.3], ["lighthouse", 2.1, 1.65, Vector2(1.0, 1.1), 2.8], ["mansion", 0.0, 4.75, Vector2(1.3, 1.7), 4.5]]

var _set: StreetSet
var _geese: Array[Dictionary] = []
var _raccoon: Node3D
var _cat: Node3D
var _sleeper: Node3D
var _bin: Vector3
var _time := 0.0
var _random := RandomNumberGenerator.new()


func _ready() -> void:
	_set = get_parent()
	_random.seed = 5
	_add_water()
	for i in 4:
		var goose := _set.piece("goose_awake", Decor.spot(GOOSE_LAWN, -5.2 - i * 0.5, 13.8 + i * 0.4), 0.0, _random.randf_range(0.85, 1.0))
		_geese.append({"node": goose, "goal": goose.position, "wait": i * 1.3, "step": 0.0})
	_sleeper = _set.piece("goose_asleep", Vector3(-3.3, 0, -3.1), 2.0)
	var on_bench := TAU / 6.0 * 1.5 - 0.05
	_cat = _set.piece("cat", Vector3(sin(on_bench), 0, cos(on_bench)) * 13.22 + Vector3(-0.35, 0.49, 0.2), on_bench + PI + 0.4)
	var beside := TAU * 0.758
	_bin = Vector3(sin(beside), 0, cos(beside)) * 13.3
	_raccoon = _set.piece("raccoon", _bin, beside + PI)
	_add_flyers()
	_add_smoke()
	_add_shadows()


func _process(delta: float) -> void:
	_time += delta
	_cat.scale = Vector3.ONE * Vector3(1.0, 1.0 + 0.035 * sin(_time * 1.9), 1.0)
	_sleeper.scale = Vector3(1.0, 1.0 + 0.03 * sin(_time * 1.5), 1.0)
	var camera := get_viewport().get_camera_3d()
	var eye := camera.global_position if camera else Vector3.UP * 100.0
	for goose in _geese:
		_walk(goose, eye, delta)
	# It looks out for a while, unless somebody comes too close.
	var wants_up := fmod(_time, 14.0) > 5.0 and eye.distance_to(_bin) > 3.2
	var height := move_toward(_raccoon.position.y, 0.86 if wants_up else 0.42, delta * (0.5 if wants_up else 2.5))
	_raccoon.position.y = height
	if height > 0.6:
		_raccoon.rotation.y += sin(_time * 0.8) * 0.25 * delta


## Geese waddle about their lawn, and stop to stare at anyone near.
func _walk(goose: Dictionary, eye: Vector3, delta: float) -> void:
	var node: Node3D = goose["node"]
	var to_eye := eye - node.global_position
	to_eye.y = 0.0
	if to_eye.length() < STARE:
		node.rotation.y = lerp_angle(node.rotation.y, atan2(to_eye.x, to_eye.z), minf(delta * 5.0, 1.0))
		node.rotation.z = move_toward(node.rotation.z, 0.0, delta)
		return
	var way: Vector3 = goose["goal"] - node.position
	if way.length() < 0.1:
		goose["wait"] -= delta
		node.rotation.x = 0.35 * maxf(0.0, sin(goose["wait"] * 2.2)) # nibbles grass
		if goose["wait"] < 0.0:
			goose["wait"] = _random.randf_range(2.0, 7.0)
			goose["goal"] = Decor.spot(GOOSE_LAWN, _random.randf_range(-7.4, -4.9), _random.randf_range(13.5, 14.9))
		return
	goose["step"] += delta * 9.0
	node.rotation = Vector3(0, lerp_angle(node.rotation.y, atan2(way.x, way.z), minf(delta * 3.0, 1.0)), 0.09 * sin(goose["step"]))
	node.position += way.normalized() * 0.45 * delta


func _add_water() -> void:
	for pool: Array in [[2.2, 0.5], [0.98, 1.6]]:
		var disc := MeshInstance3D.new()
		disc.mesh = _disc(pool[0])
		disc.position.y = pool[1]
		disc.material_override = _water(0)
		add_child(disc)
	# over the rim of the upper bowl, and out of the goose's beak
	var fall := SurfaceTool.new()
	fall.begin(Mesh.PRIMITIVE_TRIANGLES)
	_strip(fall, 40, 8, func(u: float, v: float) -> Vector3:
		var r := 1.08 + 0.34 * v
		return Vector3(cos(u * TAU) * r, 1.63 - 1.13 * v * v, sin(u * TAU) * r))
	_strip(fall, 8, 14, func(u: float, v: float) -> Vector3:
		var r := 0.03 + 0.05 * v
		return Vector3(cos(u * TAU) * r, 3.24 + 0.55 * v - 3.3 * v * v + sin(u * TAU) * r, 0.6 + 1.15 * v))
	var sheet := MeshInstance3D.new()
	sheet.mesh = fall.commit()
	sheet.material_override = _water(1)
	sheet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(sheet)
	for splash: Array in [[Vector3(0, 0.52, 1.72), 40, 0.12, 1.7], [Vector3(0, 0.5, 0), 110, 1.45, 0.9]]:
		var drops := _particles(splash[1], 0.7, _dot_material(Color(0.75, 0.9, 1.0, 0.75)), 0.045)
		drops.position = splash[0]
		var flight: ParticleProcessMaterial = drops.process_material
		flight.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_RING
		flight.emission_ring_axis = Vector3.UP
		flight.emission_ring_radius = splash[2]
		flight.emission_ring_inner_radius = splash[2] * 0.9
		flight.emission_ring_height = 0.02
		flight.direction = Vector3.UP
		flight.spread = 35.0
		flight.initial_velocity_min = splash[3] * 0.5
		flight.initial_velocity_max = splash[3]
		flight.gravity = Vector3.DOWN * 6.0


func _disc(radius: float) -> Mesh:
	var shape := CylinderMesh.new()
	shape.top_radius = radius
	shape.bottom_radius = radius
	shape.height = 0.01
	return shape


## Surface over two directions, both 0 to 1, for the water shader.
func _strip(tool: SurfaceTool, across: int, along: int, shape: Callable) -> void:
	for i in across:
		for j in along:
			for c: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 0), Vector2(1, 1), Vector2(0, 1)]:
				var uv := Vector2((i + c.x) / across, (j + c.y) / along)
				tool.set_uv(uv)
				tool.set_normal(Vector3(cos(uv.x * TAU), 0, sin(uv.x * TAU)))
				tool.add_vertex(shape.call(uv.x, uv.y))


func _water(mode: int) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = preload("res://world/street/water.gdshader")
	material.set_shader_parameter("mode", mode)
	return material


## Moths at the lamps, fireflies at the edge of the wood, leaves from the trees.
func _add_flyers() -> void:
	var moths: Array[Vector3] = []
	for i in range(1, 12):
		var angle := TAU / 12.0 * i + 0.13
		for k in i % 3 + 1:
			moths.append(Vector3(sin(angle) * 12.2, 3.35, cos(angle) * 12.2))
	var flies: Array[Vector3] = []
	for i in 90:
		var angle := _random.randf() * TAU
		var r := _random.randf_range(14.0, 27.0)
		if cos(angle) < 0.8:
			flies.append(Vector3(sin(angle) * r, _random.randf_range(0.5, 2.0), cos(angle) * r))
	var leaves: Array[Vector3] = []
	for i in 6:
		var angle := TAU / 6.0 * (i + 0.5)
		for k in 9:
			leaves.append(Vector3(sin(angle) * 17.2, 3.0, cos(angle) * 17.2) + Vector3(_random.randf_range(-1.6, 1.6), _random.randf_range(-0.4, 0.6), _random.randf_range(-1.6, 1.6)))
	for kind: Array in [[0, moths, Vector2(0.075, 0.045)], [1, flies, Vector2(0.12, 0.12)], [2, leaves, Vector2(0.1, 0.16)]]:
		var mesh := QuadMesh.new()
		mesh.size = kind[2]
		mesh.subdivide_width = 1
		var all := MultiMesh.new()
		all.transform_format = MultiMesh.TRANSFORM_3D
		all.use_custom_data = true
		all.mesh = mesh
		all.instance_count = kind[1].size()
		for i in all.instance_count:
			all.set_instance_transform(i, Transform3D(Basis.IDENTITY, kind[1][i]))
			all.set_instance_custom_data(i, Color(_random.randf(), _random.randf(), _random.randf(), _random.randf()))
		var node := MultiMeshInstance3D.new()
		node.multimesh = all
		node.material_override = ShaderMaterial.new()
		node.material_override.shader = DRIFT
		node.material_override.set_shader_parameter("mode", kind[0])
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.custom_aabb = AABB(Vector3(-30, 0, -30), Vector3(60, 8, 60))
		add_child(node)


func _add_smoke() -> void:
	# right of the door, height, behind the front of the house's middle
	for pipe: Array in [["cottage", 2.9, 6.9, -0.8], ["manor", -3.6, 10.0, -1.0], ["townhouse", -1.75, 11.0, -1.4]]:
		_smoke(pipe)


func _smoke(pipe: Array) -> void:
	var angle: float = TAU / 6.0 * (_set.order().find(pipe[0]) + 1)
	var smoke := _particles(14, 6.0, _dot_material(Color(0.62, 0.66, 0.85, 0.3)), 0.9)
	smoke.position = _at_house(angle, pipe[1], pipe[2], pipe[3])
	var flight: ParticleProcessMaterial = smoke.process_material
	flight.direction = Vector3(0.25, 1, 0)
	flight.spread = 6.0
	flight.initial_velocity_min = 0.5
	flight.initial_velocity_max = 0.7
	flight.gravity = Vector3(0.09, 0.02, 0.03)
	var growth := Curve.new()
	growth.add_point(Vector2(0, 0.25))
	growth.add_point(Vector2(1, 1.6))
	flight.scale_curve = CurveTexture.new()
	flight.scale_curve.curve = growth
	var fade := Gradient.new()
	fade.set_color(0, Color.WHITE)
	fade.set_color(1, Color(1, 1, 1, 0))
	flight.color_ramp = GradientTexture1D.new()
	flight.color_ramp.gradient = fade


func _add_shadows() -> void:
	for i in SHADOWS.size():
		var window: Array = SHADOWS[i]
		var angle: float = TAU / 6.0 * (_set.order().find(window[0]) + 1)
		var pane := MeshInstance3D.new()
		pane.mesh = QuadMesh.new()
		pane.mesh.size = window[3]
		pane.material_override = ShaderMaterial.new()
		pane.material_override.shader = preload("res://world/street/shade.gdshader")
		pane.material_override.set_shader_parameter("offset", i * 7.3)
		pane.position = _at_house(angle, window[1], window[2], window[4] * 1.012 + 0.112)
		pane.rotation.y = angle + PI
		add_child(pane)


## `forward` counts from the middle of the house toward the road; `right` as in the house's own model.
func _at_house(angle: float, right: float, height: float, forward: float) -> Vector3:
	return Decor.spot(angle, right, StreetSet.HOUSE_DISTANCE - forward) + Vector3.UP * height


func _particles(amount: int, life: float, material: Material, size: float) -> GPUParticles3D:
	var node := GPUParticles3D.new()
	node.amount = amount
	node.lifetime = life
	node.preprocess = life
	node.process_material = ParticleProcessMaterial.new()
	node.process_material.scale_min = 0.6
	node.process_material.scale_max = 1.2
	var dot := QuadMesh.new()
	dot.size = Vector2.ONE * size
	node.draw_pass_1 = dot
	node.material_override = material
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	return node


## Soft round spot that always faces the camera.
func _dot_material(color: Color) -> StandardMaterial3D:
	var spot := GradientTexture2D.new()
	spot.fill = GradientTexture2D.FILL_RADIAL
	spot.fill_from = Vector2(0.5, 0.5)
	spot.fill_to = Vector2(1.0, 0.5)
	spot.gradient = Gradient.new()
	spot.gradient.set_color(0, Color.WHITE)
	spot.gradient.set_color(1, Color(1, 1, 1, 0))
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.albedo_texture = spot
	material.vertex_color_use_as_albedo = true
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	material.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
	return material
