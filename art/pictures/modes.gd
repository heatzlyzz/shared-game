extends SceneTree
## Takes the pictures on the mode cards: our own burglars, houses and things on a little stage.
## Run (needs a window): godot --path . --script res://art/pictures/modes.gd -- [classic moving ...]

const SIZE := Vector2i(696, 354)
const MODES := ["classic", "moving", "witness", "rush", "chaos", "fright", "relaxed", "long", "daily"]

var view: SubViewport
var stage: Node3D
var camera: Camera3D
var env: Environment
var actors: Array = []
var Textures_: GDScript


func _init() -> void:
	run()


func run() -> void:
	await process_frame
	Textures_ = load("res://world/textures/textures.gd")
	var only := OS.get_cmdline_user_args()
	for mode: String in MODES:
		if only.is_empty() or mode in only:
			_new_stage()
			await call("_" + mode)
			await _snap("res://nights/pictures/%s.png" % mode)
			print("picture ", mode)
	quit()


# --- the stage ---

func _new_stage(size := SIZE * 2) -> void:
	if view:
		view.free()
	actors.clear()
	view = SubViewport.new()
	view.size = size
	view.own_world_3d = true
	view.msaa_3d = Viewport.MSAA_4X
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	stage = Node3D.new()
	view.add_child(stage)
	camera = Camera3D.new()
	stage.add_child(camera)
	var world := WorldEnvironment.new()
	env = Environment.new()
	world.environment = env
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("1b2352")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("a9b4ff")
	env.ambient_light_energy = 0.5
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_white = 4.0
	env.ssao_enabled = true
	env.ssao_intensity = 2.0
	env.glow_enabled = true
	env.glow_intensity = 0.5
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.22
	env.adjustment_contrast = 1.06
	stage.add_child(world)


func _snap(to: String) -> void:
	for i in 14:
		await process_frame
	await RenderingServer.frame_post_draw
	var picture := view.get_texture().get_image()
	picture.resize(SIZE.x, SIZE.y, Image.INTERPOLATE_LANCZOS)
	picture.save_png(to)


func _look(from: Vector3, at: Vector3, fov := 30.0, tilt := 0.0) -> void:
	camera.fov = fov
	camera.look_at_from_position(from, at)
	camera.rotate_object_local(Vector3.BACK, tilt)


func _sun(color: Color, energy: float, turn: Vector3) -> void:
	var sun := DirectionalLight3D.new()
	sun.light_color = color
	sun.light_energy = energy
	sun.rotation = turn
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 40.0
	stage.add_child(sun)


func _lamp(at: Vector3, color: Color, energy: float, far: float, shadow := false) -> void:
	var lamp := OmniLight3D.new()
	lamp.position = at
	lamp.light_color = color
	lamp.light_energy = energy
	lamp.omni_range = far
	lamp.shadow_enabled = shadow
	stage.add_child(lamp)


func _spot(from: Vector3, at: Vector3, color: Color, energy: float, angle := 35.0) -> void:
	var spot := SpotLight3D.new()
	spot.light_color = color
	spot.light_energy = energy
	spot.spot_range = 14.0
	spot.spot_angle = angle
	spot.shadow_enabled = true
	stage.add_child(spot)
	spot.look_at_from_position(from, at)


func _put(path: String, at: Vector3, turn := 0.0, size := 1.0, outside := true) -> Node3D:
	var thing: Node3D = load(path).instantiate()
	thing.position = at
	thing.rotation.y = turn
	thing.scale = Vector3.ONE * size
	Textures_.dress(thing, outside)
	stage.add_child(thing)
	return thing


func _street(model: String, at: Vector3, turn := 0.0, size := 1.0) -> Node3D:
	return _put("res://world/street/models/%s.glb" % model, at, turn, size)


func _home(model: String, at: Vector3, turn := 0.0, size := 1.0) -> Node3D:
	return _put("res://world/furniture/models/%s.glb" % model, at, turn, size, false)


