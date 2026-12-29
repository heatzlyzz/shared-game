class_name HideoutRoom
extends Node3D
## The room where the burglar gets dressed. Looks only: HideoutScreen shows it and says what to look at.
## The model comes from art/blender/hideout.py. The numbers for the glass and the shelves are the same there.

const MODEL := preload("res://main/hideout/hideout.glb")
const FOV := 30.0
## Further back is the wall behind the camera.
const MOST := 2.95
## Where the feet are, on top of the turntable.
const FLOOR := 0.168
## The three pieces of glass: middle of the lower edge, turn, size.
const GLASS := [[Vector3(0, 0.16, -1.155), 0.0, Vector2(0.98, 2.02)], [Vector3(-0.943, 0.16, -0.95), 32.0, Vector2(0.62, 1.86)], [Vector3(0.943, 0.16, -0.95), -32.0, Vector2(0.62, 1.86)]]
const GLASS_LAYER := 1 << 9
const GLASS_PIXELS := 420.0
## Middle of the boards on the left, their heights, and how wide they are.
const BOARDS := Vector3(-2.02, 0, -1.56)
const BOARD_HEIGHTS := {"shoes": 0.42, "more_shoes": 0.9, "hats": 1.4, "dyes": 1.92}
const BOARD_WIDTH := 1.0
const SHOWN_HATS := ["party", "crown", "top", "propeller"]
const SHOWN_SHOES := ["red", "sky", "yellow", "green", "pink", "purple", "teal"]

var camera := Camera3D.new()
var avatar := Avatar.new()
## What the camera looks at: how high, how much fits, and how far the burglar is turned.
var height := 1.0
var fits := 2.4
var turn := 0.0
## Where on the screen the burglar stands, 0 is the middle and 1 the right edge.
var aside := 0.0
## How far above the middle, as a part of the height of the screen.
var lift := 0.0

var _mirrors: Array[Camera3D] = []
var _panes: Array[MeshInstance3D] = []
var _time := 0.0


func _init() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var sky := WorldEnvironment.new()
	sky.environment = _air(Environment.TONE_MAPPER_FILMIC)
	sky.environment.glow_enabled = true
	sky.environment.glow_intensity = 0.16
	add_child(sky)
	var model := MODEL.instantiate()
	Textures.dress(model)
	add_child(model)
	avatar.position.y = FLOOR
	add_child(avatar)
	camera.cull_mask = 0xFFFFF
	add_child(camera)
	_add_lights()
	_add_glass()
	_fill_shelves()


func _process(delta: float) -> void:
	_time += delta
	avatar.rotation.y = turn
	_place_camera()
	_place_mirrors()


## Looks a bit from the side, so that the mirror shows the back. The lens is shifted, so the room stays straight.
func _place_camera() -> void:
	var size := Vector2(get_viewport().get_visible_rect().size)
	var target := Vector3(0, FLOOR + height, 0)
	var far := minf(fits, MOST) / 2.0 / tan(deg_to_rad(FOV) / 2.0)
	camera.position = target + Vector3(0.09 * far + 0.02 * sin(_time * 0.4), 0.05 * far, far)
	camera.look_at(target)
	var near := 0.1
	var tall := 2.0 * near * tan(deg_to_rad(FOV) / 2.0)
	camera.set_frustum(tall, Vector2(-aside * tall * size.x / maxf(1.0, size.y) / 2.0, -lift * tall), near, 30.0)


## Every glass has a camera of its own, standing where the eye would be behind the mirror.
func _place_mirrors() -> void:
	for i in _panes.size():
		var glass := _panes[i].global_transform
		var eye := glass.affine_inverse() * camera.global_position
		_mirrors[i].global_transform = glass * Transform3D(Basis(Vector3.UP, PI), Vector3(eye.x, eye.y, -eye.z))
		_mirrors[i].set_frustum(GLASS[i][2].y, Vector2(eye.x, -eye.y), maxf(0.05, eye.z), 20.0)


func _add_glass() -> void:
	for piece: Array in GLASS:
		var view := SubViewport.new()
		view.size = Vector2(piece[2].x / piece[2].y, 1.0) * GLASS_PIXELS
		view.msaa_3d = Viewport.MSAA_2X
		# The shifted lens would make everything look far away, and draw it coarse.
		view.mesh_lod_threshold = 0.0
		add_child(view)
		var eye := Camera3D.new()
		eye.environment = _air(Environment.TONE_MAPPER_LINEAR)
		eye.cull_mask = 0xFFFFF & ~GLASS_LAYER
		view.add_child(eye)
		eye.current = true
		_mirrors.append(eye)
		var pane := MeshInstance3D.new()
		var sheet := QuadMesh.new()
		sheet.size = piece[2]
		pane.mesh = sheet
		var look := StandardMaterial3D.new()
		look.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		look.albedo_texture = view.get_texture()
		look.albedo_color = Color(0.86, 0.93, 0.95)
		look.uv1_scale = Vector3(-1, 1, 1)
		look.uv1_offset = Vector3(1, 0, 0)
		pane.material_override = look
		pane.layers = GLASS_LAYER
		pane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		pane.rotation.y = deg_to_rad(piece[1])
		pane.position = piece[0] + Vector3.UP * piece[2].y / 2.0
		add_child(pane)
		_panes.append(pane)


func _air(tones: Environment.ToneMapper) -> Environment:
	var air := Environment.new()
	air.background_mode = Environment.BG_COLOR
	air.background_color = Color("0d0c16")
	air.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	air.ambient_light_color = Color(0.66, 0.68, 0.95)
	air.ambient_light_energy = 0.3
	air.tonemap_mode = tones
	return air


