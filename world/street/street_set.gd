class_name StreetSet
extends Node3D
## The roundabout with its houses, lamps and trees, and the small town around it.
## Looks only, plus walls to bump into. Props are in street_decor.gd, moving things in street_life.gd.

const MODELS := "res://world/street/models/%s.glb"
const HOUSE_DISTANCE := 19.8
const EDGE := 28.0
const Decor := preload("res://world/street/street_decor.gd")
const Life := preload("res://world/street/street_life.gd")
const MountainDecor := preload("res://world/street/mountain_decor.gd")
const Corner := preload("res://world/street/street_corner.gd")
const HarborDecor := preload("res://world/street/harbor_decor.gd")
const HarborLife := preload("res://world/street/harbor_life.gd")
const MountainLife := preload("res://world/street/mountain_life.gd")
## In front of the door of the burglar shop.
const SHOP := Vector3(6.2, 0, 24.5)
## Width and depth of each house.
const FOOTPRINTS := {"cottage": Vector2(8.6, 6.6), "townhouse": Vector2(6.6, 6.4), "manor": Vector2(11.2, 6.8), "lighthouse": Vector2(6.8, 5.8), "mansion": Vector2(14.8, 8.6),
	"chalet": Vector2(8.4, 6.4), "toyworks": Vector2(9.6, 6.4), "igloo": Vector2(6.8, 8.6), "observatory": Vector2(8.6, 6.6)}

## Posts, columns and statues beside each front door: right of the door, metres before the middle, width and depth.
const PORCHES := {"cottage": [[0.95, 4.2, 0.6, 1.0]], "townhouse": [[0.85, 4.1, 0.5, 0.8]], "manor": [[1.35, 4.2, 1.3, 1.0], [2.6, 4.9, 0.8, 0.8]], "lighthouse": [[0.9, 3.8, 0.5, 0.9]], "mansion": [[1.15, 5.3, 1.0, 1.2]],
	"chalet": [[0.8, 4.05, 0.5, 0.9]], "toyworks": [[1.15, 3.9, 1.2, 1.0]], "igloo": [[0.85, 5.2, 0.5, 0.9]], "observatory": [[0.85, 4.1, 0.5, 0.9]]}

## The tree in each gap between two houses, clockwise from the entrance.
const GAP_TREES := {"snooze": ["tree_birch", "tree_house", "tree_blossom", "tree", "tree_blossom", "tree_birch"], "mitten": ["pine_snow", "pine_lights", "pine_snow", "pine_lights", "pine_snow", "pine_lights"]}
## How high the line of these is; everything on it swings.
const HANGS := {"laundry": 1.9, "washing": 4.2}

## Which town this is (see Towns). Set it before the street enters the scene.
var town := "snooze"
## House id -> spot in front of its door.
var doors := {}
var lighthouse_beam := SpotLight3D.new()
var truck := Truck.new()
## Cars, stands, lanes and lights close to the players.
var corner := Corner.new()
## Only in the snow, or null.
var tree: XmasTree
## Keeps people off the ice. Snowballs fly over it.
var pond := StaticBody3D.new()

static var _gathered := {}
static var _living := {}

## Where the benches stand, for sitting down.
var benches: Array[Transform3D] = []

var _solid := StaticBody3D.new()
## Posts and trunks: they stop people, but not the street camera.
var _thin := StaticBody3D.new()


