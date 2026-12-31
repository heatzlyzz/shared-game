extends "res://world/street/street_decor.gd"
## The same roundabout high up in the snow: a frozen pond, cocoa, cabins, a cable car and real mountains.

const ALPINE_SHOPS := [["alp_socks", -1, 34.8, "WARM SOCKS (BOTH FEET)"], ["alp_mitten", 1, 34.8, "THE SOGGY MITTEN"], ["alp_skis", -1, 43.2, "SKIS, SLIGHTLY BENT"], ["alp_fondue", 1, 43.2, "FONDUE & FOND FAREWELLS"], ["alp_snow", -1, 51.6, "SNOW (USED)"], ["alp_barber", 1, 51.6, "GRANDMA'S BARBER"]]
## What the boards on the side walls say: side, metres along the street, how far from the shop's middle, lines of [words, height, size].
const BILLBOARDS := [[-1, 31.23, 0.3, [["BUY ONE SOCK,", 4.2, 0.0042], ["GET ONE WARM FOOT", 3.7, 0.0036]]], [1, 31.25, 0.4, [["HAVE YOU SEEN", 3.58, 0.0036], ["THE OTHER MITTEN?", 3.13, 0.0034]]],
	[1, 39.63, 0.1, [["STAY FOR DINNER.", 3.53, 0.0042], ["(you are stuck to it)", 3.03, 0.0032]]], [-1, 48.09, -0.3, [["LAST YEAR'S SNOW", 3.68, 0.0038], ["only one careful owner", 3.2, 0.0029]]], [1, 48.03, -0.2, [["ONE HAIRCUT", 4.33, 0.0048], ["since 1952", 3.83, 0.0038]]]]
const NOTICES := [["LOST\nSNOWMAN\nLast seen: melting", Color("cfe4f2")], ["YODEL CLUB\nTuesday 5 a.m.\nSorry again.", Color("f3e2b0")], ["TOTALLY\nNORMAL\nMOVERS", Color("f0b9a4")], ["AVALANCHE\nWATCH\n(gone skiing)", Color("c3d3ee")]]
## The two ends of the cable car.
const CABLE := [Vector3(-46.0, 5.0, -30.0), Vector3(1.0, 9.12, -27.5), Vector3(40.0, 17.0, -52.0), Vector3(66.0, 34.0, -92.0)]


## Benches round the pond, and the cocoa stand where the sixth house would be.
func _add_green() -> void:
	for angle: float in [PI * 0.5, PI * 1.5, PI]:
		var at := Vector3(sin(angle), 0, cos(angle)) * 4.95
		_set.piece("bench", at, angle + PI)
		_set.wall_box(at + Vector3.UP * 0.4, Vector3(1.8, 0.8, 0.7), angle)
	for i: float in [2.5, 3.5]:
		var angle := TAU / 6.0 * i - 0.05
		var at := Vector3(sin(angle), 0, cos(angle)) * 13.25
		_set.piece("bench", at, angle + PI)
		_set.wall_box(at + Vector3.UP * 0.4, Vector3(1.8, 0.8, 0.7), angle)
	var stand := Vector3(0, 0, -16.2)
	_set.piece("cocoa_stand", stand, 0.0, 1.25)
	_set.wall_box(stand + Vector3.UP, Vector3(2.9, 2.4, 1.6), 0.0)
	_lamp(stand + Vector3(0, 2.3, 1.0), 2.4, 6.0)
	# made room for the Christmas tree, and turned its back on nobody
	var goose := Vector3(-6.3, 0, -15.4)
	_set.piece("ice_goose", goose, 0.35)
	_set.wall_cylinder(goose, 0.8, 1.6)
	_text_on("HOT COCOA", stand + Vector3(0, 0.98, 0.76), 0.0, 0.0042, Color(1.0, 0.95, 0.8))
	_text_on("(grandma's recipe)", stand + Vector3(0, 0.66, 0.76), 0.0, 0.0021, Color(1.0, 0.95, 0.85))
	for thing: Array in [["snowman", Vector3(-3.0, 0, -14.6), 0.5, 1.0], ["snowman_spy", Vector3(3.4, 0, -15.0), -0.6, 1.0], ["sled", Vector3(5.2, 0, -16.6), 0.9, 1.0], ["snow_heap", Vector3(-4.6, 0, -17.0), 0.3, 1.3]]:
		_set.piece(thing[0], thing[1], thing[2], thing[3])
		_set.wall_cylinder(thing[1], 0.45, 1.4)
	for i in 26: # heaps where the plough went
		var angle := TAU / 26.0 * (i + 0.5)
		var aside := absf(sin(angle * 3.0)) # keeps the paths to the doors free
		if aside > 0.55 and cos(angle) < 0.9:
			_set.piece("snow_heap", Vector3(sin(angle), 0, cos(angle)) * 12.75, _random.randf() * TAU, _random.randf_range(0.45, 0.8))


