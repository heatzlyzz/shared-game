extends "res://world/street/street_decor.gd"
## Soggy Bottom: a crooked little harbor. Piers instead of a roundabout, and the houses float, stand on legs, or used to dive.

const WATER := preload("res://world/street/harbor_water.gdshader")
const QUAY := preload("res://world/street/harbor_quay.gdshader")
const SEA := -1.0
## The edge of the quay.
const SHORE := 9.0
## Where one can walk over the water: x, z, width, depth, boards across (true) or along.
const PIERS := [[-2.5, -10.0, 5.0, 19.0, true], [-7.4, -4.6, 4.9, 3.2, false], [-7.0, -14.5, 14.0, 4.5, true], [2.5, -5.0, 5.4, 4.0, false], [7.1, -5.0, 1.6, 14.0, true], [-17.0, 1.5, 2.2, 7.5, true]]
const HARBOR_SHOPS := [["har_bait", -1, 31.0, "WORM WELCOME"], ["har_anchor", 1, 33.4, "ANCHORS AWAY  (SALE)"], ["har_chips", -1, 38.2, "THE CODFATHER"], ["har_knots", 1, 40.6, "KNOT A SHOP"], ["har_anchor", -1, 45.4, "SHIP HAPPENS"], ["har_bait", 1, 47.8, "MASTER BAITS & CO."]]
const LETTERS := [["LOST:\none toupee\n(ginger)\n-the captain", Color("f2e6c4")], ["FOR SALE:\nboat. Slightly\nunder water.", Color("cfe3ea")], ["SWIMMING\nLESSONS\nfor fish", Color("f3cfc4")], ["TIDE TABLE\nin, out,\nin, out", Color("e9e2b8")]]
const LANTERNS := [Vector3(-2.2, 0, 6.2), Vector3(2.2, 0, 1.6), Vector3(-2.2, 0, -6.6), Vector3(-6.6, 0, -10.4), Vector3(6.6, 0, -10.4), Vector3(8.4, 0, 3.4), Vector3(-5.2, 0, -4.35), Vector3(-15.2, 0, 4.0)]


func _ready() -> void:
	_set = get_parent()
	_random.seed = 33
	_add_water()
	_add_quay()
	for pier: Array in PIERS:
		_add_pier(pier)
	_add_edges()
	for at: Vector3 in LANTERNS:
		_set.piece("pier_lantern", at, 0.0 if at.x < 0.0 else PI)
		_set.wall_cylinder(at, 0.14, 2.4)
		_lamp(at + Vector3(0.45 if at.x < 0.0 else -0.45, 2.55, 0), 2.6, 7.5)
	_add_clutter()
	_add_corner()
	_add_burglar_shop()
	_add_high_street()
	_add_hills()
	_add_lights()


func _add_water() -> void:
	var sea := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(420, 260)
	plane.subdivide_width = 90
	plane.subdivide_depth = 60
	sea.mesh = plane
	sea.position = Vector3(0, SEA, SHORE - 130.0)
	var paint := ShaderMaterial.new()
	paint.shader = WATER
	var waves := NoiseTexture2D.new()
	waves.width = 256
	waves.height = 256
	waves.seamless = true
	waves.as_normal_map = true
	waves.bump_strength = 6.0
	waves.noise = FastNoiseLite.new()
	waves.noise.seed = 4
	waves.noise.frequency = 0.018
	paint.set_shader_parameter("ripples", waves)
	sea.material_override = paint
	sea.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(sea)


func _add_quay() -> void:
	var land := MeshInstance3D.new()
	land.mesh = BoxMesh.new()
	land.mesh.size = Vector3(260, 4, 130)
	land.position = Vector3(0, -2, SHORE + 65.0)
	land.material_override = ShaderMaterial.new()
	land.material_override.shader = QUAY
	land.material_override.set_shader_parameter("stone_c", load(Textures.DIR % ["concrete", "c"]))
	add_child(land)
	_set.wall_box(Vector3(0, -0.5, SHORE + 65.0), Vector3(260, 1, 130), 0.0)