func _ready() -> void:
	add_child(_solid)
	_thin.collision_layer = 2
	add_child(_thin)
	add_child(pond)
	_add_sky()
	if is_harbor():
		_add_harbor()
		return
	_add_ground()
	var houses := order()
	for i in houses.size():
		if houses[i] != "":
			_add_house(houses[i], TAU / 6.0 * (i + 1))
	if is_snowy():
		_add_pond()
	else:
		piece("fountain", Vector3.ZERO, 0.0)
		wall_cylinder(Vector3.ZERO, 2.5, 1.2)
	truck.position = Vector3(4.7, 0, 18.5)
	add_child(truck)
	wall_box(truck.position + Vector3(0, 1.4, 0.15), Vector3(2.5, 2.8, 8.2), 0.0)
	for i in 12:
		if i != 0:
			_add_lamp(TAU / 12.0 * i)
	_add_greenery()
	add_child(MountainDecor.new() if is_snowy() else Decor.new())
	add_child(MountainLife.new() if is_snowy() else Life.new())
	add_child(corner)
	for i in 28:
		var angle := TAU / 28.0 * i
		wall_box(Vector3(sin(angle), 0, cos(angle)) * EDGE + Vector3.UP * 2.0, Vector3(6.6, 4.0, 0.5), angle)


## The houses of this town, clockwise from the entrance. "" is a spot without one.
func order() -> Array:
	return Towns.ALL[town]["order"]


func is_harbor() -> bool:
	return Towns.ALL[town].get("is_harbor", false)


## The frozen pond with the Christmas tree on its island.
func _add_pond() -> void:
	piece("rink", Vector3.ZERO, 0.0)
	var bank := CylinderShape3D.new()
	bank.radius = 4.0
	bank.height = 1.2
	_add_shape(bank, Vector3.UP * 0.6, 0.0, pond)
	tree = XmasTree.new()
	add_child(tree)
	wall_cylinder(Vector3.ZERO, 1.6, 0.9)
	_add_shape(XmasTree.shape(), Vector3.ZERO, 0.0, _thin)


## The harbor has no roundabout: its houses lie at the piers. What makes each one float or stand is in HarborLife.
func _add_harbor() -> void:
	corner.free()
	truck.position = Vector3(4.7, 0, 18.5)
	add_child(truck)
	wall_box(truck.position + Vector3(0, 1.4, 0.15), Vector3(2.5, 2.8, 8.2), 0.0)
	add_child(HarborDecor.new())
	add_child(HarborLife.new())


func is_snowy() -> bool:
	return Towns.ALL[town]["is_snowy"]


func _process(_delta: float) -> void:
	lighthouse_beam.rotate_y(0.6 * _delta)


## Only a town with a lighthouse uses it.
func _exit_tree() -> void:
	if lighthouse_beam.get_parent() == null:
		lighthouse_beam.queue_free()


func _add_sky() -> void:
	var sky := Sky.new()
	sky.sky_material = ShaderMaterial.new()
	sky.sky_material.shader = preload("res://world/street/sky.gdshader")
	sky.sky_material.set_shader_parameter("aurora", 1.0 if is_snowy() else 0.0)
	sky.radiance_size = Sky.RADIANCE_SIZE_64
	var settings := Environment.new()
	settings.background_mode = Environment.BG_SKY
	settings.sky = sky
	settings.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	settings.ambient_light_color = Color(0.4, 0.5, 0.95)
	settings.ambient_light_energy = 0.42
	settings.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	settings.tonemap_white = 5.0
	settings.glow_enabled = true
	settings.glow_intensity = 0.7
	settings.glow_hdr_threshold = 1.0
	settings.ssao_enabled = true
	settings.ssao_intensity = 2.4
	settings.ssr_enabled = true
	settings.ssr_max_steps = 20
	settings.fog_enabled = true
	settings.fog_light_color = Color(0.12, 0.16, 0.34)
	settings.fog_density = 0.0085 if is_harbor() else 0.0045
	settings.fog_sky_affect = 0.2
	# light mist, so that lamps and the lighthouse beam show in the air
	settings.volumetric_fog_enabled = true
	settings.volumetric_fog_density = 0.019 if is_harbor() else 0.011
	settings.volumetric_fog_albedo = Color(0.75, 0.82, 1.0)
	settings.volumetric_fog_ambient_inject = 0.25
	settings.volumetric_fog_length = 60.0
	settings.volumetric_fog_sky_affect = 0.0
	settings.fog_sky_affect = 0.0
	settings.adjustment_enabled = true
	settings.adjustment_saturation = 1.14
	var world := WorldEnvironment.new()
	world.environment = settings
	add_child(world)
	var moon := DirectionalLight3D.new()
	moon.light_color = Color(0.62, 0.72, 1.0)
	moon.light_energy = 0.7
	moon.light_volumetric_fog_energy = 0.15
	moon.shadow_enabled = true
	moon.directional_shadow_max_distance = 40.0
	moon.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	add_child(moon)
	moon.look_at_from_position(Vector3(-0.45, 0.8, 0.5) * 10.0, Vector3.ZERO)