## One of the things to put back; `at` is where its foot stands.
func _item(kind: String, at: Vector3, turn := Vector3.ZERO, size := 1.0) -> MeshInstance3D:
	var thing := MeshInstance3D.new()
	thing.mesh = load("res://shared/items/item_models.gd").get_mesh(kind)
	thing.rotation = turn
	thing.scale = Vector3.ONE * size
	thing.position = at - Vector3.UP * thing.mesh.get_aabb().position.y * size
	stage.add_child(thing)
	return thing


func _box(at: Vector3, size: Vector3, surface: String, color: Color, turn := Vector3.ZERO) -> MeshInstance3D:
	var box := MeshInstance3D.new()
	box.mesh = BoxMesh.new()
	box.mesh.size = size
	box.position = at
	box.rotation = turn
	if surface == "":
		box.material_override = StandardMaterial3D.new()
		box.material_override.albedo_color = color
		box.material_override.roughness = 0.8
	else:
		box.material_override = Textures_.make(surface, color)
	stage.add_child(box)
	return box


## A burglar. `pose` is a gesture or a funny move; `speed` makes the legs walk.
func _guy(who: String, at: Vector3, turn: float, pose := "", mood := "calm", speed := 0.0, holding := false, sneaking := false, frames := 70, extra := {}) -> Node3D:
	var guy: Node3D = load("res://shared/avatar.gd").new()
	stage.add_child(guy)
	var look: Dictionary = load("res://shared/burglars.gd").ALL[who]["look"].duplicate()
	look["who"] = who
	look.merge(extra, true)
	guy.set_look(look)
	guy.position = at
	guy.rotation.y = turn
	var emotes: GDScript = load("res://shared/emotes.gd")
	if emotes.ALL.has(pose):
		guy.emotes.goal = pose
	else:
		guy.gesture = pose
		guy.one_arm = pose in ["wave", "think"]
	guy.face.mood = mood
	guy.face.is_lively = false
	for i in frames:
		guy.animate(1.0 / 60.0, speed, sneaking, holding)
	return guy


func _grandpa(at: Vector3, turn: float, dreams: bool) -> Node3D:
	var gus: Node3D = load("res://gameplay/homeowner_model.gd").new()
	stage.add_child(gus)
	gus.position = at
	gus.rotation.y = turn
	gus.face.mood = "asleep" if dreams else "angry"
	for i in 60:
		gus.animate(1.0 / 60.0, i * 0.012, true)
		gus.dream(dreams, 1.0 / 60.0)
	return gus


## A room with wallpaper stripes, a skirting board and floor boards. Its back wall is at z = 0.
func _room(wall: Color, stripe: Color, wood := Color("a8693c")) -> void:
	_box(Vector3(0, -0.05, 2.5), Vector3(12, 0.1, 6), "floor", wood)
	_box(Vector3(0, 1.6, -0.05), Vector3(12, 3.4, 0.1), "plaster", wall)
	for i in 25:
		_box(Vector3(-6.0 + i * 0.5, 1.75, 0.003), Vector3(0.2, 3.1, 0.01), "plaster", stripe)
	_box(Vector3(0, 0.1, 0.03), Vector3(12, 0.2, 0.06), "painted", Color("f3e6cd"))
	_box(Vector3(0, 0.78, 0.025), Vector3(12, 0.07, 0.05), "painted", Color("f3e6cd"))


## A window with the night and the moon in it.
func _window(at: Vector3, size := Vector2(1.0, 1.2)) -> void:
	var sky := _box(at, Vector3(size.x, size.y, 0.03), "", Color("2c3f8f"))
	sky.material_override.emission_enabled = true
	sky.material_override.emission = Color("33479c")
	_disc(at + Vector3(size.x * 0.2, size.y * 0.24, 0.02), 0.13, Color("fff3c4"), 1.2)
	for side: float in [-1.0, 0.0, 1.0]:
		_box(at + Vector3(side * size.x / 2.0, 0, 0.03), Vector3(0.06, size.y + 0.08, 0.07), "painted", Color("f7ecd6"))
		_box(at + Vector3(0, side * size.y / 2.0, 0.03), Vector3(size.x + 0.08, 0.06, 0.07), "painted", Color("f7ecd6"))
	_box(at + Vector3(0, -size.y / 2.0 - 0.05, 0.07), Vector3(size.x + 0.2, 0.05, 0.16), "painted", Color("f7ecd6"))