## Boards that are not quite the same length, on posts that go down into the dark.
func _add_pier(pier: Array) -> void:
	var from := Vector2(pier[0], pier[1])
	var size := Vector2(pier[2], pier[3])
	_set.wall_box(Vector3(from.x + size.x / 2.0, -0.25, from.y + size.y / 2.0), Vector3(size.x, 0.5, size.y), 0.0)
	var long := size.y if pier[4] else size.x
	var wide := size.x if pier[4] else size.y
	var count := roundi(long / 0.29)
	var groups: Array = [[], [], []]
	for i in count:
		var along := (i + 0.5) * long / count
		var width := wide + _random.randf_range(-0.02, 0.22)
		var turned := Basis.from_euler(Vector3(_random.randf_range(-0.012, 0.012), (0.0 if pier[4] else PI / 2.0) + _random.randf_range(-0.012, 0.012), _random.randf_range(-0.006, 0.006)))
		var at := Vector3(from.x + size.x / 2.0, -0.045 + _random.randf_range(-0.012, 0.0), from.y + along) if pier[4] else Vector3(from.x + along, -0.045 + _random.randf_range(-0.012, 0.0), from.y + size.y / 2.0)
		groups[_random.randi() % 3].append(Transform3D(turned.scaled_local(Vector3(width, 0.085, long / count - 0.022)), at))
	var board := BoxMesh.new()
	for k in 3:
		_many(board, _transforms(groups[k]), Textures.make("wood", [Color(0.44, 0.37, 0.32), Color(0.53, 0.44, 0.35), Color(0.36, 0.33, 0.34)][k]))
	# beams under it
	for side: float in [-0.4, 0.4]:
		var beam := MeshInstance3D.new()
		beam.mesh = board
		beam.scale = Vector3(0.22, 0.24, long) if pier[4] else Vector3(long, 0.24, 0.22)
		beam.position = Vector3(from.x + size.x / 2.0 + (side * wide if pier[4] else 0.0), -0.21, from.y + size.y / 2.0 + (0.0 if pier[4] else side * wide))
		beam.material_override = Textures.make("wood", Color(0.24, 0.2, 0.2))
		add_child(beam)
	var posts: Array[Transform3D] = []
	var steps := maxi(1, roundi(long / 3.4))
	for i in steps + 1:
		for side: float in [-0.5, 0.5]:
			var along := lerpf(0.2, long - 0.2, i / float(steps))
			var at := Vector3(from.x + size.x / 2.0 + side * (wide + 0.12), 0, from.y + along) if pier[4] else Vector3(from.x + along, 0, from.y + size.y / 2.0 + side * (wide + 0.12))
			# Nothing in the way where two piers meet, or on land.
			if at.z > SHORE - 0.3 or PIERS.any(func(o): return o != pier and Rect2(o[0], o[1], o[2], o[3]).grow(0.05).has_point(Vector2(at.x, at.z))):
				continue
			posts.append(Transform3D(Basis.from_euler(Vector3(_random.randf_range(-0.05, 0.05), _random.randf() * TAU, _random.randf_range(-0.05, 0.05))), at))
	_set.crowd("pile", posts)


func _transforms(list: Array) -> Array[Transform3D]:
	var out: Array[Transform3D] = []
	out.assign(list)
	return out


static func can_stand(at: Vector2) -> bool:
	if at.y > SHORE and at.y < 27.4 and absf(at.x) < 20.0:
		return true
	return PIERS.any(func(pier): return Rect2(pier[0], pier[1], pier[2], pier[3]).has_point(at))


## Invisible walls wherever the floor ends, joined to long ones.
func _add_edges() -> void:
	const STEP := 0.1
	for is_across: bool in [true, false]:
		var lines := {}
		for i in range(-210, 211):
			for j in range(-160, 281):
				var at := Vector2(i + 0.5, j + 0.5) * STEP
				var next := at + (Vector2(0, STEP) if is_across else Vector2(STEP, 0))
				if can_stand(at) != can_stand(next):
					lines.get_or_add(j if is_across else i, []).append(i if is_across else j)
		for line: int in lines:
			var start: int = lines[line][0]
			var last := start
			for k: int in lines[line].slice(1) + [100000]:
				if k != last + 1:
					var middle := (start + last + 1) * 0.5 * STEP
					var long := (last + 1 - start) * STEP + 0.2
					var place := (line + 1) * STEP
					if is_across:
						_set.wall_box(Vector3(middle, 1.5, place), Vector3(long, 3.0, 0.12), 0.0)
					else:
						_set.wall_box(Vector3(place, 1.5, middle), Vector3(0.12, 3.0, long), 0.0)
					start = k
				last = k


