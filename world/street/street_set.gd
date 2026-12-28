class_name StreetSet
extends Node3D
## The roundabout with its houses, lamps and trees. Looks only, plus walls to bump into.

const MODELS := "res://world/street/models/%s.glb"
const HOUSE_DISTANCE := 19.8
const EDGE := 28.0
## Width and depth of each house.
const FOOTPRINTS := {"cottage": Vector2(8.6, 6.6), "townhouse": Vector2(6.6, 6.4), "manor": Vector2(11.2, 6.8), "lighthouse": Vector2(6.8, 5.8), "mansion": Vector2(14.8, 8.6)}
## Clockwise from the entrance, so the cheapest house is the first one on the right.
const ORDER := ["cottage", "lighthouse", "mansion", "manor", "townhouse"]

## House id -> spot in front of its door.
var doors := {}
var lighthouse_beam := SpotLight3D.new()

var _solid := StaticBody3D.new()


func _ready() -> void:
	add_child(_solid)
	_add_sky()
	_add_ground()
	for i in ORDER.size():
		_add_house(ORDER[i], TAU / 6.0 * (i + 1))
	_piece("fountain", Vector3.ZERO, 0.0)
	_wall_cylinder(Vector3.ZERO, 2.5, 1.2)
	var truck := Truck.new()
	truck.position = Vector3(4.7, 0, 18.5)
	add_child(truck)
	_wall_box(truck.position + Vector3(0, 1.4, -0.2), Vector3(2.5, 2.8, 7.5), 0.0)
	for i in 12:
		if i != 0:
			_add_lamp(TAU / 12.0 * i)
	_add_greenery()
	for i in 28:
		var angle := TAU / 28.0 * i
		_wall_box(Vector3(sin(angle), 0, cos(angle)) * EDGE + Vector3.UP * 2.0, Vector3(6.6, 4.0, 0.5), angle)


func _process(_delta: float) -> void:
	lighthouse_beam.rotate_y(0.6 * _delta)


func _add_sky() -> void:
	var sky := Sky.new()
	sky.sky_material = ShaderMaterial.new()
	sky.sky_material.shader = preload("res://world/street/sky.gdshader")
	sky.radiance_size = Sky.RADIANCE_SIZE_64
	var settings := Environment.new()
	settings.background_mode = Environment.BG_SKY
	settings.sky = sky
	settings.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	settings.ambient_light_color = Color(0.45, 0.5, 0.85)
	settings.ambient_light_energy = 0.38
	settings.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	settings.tonemap_white = 4.0
	settings.glow_enabled = true
	settings.glow_intensity = 0.7
	settings.glow_hdr_threshold = 1.0
	settings.ssao_enabled = true
	settings.fog_enabled = true
	settings.fog_light_color = Color(0.13, 0.13, 0.28)
	settings.fog_density = 0.006
	settings.fog_sky_affect = 0.0
	settings.adjustment_enabled = true
	settings.adjustment_saturation = 1.12
	var world := WorldEnvironment.new()
	world.environment = settings
	add_child(world)
	var moon := DirectionalLight3D.new()
	moon.light_color = Color(0.62, 0.72, 1.0)
	moon.light_energy = 0.75
	moon.shadow_enabled = true
	moon.directional_shadow_max_distance = 60.0
	add_child(moon)
	moon.look_at_from_position(Vector3(-0.45, 0.8, 0.5) * 10.0, Vector3.ZERO)


func _add_ground() -> void:
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(160, 160)
	ground.mesh = plane
	ground.material_override = ShaderMaterial.new()
	ground.material_override.shader = preload("res://world/street/ground.gdshader")
	add_child(ground)
	_wall_box(Vector3(0, -0.5, 0), Vector3(160, 1, 160), 0.0)