func _add_ground() -> void:
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(320, 320)
	ground.mesh = plane
	ground.material_override = ShaderMaterial.new()
	ground.material_override.shader = preload("res://world/street/ground.gdshader")
	ground.material_override.set_shader_parameter("snow", 1.0 if is_snowy() else 0.0)
	for picture in ["asphalt", "paving", "grass", "concrete"]:
		ground.material_override.set_shader_parameter(picture + "_c", load(Textures.DIR % [picture, "c"]))
		if picture != "concrete":
			ground.material_override.set_shader_parameter(picture + "_n", load(Textures.DIR % [picture, "n"]))
	add_child(ground)
	wall_box(Vector3(0, -0.5, 0), Vector3(160, 1, 160), 0.0)


func _add_house(id: String, angle: float) -> void:
	var out := Vector3(sin(angle), 0, cos(angle))
	var size: Vector2 = FOOTPRINTS[id]
	var center := out * HOUSE_DISTANCE
	piece(id, center, angle + PI)
	wall_box(center + Vector3.UP * 3.0, Vector3(size.x + 0.6, 6.0, size.y + 0.6), angle)
	for post: Array in PORCHES[id]:
		for way: float in [-1.0, 1.0]:
			wall_box(center + Basis(Vector3.UP, angle + PI) * Vector3(way * post[0], 1.2, post[1]), Vector3(post[2], 2.4, post[3]), angle)
	if id == "lighthouse":
		var tower := center + Basis(Vector3.UP, angle + PI) * Vector3(4.1, 0, -0.9)
		wall_cylinder(tower, 2.0, 6.0)
		lighthouse_beam.position = tower + Vector3.UP * 10.2
		lighthouse_beam.rotation.x = -0.12
		lighthouse_beam.light_color = Color(1, 0.92, 0.7)
		lighthouse_beam.light_energy = 10.0
		lighthouse_beam.light_volumetric_fog_energy = 9.0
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
	piece("mailbox", out * 13.3 + side * 1.7, angle + PI)
	wall_cylinder(out * 13.3 + side * 1.7, 0.22, 1.3)
	for way: float in [-1.0, 1.0]:
		piece("snow_heap" if is_snowy() else "hedge", out * 14.1 + side * way * 3.0, angle + PI)
		wall_box(out * 14.1 + side * way * 3.0 + Vector3.UP * 0.45, Vector3(2.0, 0.9, 0.6), angle)


func _add_lamp(angle: float) -> void:
	# Odd posts stand between houses, even ones beside the paths.
	var at := Vector3(sin(angle + 0.13), 0, cos(angle + 0.13)) * 12.2
	piece("lamp_post", at, 0.0)
	wall_cylinder(at, 0.16, 3.0)
	var light := OmniLight3D.new()
	light.position = at + Vector3.UP * 3.2
	light.light_color = Color(1, 0.74, 0.42)
	light.light_energy = 3.0
	light.omni_range = 7.8
	light.omni_attenuation = 1.3
	light.light_volumetric_fog_energy = 1.6
	add_child(light)