func _disc(at: Vector3, radius: float, color: Color, glow := 0.0) -> MeshInstance3D:
	var disc := MeshInstance3D.new()
	disc.mesh = SphereMesh.new()
	disc.mesh.radius = radius
	disc.mesh.height = radius * 2.0
	disc.scale.z = 0.05
	disc.position = at
	disc.material_override = StandardMaterial3D.new()
	disc.material_override.albedo_color = color
	if glow > 0.0:
		disc.material_override.emission_enabled = true
		disc.material_override.emission = color
		disc.material_override.emission_energy_multiplier = glow
	stage.add_child(disc)
	return disc


## A flat cut-out standing up, `deep` thick.
func _cutout(points: PackedVector2Array, at: Vector3, deep: float, color: Color, glow := 0.0, turn := Vector3.ZERO) -> void:
	var shape := CSGPolygon3D.new()
	shape.polygon = points
	shape.depth = deep
	shape.position = at
	shape.rotation = turn
	shape.material = StandardMaterial3D.new()
	shape.material.albedo_color = color
	if glow > 0.0:
		shape.material.emission_enabled = true
		shape.material.emission = color
		shape.material.emission_energy_multiplier = glow
	stage.add_child(shape)


func _words(text: String, at: Vector3, size: float, color: Color, turn := Vector3.ZERO, edge := 0) -> void:
	var words := Label3D.new()
	words.text = text
	words.font = load("res://shared/ui/ui_look.gd").heading() if ResourceLoader.exists("res://shared/ui/ui_look.gd") else load(_ui_look()).heading()
	words.font_size = 160
	words.pixel_size = size / 160.0
	words.modulate = color
	words.outline_size = edge
	words.outline_modulate = Color("1d1838")
	words.position = at
	words.rotation = turn
	words.shaded = false
	stage.add_child(words)


func _ui_look() -> String:
	for info: Dictionary in ProjectSettings.get_global_class_list():
		if info["class"] == &"UiLook":
			return info["path"]
	return ""


func _balloon(at: Vector3, color: Color, size := 0.2) -> void:
	var look := StandardMaterial3D.new()
	look.albedo_color = color
	look.roughness = 0.15
	look.rim_enabled = true
	look.rim = 0.6
	var ball := MeshInstance3D.new()
	ball.mesh = SphereMesh.new()
	ball.mesh.radius = size
	ball.mesh.height = size * 2.4
	ball.position = at
	ball.material_override = look
	stage.add_child(ball)
	var knot := MeshInstance3D.new()
	knot.mesh = CylinderMesh.new()
	knot.mesh.top_radius = 0.005
	knot.mesh.bottom_radius = size * 0.17
	knot.mesh.height = size * 0.22
	knot.position = at + Vector3.DOWN * size * 1.25
	knot.material_override = look
	stage.add_child(knot)
	_line(at + Vector3.DOWN * size * 1.3, at + Vector3(0.05, -size * 1.3 - 0.75, 0.0), 0.006, Color("fff4dc"))


func _line(from: Vector3, to: Vector3, thick: float, color: Color) -> void:
	var line := MeshInstance3D.new()
	line.mesh = CylinderMesh.new()
	line.mesh.top_radius = thick
	line.mesh.bottom_radius = thick
	line.mesh.height = from.distance_to(to)
	line.material_override = StandardMaterial3D.new()
	line.material_override.albedo_color = color
	line.position = (from + to) / 2.0
	stage.add_child(line)
	var up := (to - from).normalized()
	var side := up.cross(Vector3.BACK if absf(up.z) < 0.9 else Vector3.UP).normalized()
	line.basis = Basis(side, up, side.cross(up))