func _add_house(id: String, angle: float) -> void:
	var out := Vector3(sin(angle), 0, cos(angle))
	var size: Vector2 = FOOTPRINTS[id]
	var center := out * HOUSE_DISTANCE
	_piece(id, center, angle + PI)
	_wall_box(center + Vector3.UP * 3.0, Vector3(size.x, 6.0, size.y), angle)
	if id == "lighthouse":
		var tower := center + Basis(Vector3.UP, angle + PI) * Vector3(4.1, 0, -0.9)
		_wall_cylinder(tower, 2.0, 6.0)
		lighthouse_beam.position = tower + Vector3.UP * 10.2
		lighthouse_beam.rotation.x = -0.12
		lighthouse_beam.light_color = Color(1, 0.92, 0.7)
		lighthouse_beam.light_energy = 10.0
		lighthouse_beam.spot_range = 45.0
		lighthouse_beam.spot_angle = 9.0
		add_child(lighthouse_beam)
	doors[id] = center - out * (size.y / 2.0 + 1.6)
	var glow := OmniLight3D.new()
	glow.position = center - out * (size.y / 2.0 + 0.9) + Vector3.UP * 2.3
	glow.light_color = Color(1, 0.75, 0.42)
	glow.light_energy = 1.6
	glow.omni_range = 6.5
	add_child(glow)
	var side := out.cross(Vector3.UP)
	_piece("mailbox", out * 13.3 + side * 1.7, angle + PI)
	for way: float in [-1.0, 1.0]:
		_piece("hedge", out * 14.1 + side * way * 3.0, angle + PI)
		_wall_box(out * 14.1 + side * way * 3.0 + Vector3.UP * 0.45, Vector3(2.0, 0.9, 0.6), angle)


func _add_lamp(angle: float) -> void:
	# Odd posts stand between houses, even ones beside the paths.
	var at := Vector3(sin(angle + 0.13), 0, cos(angle + 0.13)) * 12.2
	_piece("lamp_post", at, 0.0)
	_wall_cylinder(at, 0.16, 3.0)
	var light := OmniLight3D.new()
	light.position = at + Vector3.UP * 3.2
	light.light_color = Color(1, 0.8, 0.5)
	light.light_energy = 2.0
	light.omni_range = 7.5
	light.omni_attenuation = 1.2
	add_child(light)


func _add_greenery() -> void:
	var random := RandomNumberGenerator.new()
	random.seed = 8
	for i in 6:
		var angle := TAU / 6.0 * (i + 0.5)
		var at := Vector3(sin(angle), 0, cos(angle)) * 17.2
		_piece("tree", at, random.randf() * TAU, random.randf_range(0.95, 1.25))
		_wall_cylinder(at, 0.3, 3.0)
	for i in 46:
		var angle := TAU / 46.0 * i + random.randf_range(-0.04, 0.04)
		var distance := random.randf_range(29.0, 37.0)
		if absf(sin(angle)) * distance < 5.0 and cos(angle) > 0.0:
			continue
		_piece("pine", Vector3(sin(angle), 0, cos(angle)) * distance, random.randf() * TAU, random.randf_range(1.0, 1.9))


func _piece(model: String, at: Vector3, yaw: float, size := 1.0) -> void:
	var piece: Node3D = load(MODELS % model).instantiate()
	Textures.dress(piece, true)
	piece.position = at
	piece.rotation.y = yaw
	piece.scale = Vector3.ONE * size
	add_child(piece)


func _wall_box(at: Vector3, size: Vector3, yaw: float) -> void:
	var shape := BoxShape3D.new()
	shape.size = size
	_add_shape(shape, at, yaw)


func _wall_cylinder(at: Vector3, radius: float, height: float) -> void:
	var shape := CylinderShape3D.new()
	shape.radius = radius
	shape.height = height
	_add_shape(shape, at + Vector3.UP * height / 2.0, 0.0)


func _add_shape(shape: Shape3D, at: Vector3, yaw: float) -> void:
	var node := CollisionShape3D.new()
	node.shape = shape
	node.position = at
	node.rotation.y = yaw
	_solid.add_child(node)