func _add_clutter() -> void:
	# [model, place, turn in degrees, wall radius]
	for thing: Array in [["captain", Vector3(-5.6, 0, 12.2), 20.0, 0.9], ["net_rack", Vector3(-10.5, 0, 11.2), 8.0, 0.0], ["fish_crates", Vector3(-4.4, 0, 9.9), 25.0, 0.6], ["barrels", Vector3(11.4, 0, 13.6), 10.0, 1.0],
			["net_hut", Vector3(-15.2, 0, 13.4), 78.0, 1.6], ["net_hut", Vector3(-15.6, 0, 16.1), 96.0, 1.6], ["net_hut", Vector3(14.8, 0, 15.4), -82.0, 1.6], ["crane", Vector3(12.0, 0, 10.6), 100.0, 1.1], ["fish_crates", Vector3(10.0, 0, 12.4), -40.0, 0.7],
			["bollard", Vector3(-3.6, 0, 9.5), 0.0, 0.3], ["bollard", Vector3(3.5, 0, 9.5), 40.0, 0.3], ["bollard", Vector3(-12.2, 0, 9.5), 0.0, 0.3], ["bollard", Vector3(-2.15, 0, -2.0), 0.0, 0.25], ["barrels", Vector3(-6.2, 0, -13.6), 40.0, 0.6], ["fish_crates", Vector3(6.0, 0, -13.3), 15.0, 0.6],
			["net_rack", Vector3(16.8, 0, 11.6), -12.0, 0.0], ["fish_crates", Vector3(1.75, 0, 4.3), 80.0, 0.5], ["barrels", Vector3(8.2, 0, -10.0), 0.0, 0.4]]:
		_set.piece(thing[0], thing[1], deg_to_rad(thing[2]))
		if thing[3] > 0.0:
			_set.wall_cylinder(thing[1], thing[3], 1.6)
		else:
			_set.wall_box(thing[1] + Vector3.UP, Vector3(3.3, 2.0, 1.1), deg_to_rad(thing[2]))
	_set.piece("welcome_arch", Vector3(0, 0, 9.15), 0.0)
	for side: float in [-2.76, 2.76]:
		_set.wall_cylinder(Vector3(side, 0, 9.15), 0.22, 3.0)
	for back: float in [0.0, PI]:
		_text_on("SOGGY BOTTOM", Vector3(0, 3.68, 9.15 + (0.1 if back == 0.0 else -0.09)), back, 0.0068, Color(1.0, 0.92, 0.7))
		_text_on("bring a towel", Vector3(0, 3.33, 9.15 + (0.1 if back == 0.0 else -0.09)), back, 0.0026, Color(1.0, 0.86, 0.6))
		get_child(-1).font = UiLook.heading()
		get_child(-2).font = UiLook.heading()
	var stall := _set.piece("kiosk", Vector3(-11.2, 0, 21.6), 2.45)
	_set.wall_cylinder(Vector3(-11.2, 0, 21.6), 1.35, 2.6)
	_lamp(Vector3(-11.2, 1.95, 21.6) + Vector3(sin(2.45), 0, cos(2.45)) * 1.5, 1.5, 4.5)
	var words := _label("YESTERDAY'S CATCH", 0.0026, Color(0.62, 0.12, 0.1))
	words.font = UiLook.heading()
	words.position = Vector3(0, 2.42, 1.5)
	words.rotation.x = deg_to_rad(-14.0)
	words.reparent(stall, false)
	_set.piece("washing", Vector3(-16.3, 0, 19.7), 0.32)
	for x: float in [-3.5, 3.5]:
		var at := Vector3(-16.3, 0, 19.7) + Vector3(x, 0, 0).rotated(Vector3.UP, 0.32)
		_set.piece("pile", at + Vector3.UP * 3.6, 0.0)
		_set.wall_cylinder(at, 0.2, 3.0)
	_set.piece("rowboat", Vector3(10.6, 0.32, 20.2), 0.5)
	_set.wall_box(Vector3(10.6, 0.5, 20.2), Vector3(3.9, 1.0, 1.8), 0.5)
	for bench: Array in [[Vector3(-8.2, 0, 13.0), PI], [Vector3(8.6, 0, 11.0), PI], [Vector3(-1.9, 0, -13.7), 0.0]]:
		_set.piece("bench", bench[0], bench[1])
		_set.wall_box(bench[0] + Vector3.UP * 0.4, Vector3(1.8, 0.8, 0.7), bench[1])