func _stars(count: int, middle: Vector3, wide: float, high: float) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = 4
	for i in count:
		_disc(middle + Vector3(random.randf_range(-wide, wide), random.randf_range(0, high), 0), random.randf_range(0.04, 0.11), Color("fff6d8"), 1.5)


## The photo the burglars get, taken on this very stage first.
func _photo_of_shelf() -> ImageTexture:
	_new_stage(Vector2i(520, 440))
	_shelf_corner(true)
	_look(Vector3(0.35, 1.25, 2.6), Vector3(0, 0.98, 0.2), 33.0)
	for i in 12:
		await process_frame
	await RenderingServer.frame_post_draw
	var taken := ImageTexture.create_from_image(view.get_texture().get_image())
	_new_stage()
	return taken


func _shelf_corner(has_vase: bool) -> void:
	_room(Color("7fb7b0"), Color("92c7be"))
	_home("dresser", Vector3(0, 0, 0.32))
	_window(Vector3(-1.35, 1.65, 0.0))
	if has_vase:
		_item("vase", Vector3(-0.12, 0.93, 0.32), Vector3.ZERO, 1.25)
	_lamp(Vector3(1.2, 2.1, 1.7), Color("ffd59a"), 2.6, 6.0, true)
	env.ambient_light_energy = 0.75


func _photo(taken: Texture2D, at: Vector3, turn: Vector3, size: float) -> void:
	var card := Node3D.new()
	card.position = at
	card.rotation = turn
	card.scale = Vector3.ONE * size
	stage.add_child(card)
	for part: Array in [[Vector3(0, 0, 0), Vector2(1.0, 1.06), null], [Vector3(0, 0.07, 0.012), Vector2(0.86, 0.73), taken]]:
		var sheet := MeshInstance3D.new()
		sheet.mesh = BoxMesh.new() if part[2] == null else QuadMesh.new()
		sheet.mesh.size = Vector3(part[1].x, part[1].y, 0.02) if part[2] == null else part[1]
		sheet.position = part[0]
		sheet.material_override = StandardMaterial3D.new()
		sheet.material_override.albedo_color = Color("fff8e8") if part[2] == null else Color.WHITE
		if part[2]:
			sheet.material_override.albedo_texture = part[2]
			sheet.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		card.add_child(sheet)


# --- the eight pictures ---

func _classic() -> void:
	var taken: ImageTexture = await _photo_of_shelf()
	_shelf_corner(false)
	_guy("rookie", Vector3(1.05, 0, 1.0), -0.75, "", "sly", 0.0, true, false)
	_item("vase", Vector3(0.72, 0.74, 1.36), Vector3.ZERO, 1.25)
	_photo(taken, Vector3(-0.92, 1.12, 1.75), Vector3(-0.03, 0.24, 0.1), 0.8)
	_spot(Vector3(1.6, 2.8, 4.0), Vector3(0.6, 0.9, 0.9), Color("ffe9c4"), 5.0)
	_look(Vector3(0.0, 1.35, 4.5), Vector3(0.0, 1.0, 0.6), 27.0)


func _night_yard() -> void:
	_box(Vector3(0, -0.05, 0), Vector3(60, 0.1, 40), "grass", Color("4d8a55"))
	env.ambient_light_energy = 0.75
	_sun(Color("b9c8ff"), 0.9, Vector3(-0.8, 0.6, 0))
	_stars(40, Vector3(0, 3.5, -24), 17, 9)