func _add_greenery() -> void:
	var pine := "pine_snow" if is_snowy() else "pine"
	var tree := "pine_snow" if is_snowy() else "tree"
	var random := RandomNumberGenerator.new()
	random.seed = 8
	for i in 6:
		var angle := TAU / 6.0 * (i + 0.5)
		var at := Vector3(sin(angle), 0, cos(angle)) * 17.2
		if i in [1, 4]: # beside the lane, not in it
			at.z = 3.5
		var turn := random.randf() * TAU
		var kind: String = GAP_TREES[town][i]
		# The tree house shows its front to the road.
		piece(kind, at, angle + PI if kind == "tree_house" else turn, 1.0 if kind == "tree_house" else random.randf_range(0.95, 1.25))
		wall_cylinder(at, 1.15 if is_snowy() else 0.45, 3.0)
	var wood := {}
	for i in 64:
		var angle := TAU / 64.0 * i + random.randf_range(-0.04, 0.04)
		var at := Vector3(sin(angle), 0, cos(angle)) * random.randf_range(27.5, 36.0)
		if absf(at.x) < 16.0 and at.z > 0.0 or absf(at.z) < 10.5:
			continue
		var is_tree := random.randf() < 0.3
		var size := random.randf_range(1.2, 1.7) if is_tree else random.randf_range(1.0, 1.9)
		# Thin ones and stout ones, and nobody stands quite straight.
		var shape := Vector3(random.randf_range(0.8, 1.2), random.randf_range(0.85, 1.2), 1.0) * size
		shape.z = shape.x
		var turned := Basis.from_euler(Vector3(random.randf_range(-0.05, 0.05), random.randf() * TAU, random.randf_range(-0.05, 0.05)))
		wood.get_or_add([tree if is_tree else pine, i / 11], []).append(Transform3D(turned.scaled_local(shape), at))
	for key: Array in wood:
		crowd(key[0], wood[key])


## Many copies of one model, drawn in one go.
func crowd(model: String, spots: Array) -> void:
	var source: Node3D = load(MODELS % model).instantiate()
	Textures.dress(source, true)
	bring_to_life(source, 0.014)
	for part: MeshInstance3D in source.find_children("*", "MeshInstance3D", true, false):
		var all := MultiMesh.new()
		all.transform_format = MultiMesh.TRANSFORM_3D
		all.mesh = part.mesh.duplicate()
		for i in all.mesh.get_surface_count():
			all.mesh.surface_set_material(i, part.get_active_material(i))
		all.instance_count = spots.size()
		for i in spots.size():
			all.set_instance_transform(i, spots[i] * part.transform)
		var node := MultiMeshInstance3D.new()
		node.multimesh = all
		add_child(node)
	source.free()


## Adds a model with its surfaces, and gives it back.
func piece(model: String, at: Vector3, yaw: float, size := 1.0) -> Node3D:
	var node: Node3D = load(MODELS % model).instantiate()
	node.position = at
	node.rotation.y = yaw
	node.scale = Vector3.ONE * size
	Textures.dress(node, true)
	bring_to_life(node, 0.003 if FOOTPRINTS.has(model) else 0.014, HANGS.get(model, 0.0))
	add_child(node)
	if model == "bench":
		benches.append(Transform3D(Basis(Vector3.UP, yaw), at))
	return node


## A warm lamp without shadows.
func lamp_at(at: Vector3, energy: float, far: float) -> void:
	var light := OmniLight3D.new()
	light.position = at
	light.light_color = Color(1, 0.76, 0.45)
	light.light_energy = energy
	light.omni_range = far
	light.distance_fade_enabled = true
	light.distance_fade_begin = 17.0
	light.distance_fade_length = 6.0
	add_child(light)


## A thin cable that sags in the middle.
func wire(from: Vector3, to: Vector3, sag: float) -> void:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var side := (to - from).cross(Vector3.UP).normalized() * 0.018
	for i in 14:
		var ends: Array[Vector3] = []
		for t: float in [i / 14.0, (i + 1) / 14.0]:
			ends.append(from.lerp(to, t) + Vector3.DOWN * sag * 4.0 * t * (1.0 - t))
		for up: Vector3 in [side, Vector3.UP * 0.018]:
			for v: Vector3 in [ends[0] - up, ends[0] + up, ends[1] + up, ends[0] - up, ends[1] + up, ends[1] - up]:
				tool.add_vertex(v)
	var node := MeshInstance3D.new()
	node.mesh = tool.commit()
	node.material_override = StandardMaterial3D.new()
	node.material_override.albedo_color = Color(0.03, 0.03, 0.05)
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)