func _add_corner() -> void:
	_add_board(NOTICES)
	_set.piece("post_box", Vector3(-4.65, 0, 15.6), PI / 2.0)
	_set.wall_cylinder(Vector3(-4.65, 0, 15.6), 0.3, 1.3)
	_set.piece("street_sign", Vector3(-3.35, 0, 11.1), 0.12)
	_set.wall_cylinder(Vector3(-3.35, 0, 11.1), 0.1, 2.6)
	for back: float in [0.0, PI]:
		_text_on("MITTEN PEAK", Vector3(-3.35, 2.28, 11.1) + Vector3(0.6, 0, 0.05 if back == 0.0 else -0.05).rotated(Vector3.UP, 0.12), 0.12 + back, 0.0019, Color(0.1, 0.25, 0.18))
	for at in [Vector3(3.15, 0, 16.4), Vector3(3.25, 0, 14.9), Vector3(6.4, 0, 14.6)]:
		_set.piece("cone", at, at.x)
		_set.wall_cylinder(at, 0.2, 0.7)
	for thing: Array in [["nutcracker", Vector3(-5.2, 0, 18.6), 1.2, 1.0], ["logs", Vector3(-5.6, 0, 20.6), 1.5, 1.0]]:
		_set.piece(thing[0], thing[1], thing[2], thing[3])
		_set.wall_cylinder(thing[1], 0.6, 1.5)


## Six shops with a hat of their own along the road down to the valley.
func _add_high_street() -> void:
	for shop: Array in ALPINE_SHOPS:
		var side: int = shop[1]
		_shop(shop[0], side, shop[2])
		_text_on(shop[3], Vector3(side * 4.88, 3.19, shop[2]), -side * PI / 2.0, 0.0062, Color(1.0, 0.92, 0.72))
	for board: Array in BILLBOARDS:
		for line: Array in board[3]:
			_text_on(line[0], Vector3(board[0] * (8.4 + board[2]), line[1], board[1] - 0.03), PI, line[2], Color(0.32, 0.12, 0.12))
	_add_globe(Vector3(-9.1, 7.35, 51.6))
	for z: float in [30.2, 38.5, 46.6]:
		for side: float in [-1.0, 1.0]:
			_set.piece("lamp_post", Vector3(side * 3.75, 0, z), 0.0)
		_lamp(Vector3(0, 3.6, z), 3.2, 11.0)
	_bunting(Vector3(-5.0, 4.2, 32.0), Vector3(5.0, 4.3, 32.6))
	_bunting(Vector3(5.0, 4.3, 32.6), Vector3(-5.0, 4.4, 40.4))
	_bunting(Vector3(-5.0, 4.4, 40.4), Vector3(5.0, 4.3, 44.8))
	_bunting(Vector3(-4.85, 3.35, 11.0), Vector3(-7.4, 5.2, 24.5))


## Glass over the tiny shop on the roof of SNOW (USED).
func _add_globe(at: Vector3) -> void:
	var glass := StandardMaterial3D.new()
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.albedo_color = Color(0.7, 0.88, 1.0, 0.16)
	glass.roughness = 0.05
	glass.rim_enabled = true
	glass.rim = 1.0
	var ball := MeshInstance3D.new()
	ball.mesh = SphereMesh.new()
	ball.mesh.radius = 1.9
	ball.mesh.height = 3.8
	ball.mesh.material = glass
	ball.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ball.position = at
	_set.add_child(ball)