func _moving() -> void:
	_night_yard()
	_box(Vector3(0, 0.0, 2.6), Vector3(60, 0.03, 2.6), "paving", Color("c0a48a"))
	_street("cottage", Vector3(-3.4, 0, -4.6), 0.12)
	_street("truck", Vector3(3.9, 0, -0.6), PI * 0.5 + 0.25, 0.9)
	_street("hedge", Vector3(0.6, 0, -1.4))
	_item("couch", Vector3(0, 0.62, 2.5), Vector3(0, 0, 0.07), 1.12)
	_guy("muscle", Vector3(-1.1, 0, 2.62), PI * 0.5 - 0.1, "hold", "happy", 1.2, true, false, 76)
	_guy("rookie", Vector3(1.1, 0, 2.62), -PI * 0.5 + 0.2, "hold", "scared", 1.2, true, false, 92)
	_spot(Vector3(-2, 4.5, 8), Vector3(0, 0.8, 2.3), Color("ffe2b4"), 9.0, 30)
	_look(Vector3(0.1, 1.5, 7.6), Vector3(0.05, 0.98, 1.0), 29.0)


func _witness() -> void:
	var taken: ImageTexture = await _photo_of_shelf()
	_room(Color("b78bc4"), Color("c49ad0"))
	_window(Vector3(0.1, 1.75, 0.0))
	_guy("professor", Vector3(-1.2, 0, 1.1), 0.55, "point", "sly", 0.0, false, false, 40)
	_photo(taken, Vector3(-1.5, 0.74, 1.72), Vector3(-0.1, 0.35, -0.1), 0.46)
	_guy("cat", Vector3(1.25, 0, 1.1), -0.5, "", "worried", 0.0, true)
	_item("goose", Vector3(1.05, 0.72, 1.52), Vector3(0, -0.4, 0), 1.2)
	var bubble := PackedVector2Array()
	for i in 40:
		bubble.append(Vector2(cos(TAU * i / 40.0) * 0.62, sin(TAU * i / 40.0) * 0.27))
	_cutout(bubble, Vector3(-0.12, 1.86, 1.2), 0.03, Color("fff8e8"), 0.3)
	_cutout(PackedVector2Array([Vector2(-0.5, -0.06), Vector2(-0.84, -0.42), Vector2(-0.22, -0.2)]), Vector3(-0.12, 1.86, 1.2), 0.03, Color("fff8e8"), 0.3)
	_words("LEFT!", Vector3(-0.12, 1.86, 1.23), 0.27, Color("d8342c"))
	_words("?", Vector3(1.86, 1.68, 1.3), 0.42, Color("ffd35c"), Vector3(0, 0, -0.2), 36)
	_words("?", Vector3(0.78, 1.42, 1.0), 0.28, Color("ffd35c"), Vector3(0, 0, 0.25), 30)
	_lamp(Vector3(0, 2.6, 2.4), Color("ffdcae"), 2.6, 7.0, true)
	_look(Vector3(0.0, 1.4, 5.6), Vector3(0.02, 1.2, 0.8), 25.5)


func _rush() -> void:
	_night_yard()
	env.background_color = Color("f0876a")
	env.ambient_light_color = Color("ffc9a4")
	_disc(Vector3(1.2, 4.6, -30), 3.6, Color("ffe07a"), 1.6)
	_box(Vector3(0, 0.0, 1.6), Vector3(60, 0.03, 2.4), "paving", Color("c9a184"))
	for i in 4:
		_street(["townhouse", "far_house", "manor", "far_house"][i], Vector3([-9.5, -2.8, 11.0, 4.6][i], 0, [-15.0, -17.0, -19.0, -16.0][i]), 0.1 * (i - 1))
	_item("clock", Vector3(-1.35, 0.02, 1.0), Vector3(0, 0.3, 0.06), 5.6)
	_guy("dot", Vector3(0.85, 0, 1.6), PI * 0.5 - 0.55, "", "scared", 4.6, true, false, 83)
	_item("radio", Vector3(1.2, 0.4, 1.95), Vector3(0, 0.7, 0), 1.0)
	for i in 4:
		_line(Vector3(-0.3 - 0.12 * i, 0.4 + 0.32 * i, 1.4), Vector3(0.38, 0.4 + 0.32 * i, 1.5), 0.014, Color("fff4dc"))
	_words("+20", Vector3(1.6, 1.62, 1.4), 0.42, Color("7dffb0"), Vector3(0, 0, 0.12), 40)
	_sun(Color("ffb27a"), 1.4, Vector3(-0.35, -2.5, 0))
	_spot(Vector3(1, 3.5, 7), Vector3(0, 0.8, 1.5), Color("ffe8cc"), 6.0, 32)
	_look(Vector3(0.1, 1.2, 6.2), Vector3(0.1, 1.02, 0.0), 27.0, 0.035)