func _add_corner() -> void:
	_add_board(LETTERS, Vector3(-5.4, 0, 18.0))
	_set.piece("post_box", Vector3(-4.65, 0, 15.6), PI / 2.0)
	_set.wall_cylinder(Vector3(-4.65, 0, 15.6), 0.3, 1.3)
	for at in [Vector3(3.15, 0, 16.4), Vector3(3.25, 0, 14.9), Vector3(6.4, 0, 14.6)]:
		_set.piece("cone", at, at.x)
		_set.wall_cylinder(at, 0.2, 0.7)
	for at: Vector3 in [Vector3(-3.6, 0, 20.0), Vector3(-12.0, 0, 20.5), Vector3(13.4, 0, 19.5), Vector3(6.7, 0, 10.0)]:
		_set.piece("lamp_post", at, 0.0)
		_set.wall_cylinder(at, 0.16, 3.0)
		_lamp(at + Vector3.UP * 3.2, 3.0, 9.0)


func _add_high_street() -> void:
	for shop: Array in HARBOR_SHOPS:
		var side: int = shop[1]
		_shop(shop[0], side, shop[2])
		_text_on(shop[3], Vector3(side * 4.88, 3.17, shop[2]), -side * PI / 2.0, 0.006, Color(1.0, 0.92, 0.72))
	# Tall crooked neighbours close the quay on both sides.
	for spot_: Array in [[-10.5, 26.5, 0.0], [-17.5, 26.8, 0.06], [-24.5, 24.0, 0.5], [17.5, 26.6, -0.05], [24.5, 23.6, -0.5], [-31.0, 17.5, 0.9], [31.0, 17.0, -0.9], [-34.0, 9.6, 1.4], [34.5, 9.0, -1.4]]:
		var model: String = ["har_chips", "har_knots", "har_bait", "har_anchor"][absi(roundi(spot_[0])) % 4]
		var house := _set.piece(model, Vector3(spot_[0], 0, spot_[1] + 4.2), PI + spot_[2])
		StreetSet.keep_cheap(house)
	_bunting(Vector3(-5.0, 4.2, 30.4), Vector3(5.0, 4.3, 31.6))
	_bunting(Vector3(5.0, 4.3, 36.6), Vector3(-5.0, 4.4, 41.4))
	_lamp(Vector3(0, 3.6, 31.0), 3.2, 11.0)
	_lamp(Vector3(0, 3.6, 40.0), 3.2, 11.0)


## Strings of bulbs along the main pier.
func _add_lights() -> void:
	var bulbs: Array[Transform3D] = []
	for line: Array in [[Vector3(-2.7, 4.3, 9.15), Vector3(-12.0, 3.9, 20.5)], [Vector3(2.7, 4.3, 9.15), Vector3(13.4, 3.9, 19.5)], [Vector3(-3.6, 3.9, 20.0), Vector3(2.7, 4.3, 9.15)]]:
		_wire(line[0], line[1], 0.9)
		var many := int(line[0].distance_to(line[1]) / 0.6)
		for k in many:
			var t := (k + 0.5) / many
			bulbs.append(Transform3D(Basis.IDENTITY, line[0].lerp(line[1], t) + Vector3.DOWN * (3.6 * t * (1.0 - t) + 0.09)))
	var posts := [Vector3(-2.3, 3.9, 9.1), Vector3(2.35, 2.75, 1.6), Vector3(-2.35, 2.75, -6.6), Vector3(6.4, 2.75, -10.4)]
	for i in posts.size() - 1:
		_wire(posts[i], posts[i + 1], 0.55)
		var count := int(posts[i].distance_to(posts[i + 1]) / 0.6)
		for k in count:
			var t := (k + 0.5) / count
			bulbs.append(Transform3D(Basis.IDENTITY, posts[i].lerp(posts[i + 1], t) + Vector3.DOWN * (2.2 * t * (1.0 - t) + 0.09)))
	var dot := SphereMesh.new()
	dot.radius = 0.06
	dot.height = 0.15
	dot.radial_segments = 8
	dot.rings = 5
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.albedo_color = Color(2.3, 1.5, 0.6)
	_many(dot, bulbs, glow)


## Cliffs on both sides, and open sea in the middle.
func _hill_height(way: float) -> float:
	return smoothstep(-0.55, 0.35, cos(way) + 0.25 * absf(sin(way)) - 0.05)