func _add_lights() -> void:
	# The work lamp, the moon through the hatch, and the bulbs around the mirror.
	var lamp := _spot(Vector3(-1.9, 2.9, 2.6), Vector3(0, 0.9, 0), Color(1.0, 0.87, 0.7), 7.0, 30.0)
	lamp.shadow_enabled = true
	lamp.shadow_blur = 1.6
	_spot(Vector3(1.9, 2.9, -1.5), Vector3(0, 1.0, 0), Color(0.55, 0.68, 1.0), 5.0, 32.0)
	for glow: Array in [[Vector3(0, 1.4, -0.75), Color(1.0, 0.8, 0.52), 0.7, 2.6], [Vector3(-2.0, 1.5, -0.4), Color(1.0, 0.8, 0.55), 0.9, 2.6], [Vector3(2.1, 2.5, -0.6), Color(1.0, 0.78, 0.52), 1.4, 3.4], [Vector3(0, 0.25, 0.8), Color(1.0, 0.75, 0.42), 0.35, 1.5], [Vector3(-0.5, 2.6, 3.2), Color(1.0, 0.82, 0.6), 1.0, 6.0]]:
		var bulb := OmniLight3D.new()
		bulb.position = glow[0]
		bulb.light_color = glow[1]
		bulb.light_energy = glow[2]
		bulb.omni_range = glow[3]
		add_child(bulb)


func _spot(from: Vector3, to: Vector3, color: Color, energy: float, wide: float) -> SpotLight3D:
	var light := SpotLight3D.new()
	light.light_color = color
	light.light_energy = energy
	light.spot_range = 7.0
	light.spot_angle = wide
	light.spot_angle_attenuation = 0.7
	add_child(light)
	light.look_at_from_position(from, to)
	return light


## Real hats and shoes of the burglars, and a jar for every dye.
func _fill_shelves() -> void:
	var model := Avatar.new()
	for i in SHOWN_HATS.size():
		_put(model._parts["Hat_" + SHOWN_HATS[i]], "hats", i, SHOWN_HATS.size(), 0.62)
	for i in SHOWN_SHOES.size():
		var row := "shoes" if i < 3 else "more_shoes"
		var pair := Node3D.new()
		for side in ["L", "R"]:
			var shoe: MeshInstance3D = model._parts["Foot" + side].duplicate()
			shoe.position = Vector3(0.07 if side == "L" else -0.07, 0, 0)
			_paint(shoe, "Shoe", Looks.DYES[SHOWN_SHOES[i]][1])
			pair.add_child(shoe)
		_put(pair, row, i if i < 3 else i - 3, 3 if i < 3 else 4, 0.85)
	var dyes := Looks.DYES.keys().slice(1)
	for i in dyes.size():
		var jar := _jar(Looks.DYES[dyes[i]][1])
		jar.position = _on_board("dyes", i, dyes.size()) + Vector3(0, 0, 0.1 if i % 2 else 0.0)
		add_child(jar)
	model.free()


func _on_board(row: String, index: int, count: int) -> Vector3:
	return BOARDS + Vector3((index + 0.5) / count * BOARD_WIDTH - BOARD_WIDTH / 2.0, BOARD_HEIGHTS[row], 0.0)


func _put(what: Node3D, row: String, index: int, count: int, size: float) -> void:
	var copy: Node3D = what.duplicate() if what.get_parent() else what
	copy.transform = Transform3D.IDENTITY
	copy.show()
	var holder := Node3D.new()
	holder.add_child(copy)
	add_child(holder)
	var box := AABB()
	var meshes: Array = copy.find_children("*", "MeshInstance3D", true, false)
	if copy is MeshInstance3D:
		meshes.append(copy)
	for mesh: MeshInstance3D in meshes:
		var place := holder.global_transform.affine_inverse() * mesh.global_transform if holder.is_inside_tree() else (mesh.transform if mesh != copy else Transform3D.IDENTITY)
		box = place * mesh.get_aabb() if box.size == Vector3.ZERO else box.merge(place * mesh.get_aabb())
	copy.position = -Vector3(box.get_center().x, box.position.y, box.get_center().z)
	holder.scale = Vector3.ONE * minf(size, 0.27 / maxf(box.size.x, 0.01) if row != "hats" else size)
	holder.rotation.y = 0.3 + 0.25 * sin(index * 2.4)
	holder.position = _on_board(row, index, count) + Vector3(0, 0, 0.05)


static func _paint(mesh: MeshInstance3D, material_name: String, color: Color) -> void:
	for i in mesh.mesh.get_surface_count():
		var old := mesh.mesh.surface_get_material(i)
		if old.resource_name == material_name:
			var new := old.duplicate() as StandardMaterial3D
			new.albedo_color = color
			mesh.set_surface_override_material(i, new)


## A jam jar with dye and a cork.
func _jar(color: Color) -> Node3D:
	var jar := Node3D.new()
	for part: Array in [[0.03, 0.09, 0.05, color, 1.0, 0.25], [0.035, 0.125, 0.0, Color(0.85, 0.95, 1.0), 0.1, 0.05], [0.024, 0.035, 0.112, Color("a9794a"), 1.0, 0.95]]:
		var mesh := CylinderMesh.new()
		mesh.top_radius = part[0]
		mesh.bottom_radius = part[0]
		mesh.height = part[1]
		mesh.radial_segments = 20
		mesh.rings = 1
		var look := StandardMaterial3D.new()
		look.albedo_color = Color(part[3], part[4])
		look.roughness = part[5]
		if part[4] < 1.0:
			look.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mesh.material = look
		var piece := MeshInstance3D.new()
		piece.mesh = mesh
		piece.position.y = part[2] + (part[1] / 2.0 if part[2] != 0.05 else 0.0)
		piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		jar.add_child(piece)
	return jar