func _chaos() -> void:
	_room(Color("4a4486"), Color("565097"), Color("7a5270"))
	_window(Vector3(-1.62, 1.62, 0.0), Vector2(1.1, 1.3))
	_cutout(PackedVector2Array([Vector2(0.06, 0.55), Vector2(0.3, 0.55), Vector2(0.14, 0.16), Vector2(0.32, 0.16), Vector2(-0.14, -0.55), Vector2(0.0, -0.04), Vector2(-0.17, -0.04)]), Vector3(-1.62, 1.6, 0.1), 0.04, Color("ffe25a"), 0.9)
	_guy("rookie", Vector3(-0.35, 0, 1.5), 0.12, "scared", "scared")
	_grandpa(Vector3(1.35, 0, 1.0), -0.65, true)
	for one: Array in [[Vector3(0.95, 1.95, 1.5), "ff6b57"], [Vector3(0.38, 1.72, 0.8), "5fdca4"], [Vector3(-0.95, 1.98, 0.6), "ffcf4d"], [Vector3(2.15, 1.55, 1.2), "ff8fc0"], [Vector3(-2.25, 1.15, 1.6), "6cb8ff"]]:
		_balloon(one[0], Color(one[1]))
	_street("goose_awake", Vector3(-1.3, 0, 2.0), 0.5, 1.0)
	_lamp(Vector3(-1.6, 1.8, 1.1), Color("9fb6ff"), 1.8, 4.5)
	_spot(Vector3(1.2, 3.2, 5.2), Vector3(0.1, 0.8, 1.2), Color("ffe0c0"), 6.0, 32)
	_look(Vector3(0.0, 1.3, 5.5), Vector3(0.0, 1.1, 0.8), 25.5, -0.06)


func _fright() -> void:
	_room(Color("2e3a63"), Color("354372"), Color("4a3a55"))
	env.ambient_light_energy = 0.28
	_window(Vector3(1.75, 1.75, 0.0), Vector2(0.95, 1.3))
	var ghost: Node3D = load("res://gameplay/ghost_model.gd").new()
	stage.add_child(ghost)
	ghost.position = Vector3(0.62, 0.12, 0.75)
	ghost.rotation.y = -0.3
	ghost.arms = 1.0
	ghost.mouth = 1.0
	for i in 90:
		ghost.animate(1.0 / 60.0)
	_guy("rookie", Vector3(-0.85, 0, 1.75), 0.35, "scared", "scared")
	_lamp(Vector3(0.6, 1.2, 1.7), Color("9fc4ff"), 2.4, 3.2)
	_spot(Vector3(-2.6, 2.6, 5.0), Vector3(-0.7, 0.9, 1.5), Color("ffdca8"), 7.0, 19)
	_look(Vector3(-0.1, 1.15, 5.4), Vector3(-0.02, 1.08, 0.8), 25.0, 0.05)