func _add_neighbours() -> void:
	for i in 18:
		var angle := 0.42 + (TAU - 0.84) / 17.0 * i
		var at := Vector3(sin(angle), 0, cos(angle)) * _random.randf_range(38.0, 60.0)
		if absf(at.x) < 14.0 and at.z > 0.0 or absf(at.z) < 14.0 or Vector2(at.x, at.z + 30.0).length() < 9.0:
			continue
		StreetSet.keep_cheap(_set.piece("cabin", at, angle + PI + _random.randf_range(-0.7, 0.7), _random.randf_range(1.0, 1.4)))
	StreetSet.keep_cheap(_set.piece("church", Vector3(sin(2.2), 0, cos(2.2)) * 54.0, 2.2 + PI, 1.25))
	for i in range(1, CABLE.size() - 1):
		var foot: Vector3 = CABLE[i] - Vector3.UP * 9.12
		var way: Vector3 = CABLE[i + 1] - CABLE[i - 1]
		_set.piece("pylon", foot, atan2(way.x, way.z))
		_set.wall_cylinder(foot, 0.8, 4.0)
	for side: float in [-1.0, 1.0]:
		for i in CABLE.size() - 1:
			_wire(cable_point(i, side), cable_point(i + 1, side), 0.0)


## Where the cable hangs on a pylon, going up on one side and down on the other.
static func cable_point(index: int, side: float) -> Vector3:
	var way: Vector3 = CABLE[mini(index + 1, CABLE.size() - 1)] - CABLE[maxi(index - 1, 0)]
	return CABLE[index] + Vector3(side * 1.95, 0, 0).rotated(Vector3.UP, atan2(way.x, way.z))


## Two rings of jagged peaks, white on top, with a soft foot of forest.
func _add_hills() -> void:
	super()
	var peaks := ShaderMaterial.new()
	peaks.shader = preload("res://world/street/peaks.gdshader")
	for layer in 2:
		var radius: float = [118.0, 165.0][layer]
		var tall: float = [46.0, 88.0][layer]
		var tool := SurfaceTool.new()
		tool.begin(Mesh.PRIMITIVE_TRIANGLES)
		tool.set_smooth_group(-1)
		var steps := 150
		var rows := 7
		var heights := func(i: int, j: int) -> Vector3:
			var a := TAU * (i % steps) / steps
			var up := j / float(rows)
			var ridge := 0.45 + 0.3 * absf(sin(a * 4.5 + layer * 1.3)) + 0.2 * absf(sin(a * 11.0 + layer * 2.0)) + 0.1 * absf(sin(a * 23.0 + 1.0))
			var rough := sin(i % steps * 12.9898 + j * 78.233 + layer * 37.0) * 43758.5453
			rough = (rough - floorf(rough) - 0.5) * (1.0 if j > 0 and j < rows else 0.0)
			var out := radius + up * tall * 0.75 + rough * 5.0
			return Vector3(sin(a) * out, pow(up, 1.25) * tall * ridge + rough * 3.0 - 1.0, cos(a) * out)
		for i in steps:
			for j in rows:
				var c := [heights.call(i, j), heights.call(i + 1, j), heights.call(i + 1, j + 1), heights.call(i, j + 1)]
				for v: int in [0, 1, 2, 0, 2, 3]:
					tool.set_uv(Vector2(float(layer), (j + (1 if v >= 2 else 0)) / float(rows)))
					tool.add_vertex(c[v])
		tool.generate_normals()
		var range_ := MeshInstance3D.new()
		range_.mesh = tool.commit()
		range_.material_override = peaks
		range_.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(range_)


## No grass up here, only a few tips that look out of the snow.
func _add_grass() -> void:
	var model: Node = load(StreetSet.MODELS % "tuft").instantiate()
	var tuft: Mesh = model.find_children("*", "MeshInstance3D", true, false)[0].mesh
	model.free()
	var straw := ShaderMaterial.new()
	straw.shader = preload("res://world/street/foliage.gdshader")
	straw.set_shader_parameter("color", Color(0.62, 0.55, 0.36))
	straw.set_shader_parameter("strength", 0.12)
	var spots: Array[Transform3D] = []
	for i in 420:
		var a := _random.randf() * TAU
		var at := Vector3(sin(a), 0, cos(a)) * sqrt(_random.randf_range(13.2 * 13.2, 27.0 * 27.0))
		if _is_lawn(at):
			spots.append(Transform3D(Basis(Vector3.UP, a).scaled(Vector3.ONE * _random.randf_range(0.6, 1.1)), at + Vector3.DOWN * 0.04))
	_many(tuft, spots, straw)


func _is_lawn(at: Vector3) -> bool:
	if at.z < -12.0 and absf(at.x) < 6.0:
		return false
	return super(at)