## For small things: no shadow, and gone when nobody could make them out.
static func keep_small(node: Node3D, far := 34.0) -> void:
	for part: GeometryInstance3D in node.find_children("*", "GeometryInstance3D", true, false):
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		part.visibility_range_end = far


## For things far away: no shadow, and simpler shapes sooner.
static func keep_cheap(node: Node) -> void:
	for mesh: MeshInstance3D in node.find_children("*", "MeshInstance3D", true, false):
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mesh.lod_bias = 0.35


## Leaves (and washing) that move in the wind, and rooms behind the windows.
static func bring_to_life(node: Node, strength := 0.012, hang := 0.0) -> void:
	for mesh: MeshInstance3D in node.find_children("*", "MeshInstance3D", true, false):
		for i in mesh.mesh.get_surface_count():
			var old := mesh.get_active_material(i) as StandardMaterial3D
			if old == null:
				continue
			var id := old.resource_name
			if id == "WindowRoom":
				mesh.set_surface_override_material(i, living("window", preload("res://world/street/window_room.gdshader")))
			elif id.begins_with("Many ") and id not in ["Many plain", "Many metal"]:
				mesh.set_surface_override_material(i, _many(id.trim_prefix("Many ")))
			elif id == "WindowGlow" and strength < 0.01:
				mesh.set_surface_override_material(i, living("room", preload("res://world/street/window.gdshader")))
			elif id.begins_with("Ice") and strength > 0.01:
				var ice := living(id, preload("res://world/street/ice.gdshader"))
				ice.set_shader_parameter("color", old.albedo_color if id == "Ice" else old.albedo_color.lightened(0.15))
				mesh.set_surface_override_material(i, ice)
			elif id.begins_with("Leaf") or id.begins_with("Pine") or id.begins_with("Cloth") and hang > 0.0:
				var material := living("%s %s %s" % [id, strength, hang], preload("res://world/street/foliage.gdshader"))
				material.set_shader_parameter("color", old.albedo_color)
				material.set_shader_parameter("strength", strength if hang == 0.0 else 0.09)
				material.set_shader_parameter("hang", hang)
				mesh.set_surface_override_material(i, material)


## A surface whose colours are in the corners of the model: see gather() in art/blender/street_kit.py.
static func _many(surface: String) -> StandardMaterial3D:
	if not _gathered.has(surface):
		var material: StandardMaterial3D = Textures.make(surface, Color.WHITE, false, 1.0, true).duplicate()
		material.uv1_triplanar = true
		_gathered[surface] = material
	return _gathered[surface]


## One shared shader material per key.
static func living(key: String, shader: Shader) -> ShaderMaterial:
	if not _living.has(key):
		_living[key] = ShaderMaterial.new()
		_living[key].shader = shader
	return _living[key]


func wall_box(at: Vector3, size: Vector3, yaw: float) -> void:
	var shape := BoxShape3D.new()
	shape.size = size
	_add_shape(shape, at, yaw)


func wall_cylinder(at: Vector3, radius: float, height: float) -> void:
	var shape := CylinderShape3D.new()
	shape.radius = radius
	shape.height = height
	_add_shape(shape, at + Vector3.UP * height / 2.0, 0.0, _thin if radius < 0.4 else _solid)


func _add_shape(shape: Shape3D, at: Vector3, yaw: float, body := _solid) -> void:
	var node := CollisionShape3D.new()
	node.shape = shape
	node.position = at
	node.rotation.y = yaw
	body.add_child(node)