func _relaxed() -> void:
	_room(Color("5f86b8"), Color("6d94c4"))
	_window(Vector3(1.55, 1.8, 0.0))
	var bed := _home("bed", Vector3(-0.7, 0, 1.35), 0.55)
	var gus: Node3D = load("res://gameplay/sleeper.gd").new(bed, {"pajamas": Color(0.42, 0.6, 0.9)})
	stage.add_child(gus)
	for i in 40:
		gus.follow(0, 0.0, 1.0 / 60.0)
	_guy("acrobat", Vector3(1.35, 0, 1.3), -0.35, "dance", "happy", 0.0, false, false, 44)
	for i in 3:
		_words("Z", Vector3(-0.75 + 0.25 * i, 1.35 + 0.17 * i, 0.9), 0.2 + 0.08 * i, Color("ffd35c"), Vector3(0, 0, -0.15), 30)
	_lamp(Vector3(-2.0, 1.9, 1.8), Color("ffcf8e"), 3.0, 5.5, true)
	_spot(Vector3(2.5, 3.0, 5.0), Vector3(0.9, 0.9, 1.2), Color("ffe9cc"), 5.0, 30)
	_look(Vector3(0.1, 2.5, 5.2), Vector3(0.0, 0.95, 0.9), 27.0)


func _long() -> void:
	_night_yard()
	env.ambient_light_energy = 0.55
	_disc(Vector3(7.4, 9.2, -23), 1.9, Color("fff3c4"), 1.7)
	_box(Vector3(0, 0.0, 3.2), Vector3(70, 0.03, 4.4), "asphalt", Color("4b4f6b"))
	for i in 8:
		_box(Vector3(-14 + i * 4.0, 0.02, 3.2), Vector3(1.4, 0.02, 0.12), "", Color("f3e6cd"))
	var houses := ["lighthouse", "cottage", "mansion", "townhouse", "manor"]
	for i in houses.size():
		_street(houses[i], Vector3([-12.5, -6.6, 1.2, 8.2, 14.6][i], 0, [-5.5, -4.5, -8.0, -5.2, -7.0][i]), [0.2, 0.12, 0.0, -0.1, -0.2][i])
	for x: float in [-9.4, -3.0, 4.6, 10.8]:
		_street("lamp_post", Vector3(x, 0, 0.7))
		_lamp(Vector3(x, 2.9, 1.2), Color("ffc978"), 2.2, 6.0)
	_street("truck", Vector3(-0.8, 0, 3.6), 0.0, 1.0)
	_lamp(Vector3(-0.5, 3.4, 8.0), Color("ffe2ba"), 5.0, 9.0)
	_look(Vector3(0.4, 3.1, 19.0), Vector3(0.6, 3.15, 0.0), 27.0)


## The day is written on the calendar by the card itself, at ModeCard.DAY.
func _daily() -> void:
	_room(Color("d9a35c"), Color("e2b06b"))
	_window(Vector3(-1.95, 1.75, 0.0))
	_box(Vector3(0.0, 1.32, 0.09), Vector3(1.28, 1.42, 0.1), "", Color("fff8e8"))
	_box(Vector3(0.0, 1.87, 0.11), Vector3(1.32, 0.36, 0.12), "", Color("cf3a30"))
	for x: float in [-0.38, 0.38]:
		_line(Vector3(x, 1.9, 0.19), Vector3(x, 2.14, 0.16), 0.03, Color("d9dee8"))
	_words("TODAY", Vector3(0, 1.86, 0.18), 0.2, Color("fff8e8"))
	_guy("baker", Vector3(-1.22, 0, 1.0), 0.4, "cheer", "happy")
	_item("trophy", Vector3(1.35, 0.93, 0.5), Vector3(0, -0.3, 0), 1.7)
	_home("side_table", Vector3(1.35, 0, 0.5), 0.0, 1.45)
	_lamp(Vector3(0.6, 2.5, 2.4), Color("ffe3b8"), 2.8, 7.0, true)
	_look(Vector3(0.0, 1.3, 5.2), Vector3(0.0, 1.13, 0.4), 24.5)
	print("day at ", camera.unproject_position(Vector3(0, 1.15, 0.15)) / Vector2(SIZE * 2), " paper ", camera.unproject_position(Vector3(0.64, 1.69, 0.15)) / Vector2(SIZE * 2))
