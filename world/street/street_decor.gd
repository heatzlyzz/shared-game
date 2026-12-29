extends Node3D
## Everything that stands around: gardens that tell something about their owner, the green, the high street, hills.

## Which fence each house has.
const FENCES := {"cottage": "fence_picket", "townhouse": "fence_iron", "manor": "fence_stone", "lighthouse": "fence_rope", "mansion": "fence_gold",
	"chalet": "fence_log", "toyworks": "fence_log", "igloo": "fence_log", "observatory": "fence_log"}
## [model, metres to the right of the door as seen from the road's middle, metres from the middle, turn in degrees, wall radius]
const GARDENS := {
	"cottage": [["gnome", -1.75, 14.7, 15.0, 0.2], ["gnome_spy", 4.75, 13.8, 20.0, 0.2], ["logs", -5.6, 17.6, 25.0, 0.7], ["daisies", 5.4, 14.9, 0.0, 0.0], ["daisies", -4.9, 14.6, 90.0, 0.0]],
	"lighthouse": [["boat", -5.0, 15.1, 65.0, 0.9], ["anchor", 1.95, 15.0, -20.0, 0.3], ["lobster_pot", -1.95, 15.3, 15.0, 0.4], ["rocks", 6.1, 15.2, 0.0, 0.5], ["daisies", 4.9, 14.6, 0.0, 0.0]],
	"mansion": [["flamingo", -4.75, 13.7, 30.0, 0.25], ["flamingo", -5.35, 14.0, -15.0, 0.25], ["flamingo", -5.0, 14.4, 80.0, 0.25], ["bust", 5.0, 13.9, -12.0, 0.45], ["urn", -1.55, 13.3, 0.0, 0.25], ["urn", 1.35, 13.0, 0.0, 0.25], ["golden_toilet", 6.6, 13.5, -25.0, 0.35]],
	"manor": [["warning_sign", -1.8, 13.4, 12.0, 0.35], ["topiary_goose", 5.2, 14.4, 35.0, 0.35], ["topiary_goose", -5.4, 15.3, -35.0, 0.35], ["daisies", 6.2, 15.2, 0.0, 0.0]],
	"townhouse": [["bicycle", 4.2, 16.1, 78.0, 0.5], ["parcels", -1.8, 15.7, 10.0, 0.45], ["laundry", -5.7, 17.4, 20.0, 0.0], ["daisies", 5.0, 14.5, 0.0, 0.0]],
	"chalet": [["skis", -1.9, 15.6, 8.0, 0.6], ["snowman", 4.8, 14.4, -15.0, 0.5], ["logs", -5.4, 17.3, 25.0, 0.7], ["sled", 5.6, 15.8, 60.0, 0.4]],
	"toyworks": [["parcels", 5.2, 15.0, 15.0, 0.45], ["sled", -5.6, 14.6, 30.0, 0.4]],
	"igloo": [["snowman_spy", 4.3, 13.9, 25.0, 0.5], ["lobster_pot", -2.0, 14.6, 15.0, 0.4], ["boat", -5.4, 15.4, 75.0, 0.9], ["snowman", 5.6, 15.4, -30.0, 0.5]],
	"observatory": [["bust", -4.6, 13.9, 14.0, 0.45], ["snowman", 4.8, 14.2, -20.0, 0.5], ["urn", -1.55, 14.2, 0.0, 0.25], ["urn", 1.55, 14.2, 0.0, 0.25]],
}
## Between the houses: [model, which gap, metres to the right, metres from the middle, turn in degrees, wall size].
const GAPS := {
	"snooze": [["duck_pond", 2, -1.9, 20.0, 0.0, Vector2(3.2, 2.5)], ["shed", 3, -1.8, 22.2, 12.0, Vector2(2.6, 2.2)], ["sunflowers", 0, -1.6, 21.0, 0.0, Vector2(2.4, 0.5)], ["sunflowers", 4, 0.4, 21.5, 8.0, Vector2(2.4, 0.5)], ["duck_pond", 5, 1.6, 21.8, 20.0, Vector2(3.2, 2.5)]],
	"mitten": [["snow_fort", 5, 2.6, 20.6, 0.0, Vector2(3.4, 3.0)], ["sauna", 2, 2.2, 20.6, -15.0, Vector2(2.4, 3.6)], ["snow_fort", 3, -2.8, 20.2, 15.0, Vector2(3.4, 3.0)], ["shed", 1, 0.8, 22.2, -10.0, Vector2(2.6, 2.2)]],
}
const MATS := {"cottage": "HOME SWEET ZZZ", "townhouse": "NO FLYERS", "manor": "HONK", "lighthouse": "AHOY", "mansion": "WIPE TWICE",
	"chalet": "SKIS OFF", "toyworks": "WIND ME UP", "igloo": "STAY COOL", "observatory": "LOOK UP"}
const SHOPS := [["shop_loaf", -1, 34.5, "THE DAILY LOAF"], ["shop_lost", 1, 34.5, "LOST & FOUND"], ["shop_clocks", -1, 42.4, "SLOW CLOCKS"], ["shop_pillow", 1, 42.4, "PILLOW TALK"], ["shop_socks", -1, 50.4, "SOCKS (LEFT ONES)"], ["shop_barber", 1, 50.4, "GRANDPA'S BARBER"]]
## Adverts painted on the walls you see from the roundabout: words, height, metres toward town, size of the letters.
const GHOST_SIGNS := [[-1, 34.5, [["LOAF", 5.05, 0.7, 0.0085], ["is all you knead", 4.4, 0.7, 0.0033]]], [1, 34.5, [["LOST:", 5.15, 0.55, 0.0062], ["ONE WALL.", 4.55, 0.55, 0.0062], ["(found it. never mind.)", 3.95, 0.55, 0.0025]]]]
const POSTERS := [["LOST\nGARDEN GNOME\nLast seen: moving", Color("f3e2b0")], ["GOOSE CHOIR\nTuesday 5 a.m.\nSorry.", Color("bfdcc4")], ["TOTALLY\nNORMAL\nMOVERS", Color("f0b9a4")], ["NEIGHBOURHOOD\nWATCH\n(gone to bed)", Color("c3d3ee")]]
const FLAGS := [Color("d8453e"), Color("e9b44c"), Color("3f8f8c"), Color("ece5d2"), Color("6b8fd6")]

var _set: StreetSet
var _random := RandomNumberGenerator.new()
## No grass here: x and z of the middle, and the radius in y.
var _covered: Array[Vector3] = [Vector3(4.7, 1.4, 14.0), Vector3(4.7, 1.4, 16.2), Vector3(4.7, 1.4, 18.4), Vector3(4.7, 1.4, 20.6)]


func _ready() -> void:
	_set = get_parent()
	_random.seed = 21
	_set.piece("curbs", Vector3.ZERO, 0.0)
	var houses := _set.order()
	for i in houses.size():
		if houses[i] != "":
			_add_garden(houses[i], TAU / 6.0 * (i + 1))
	_add_gaps()
	_add_green()
	_add_corner()
	_add_burglar_shop()
	_add_high_street()
	_add_neighbours()
	_add_hills()
	_add_grass()


## A spot in front of a house: `right` of its door, `far` from the middle of the roundabout.
static func spot(angle: float, right: float, far: float) -> Vector3:
	return Vector3(sin(angle), 0, cos(angle)) * far + Vector3(-cos(angle), 0, sin(angle)) * right


func _add_garden(id: String, angle: float) -> void:
	for thing in GARDENS[id]:
		var at := spot(angle, thing[1], thing[2])
		_set.piece(thing[0], at, angle + PI + deg_to_rad(thing[3]))
		if thing[4] > 0.0:
			_set.wall_cylinder(at, thing[4], 1.2)
		var turn := angle + PI + deg_to_rad(thing[3])
		if thing[0] == "boat":
			_set.wall_box(at + Vector3.UP * 0.5, Vector3(1.3, 1.0, 3.2), turn)
		elif thing[0] == "laundry":
			_set.wall_box(at + Vector3.UP, Vector3(3.9, 2.0, 0.25), turn)
	for side: float in [-1.0, 1.0]:
		for i in 3:
			var turn := angle + side * (2.6 + i * 1.02) / 13.05
			var at := Vector3(sin(turn), 0, cos(turn)) * 13.05
			_set.piece(FENCES[id], at, turn + PI)
			_set.wall_box(at + Vector3.UP * 0.4, Vector3(1.04, 0.8, 0.2), turn)
	var front: float = StreetSet.HOUSE_DISTANCE - StreetSet.FOOTPRINTS[id].y / 2.0
	var text := _label(MATS[id], 0.0016, Color(0.25, 0.14, 0.08))
	text.position = spot(angle, 0.0, front - (0.7 if id == "mansion" else 0.52)) + Vector3.UP * 0.355
	text.rotation = Vector3(-PI / 2.0, angle + PI, 0)
	if id == "manor":
		for line in [["BEWARE", 1.0, 3.0], ["OF THE GEESE", 0.7, -2.0]]:
			var words := _label(line[0], 0.0034 if line[1] == 1.0 else 0.0019, Color(0.6, 0.1, 0.08))
			var turn := angle + PI + deg_to_rad(12.0)
			words.position = spot(angle, -1.8, 13.4) + Vector3.UP * line[1] + Vector3(sin(turn), 0, cos(turn)) * 0.03
			words.rotation = Vector3(0, turn, deg_to_rad(line[2]))


func _add_gaps() -> void:
	for thing: Array in GAPS[_set.town]:
		var angle: float = TAU / 6.0 * (thing[1] + 0.5)
		var turn := angle + PI + deg_to_rad(thing[4])
		var at := spot(angle, thing[2], thing[3])
		for mesh: MeshInstance3D in _set.piece(thing[0], at, turn).find_children("*", "MeshInstance3D", true, false):
			mesh.lod_bias = 0.5
		_set.wall_box(at + Vector3.UP * 0.6, Vector3(thing[5].x, 1.2 if thing[0] != "shed" else 4.0, thing[5].y), turn)
		_covered.append(Vector3(at.x, thing[5].length() / 2.0, at.z))
		if thing[0] == "duck_pond":
			_board("NO FISHING", at, turn, Vector3(1.35, 0.95, -0.74), 0.0012, -4.0)
	if not _set.is_snowy():
		_board("NO GRANDPAS", spot(TAU / 4.0, 0.0, 17.2), TAU / 4.0 + PI, Vector3(0, 2.52, 1.195), 0.0031, 3.0)


## Words on a board of a model that stands at a place with a turn.
func _board(text: String, at: Vector3, turn: float, where: Vector3, size: float, tilt: float) -> void:
	var words := _label(text, size, Color(0.25, 0.12, 0.08))
	words.position = at + where.rotated(Vector3.UP, turn)
	words.rotation = Vector3(0, turn, deg_to_rad(tilt))


## Benches and flower beds round the fountain, benches and rubbish between the houses.
func _add_green() -> void:
	for angle: float in [PI * 0.5, PI * 1.5, PI]:
		var at := Vector3(sin(angle), 0, cos(angle)) * 4.35
		_set.piece("bench", at, angle + PI)
		_set.wall_box(at + Vector3.UP * 0.4, Vector3(1.8, 0.8, 0.7), angle)
	for i in 14:
		var angle := TAU / 14.0 * (i + 0.5)
		if absf(sin(angle * 2.0)) > 0.45:
			_set.piece("daisies", Vector3(sin(angle), 0, cos(angle)) * _random.randf_range(3.9, 4.5), _random.randf() * TAU, 1.2)
	for i: float in [1.5, 3.5]:
		var angle := TAU / 6.0 * i - 0.05
		var at := Vector3(sin(angle), 0, cos(angle)) * 13.25
		_set.piece("bench", at, angle + PI)
		_set.wall_box(at + Vector3.UP * 0.4, Vector3(1.8, 0.8, 0.7), angle)
	for i in [0.9, 2.62, 4.05, 5.15]: # drains at the curb
		_set.piece("grate", Vector3(sin(i), 0.0, cos(i)) * 10.05, i)
	_set.piece("manhole", Vector3(6.9, 0, -5.2), 0.4)
	_set.piece("manhole", Vector3(-1.2, 0, 19.0), 0.0)


## Beside the entrance: notices, letters, the bus that never comes, and cones round the truck.
func _add_corner() -> void:
	_add_board(POSTERS)
	_set.piece("post_box", Vector3(-4.65, 0, 15.6), PI / 2.0)
	_set.wall_cylinder(Vector3(-4.65, 0, 15.6), 0.3, 1.3)
	var stop := Vector3(-5.0, 0, 19.6)
	_set.piece("bus_stop", stop, PI / 2.0)
	_set.wall_box(stop + Vector3(-0.55, 1.1, 0), Vector3(0.15, 2.2, 2.8), 0.0)
	for z: float in [-1.35, 1.35]:
		_set.wall_box(stop + Vector3(0, 1.1, z), Vector3(1.1, 2.2, 0.15), 0.0)
	_set.wall_box(stop + Vector3(-0.3, 0.25, 0), Vector3(0.45, 0.5, 2.3), 0.0)
	_lamp(stop + Vector3(0.1, 2.0, 0), 1.2, 4.0)
	_text_on("BUS", stop + Vector3(0.42, 2.5, 1.85), PI / 2.0, 0.004, Color(0.15, 0.12, 0.1))
	_text_on("NEXT BUS:\nMAYBE", stop + Vector3(0.43, 1.5, 1.85), PI / 2.0, 0.0014, Color(0.15, 0.12, 0.1))
	_set.piece("street_sign", Vector3(4.45, 0, 12.2), 0.12)
	_set.wall_cylinder(Vector3(4.45, 0, 12.2), 0.1, 2.6)
	for back: float in [0.0, PI]:
		_text_on("SNOOZE CIRCLE", Vector3(4.45, 2.28, 12.2) + Vector3(0.6, 0, 0.05 if back == 0.0 else -0.05).rotated(Vector3.UP, 0.12), 0.12 + back, 0.0019, Color(0.1, 0.25, 0.18))
	_set.piece("round_sign", Vector3(-4.0, 0, 3.0), 0.5)
	for at in [Vector3(3.15, 0, 16.4), Vector3(3.25, 0, 14.9), Vector3(6.4, 0, 14.6)]:
		_set.piece("cone", at, at.x)
		_set.wall_cylinder(at, 0.2, 0.7)
	var bin := Vector3(sin(TAU * 0.758), 0, cos(TAU * 0.758)) * 13.3
	_set.piece("bin_can", bin, TAU * 0.758 + PI)
	_set.wall_cylinder(bin, 0.4, 0.9)


func _add_board(posters: Array) -> void:
	var board := Vector3(-5.3, 0, 13.3)
	var turn := 2.13
	_set.piece("notice_board", board, turn)
	_set.wall_box(board + Vector3.UP, Vector3(1.7, 2.0, 0.25), turn)
	for i in posters.size():
		var local := Vector3(-0.48 + 0.32 * i, 1.38 + 0.08 * (i % 2), 0.045)
		var paper := MeshInstance3D.new()
		paper.mesh = QuadMesh.new()
		paper.mesh.size = Vector2(0.29, 0.4)
		paper.material_override = _plain(posters[i][1])
		var words := _label(posters[i][0], 0.0005, Color(0.2, 0.13, 0.12))
		for node: Node3D in [paper, words]:
			node.position = board + (local + (Vector3(0, 0, 0.005) if node == words else Vector3.ZERO)).rotated(Vector3.UP, turn)
			node.rotation = Vector3(0, turn, deg_to_rad([4.0, -3.0, 2.0, -5.0][i]))
		add_child(paper)


## Open all night, beside the entrance. The way in is StreetSet.SHOP.
func _add_burglar_shop() -> void:
	var at := Vector3(9.4, 0, StreetSet.SHOP.z)
	var shop := ShopFront.new()
	shop.is_snowy = _set.is_snowy()
	shop.position = at
	shop.rotation.y = -PI / 2.0
	add_child(shop)
	_set.wall_box(at + Vector3.UP * 1.7, Vector3(4.3, 3.4, 5.6), 0.0)
	for z: float in [-1.72, 1.72]:
		_set.wall_box(at + Vector3(-2.4, 1.2, z), Vector3(0.75, 2.4, 1.85), 0.0)
	_set.wall_cylinder(at + Vector3(-2.6, 0, -3.0), 0.45, 0.9)
	_set.wall_cylinder(at + Vector3(-2.7, 0, 3.02), 0.34, 0.8)
	var ladder := LadderProp.new()
	add_child(ladder)
	ladder.lean(at + Vector3(0.6, 0, -3.6), at + Vector3(0.6, 3.35, -2.95))


## Shops, wires and lamps along the road out of town. Nobody can walk there.
func _add_high_street() -> void:
	for shop in SHOPS:
		var side: int = shop[1]
		_shop(shop[0], side, shop[2])
		_text_on(shop[3], Vector3(side * 4.88, 3.15, shop[2]), -side * PI / 2.0, 0.0072, Color(1.0, 0.92, 0.72))
	for advert: Array in GHOST_SIGNS:
		var wall: float = advert[1] - (3.3 if advert[0] < 0 else 3.45)
		for line: Array in advert[2]:
			_text_on(line[0], Vector3(advert[0] * 8.4 + line[2], line[1], wall - 0.03), PI, line[3], Color(0.32, 0.17, 0.2))
	for z: float in [30.2, 38.5, 46.6]:
		for side: float in [-1.0, 1.0]:
			_set.piece("lamp_post", Vector3(side * 3.75, 0, z), 0.0)
		_lamp(Vector3(0, 3.6, z), 3.2, 11.0)
	var poles := [Vector3(-32.0, 0, 12.0), Vector3(-20.0, 0, 25.5), Vector3(-4.4, 0, 28.6), Vector3(-4.3, 0, 46.7), Vector3(-1.5, 0, 66.0)]
	for i in poles.size():
		var next: Vector3 = poles[mini(i + 1, poles.size() - 1)] - poles[maxi(i - 1, 0)]
		_set.piece("power_pole", poles[i], atan2(next.x, next.z))
	for i in poles.size() - 1:
		for side: float in [-0.8, 0.8]:
			var ends: Array[Vector3] = []
			for k in 2:
				var next: Vector3 = poles[mini(i + k + 1, poles.size() - 1)] - poles[maxi(i + k - 1, 0)]
				ends.append(poles[i + k] + Vector3(side, 5.95, 0.1).rotated(Vector3.UP, atan2(next.x, next.z)))
			_wire(ends[0], ends[1], 0.9)
	_bunting(Vector3(-5.0, 4.2, 32.0), Vector3(5.0, 4.3, 32.6))
	_bunting(Vector3(5.0, 4.3, 32.6), Vector3(-5.0, 4.4, 40.4))
	_bunting(Vector3(-5.0, 4.4, 40.4), Vector3(5.0, 4.3, 44.5))
	_bunting(Vector3(-4.85, 3.35, 11.0), Vector3(-7.4, 5.2, 24.5))


## One shop of the high street. Nobody gets close to most of them, so a plain block throws the shadow
## and only the nearest two have a light of their own at the door.
func _shop(model: String, side: int, z: float) -> void:
	var shop := _set.piece(model, Vector3(side * 8.4, 0, z), -side * PI / 2.0)
	StreetSet.keep_cheap(shop)
	var shade := MeshInstance3D.new()
	shade.mesh = BoxMesh.new()
	shade.mesh.size = Vector3(6.4, 6.0, 5.6)
	shade.position.y = 3.0
	shade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	shop.add_child(shade)
	if z < 36.0:
		_lamp(Vector3(side * 3.9, 2.0, z), 1.3, 4.0)


## Simple houses behind the trees, and a church.
func _add_neighbours() -> void:
	var walls := [Color("e8c98f"), Color("a9cfc4"), Color("d99a86"), Color("c9b6dd"), Color("dfe0c8")]
	var roofs := [Color("8f3a2c"), Color("2f4a72"), Color("376b56"), Color("5d4468")]
	for i in 22:
		var angle := 0.42 + (TAU - 0.84) / 21.0 * i
		var at := Vector3(sin(angle), 0, cos(angle)) * _random.randf_range(39.0, 58.0)
		if absf(at.x) < 14.0 and at.z > 0.0 or i == 8:
			continue
		var house := _set.piece("far_house", at, angle + PI + _random.randf_range(-0.7, 0.7), _random.randf_range(1.0, 1.45))
		StreetSet.keep_cheap(house)
		for mesh: MeshInstance3D in house.find_children("*", "MeshInstance3D", true, false):
			for k in mesh.mesh.get_surface_count():
				var id := mesh.mesh.surface_get_material(k).resource_name
				if id == "ClayCream":
					mesh.set_surface_override_material(k, Textures.make("siding" if i % 2 else "plaster", walls[i % walls.size()]))
				elif id == "ClayRoofRed":
					mesh.set_surface_override_material(k, Textures.make("shingles", roofs[i % roofs.size()]))
	StreetSet.keep_cheap(_set.piece("church", Vector3(sin(2.62), 0, cos(2.62)) * 52.0, 2.62 + PI, 1.25))


## Rolling hills all round, darker and bluer with distance, with the lights of other villages.
func _add_hills() -> void:
	var lights: Array[Transform3D] = []
	for layer in 3:
		var radius: float = [78.0, 104.0, 138.0][layer]
		var tall: float = [9.0, 20.0, 36.0][layer]
		var tool := SurfaceTool.new()
		tool.begin(Mesh.PRIMITIVE_TRIANGLES)
		tool.set_smooth_group(0)
		var steps := 120
		for i in steps:
			var corners: Array[Vector3] = []
			for k in 2:
				var a := TAU * (i + k) / steps
				var out := Vector3(sin(a), 0, cos(a))
				var top := tall * (0.55 + 0.25 * sin(a * 3.0 + layer * 2.0) + 0.14 * sin(a * 7.0 + layer) + 0.07 * sin(a * 17.0 + layer * 5.0))
				corners.append_array([out * radius + Vector3.DOWN, out * (radius + tall * 0.7) + Vector3.UP * top * 0.72, out * (radius + tall * 1.6) + Vector3.UP * top])
			for q in 2:
				for v in [q, q + 1, q + 3, q + 3, q + 1, q + 4]:
					tool.add_vertex(corners[v])
			if layer < 2 and _random.randf() < 0.55:
				for k in _random.randi_range(1, 5):
					var at := corners[0].lerp(corners[1], _random.randf_range(0.25, 0.9)) + Vector3(_random.randf_range(-3, 3), 1.0, _random.randf_range(-3, 3))
					lights.append(Transform3D(Basis.from_scale(Vector3.ONE * _random.randf_range(0.5, 1.0) * (1.0 + layer * 0.5)), at))
		tool.generate_normals()
		var hill := MeshInstance3D.new()
		hill.mesh = tool.commit()
		var paint := StandardMaterial3D.new()
		paint.albedo_color = [Color("1f4a35"), Color("21445a"), Color("28406e")][layer]
		paint.cull_mode = BaseMaterial3D.CULL_DISABLED
		paint.roughness = 1.0
		hill.material_override = paint
		hill.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(hill)
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.albedo_color = Color(1.6, 1.1, 0.5)
	glow.disable_fog = true
	var dot := SphereMesh.new()
	dot.radius = 0.25
	dot.height = 0.5
	dot.radial_segments = 8
	dot.rings = 4
	_many(dot, lights, glow)


## Thousands of tufts on the lawns.
func _add_grass() -> void:
	var model: Node = load(StreetSet.MODELS % "tuft").instantiate()
	var tuft: Mesh = model.find_children("*", "MeshInstance3D", true, false)[0].mesh
	model.free()
	var grass := StreetSet.living("tuft", preload("res://world/street/foliage.gdshader"))
	grass.set_shader_parameter("color", Color(0.3, 0.56, 0.2))
	grass.set_shader_parameter("strength", 0.16)
	for sector in 6:
		var spots: Array[Transform3D] = []
		for i in 1900:
			var a := TAU / 6.0 * (sector + _random.randf())
			var r := sqrt(_random.randf_range(12.8 * 12.8, 27.0 * 27.0)) if i > 190 else _random.randf_range(3.7, 4.7)
			var at := Vector3(sin(a), 0, cos(a)) * r
			if not _is_lawn(at):
				continue
			var size := _random.randf_range(0.8, 1.7) * (1.0 if i > 190 else 0.75)
			spots.append(Transform3D(Basis(Vector3.UP, _random.randf() * TAU).scaled(Vector3(size, size, size)), at))
		_many(tuft, spots, grass)


func _is_lawn(at: Vector3) -> bool:
	if _covered.any(func(c): return Vector2(at.x - c.x, at.z - c.z).length() < c.y):
		return false
	if at.z > 10.0 and absf(at.x) < 4.35:
		return false
	var r := Vector2(at.x, at.z).length()
	var turn := wrapf(atan2(at.x, at.z), -PI / 6.0, TAU - PI / 6.0)
	var slot := roundi(turn / (TAU / 6.0))
	turn -= slot * TAU / 6.0
	var aside := absf(sin(turn)) * r
	if slot % 6 != 0 and r > 12.0:
		var id: String = _set.order()[slot - 1]
		if id == "":
			return true
		var size: Vector2 = StreetSet.FOOTPRINTS[id]
		if aside < 1.2 and r < 18.0 or aside < size.x / 2.0 and absf(cos(turn) * r - StreetSet.HOUSE_DISTANCE) < size.y / 2.0:
			return false
	return true


func _many(mesh: Mesh, spots: Array[Transform3D], material: Material) -> void:
	var all := MultiMesh.new()
	all.transform_format = MultiMesh.TRANSFORM_3D
	all.mesh = mesh
	all.instance_count = spots.size()
	for i in spots.size():
		all.set_instance_transform(i, spots[i])
	var node := MultiMeshInstance3D.new()
	node.multimesh = all
	node.material_override = material
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)


func _wire(from: Vector3, to: Vector3, sag: float) -> void:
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
	node.material_override = _plain(Color(0.03, 0.03, 0.05))
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)


## Little flags on a string.
func _bunting(from: Vector3, to: Vector3) -> void:
	_wire(from, to, 0.6)
	var count := int(from.distance_to(to) / 0.42)
	var way := atan2(to.x - from.x, to.z - from.z) + PI / 2.0
	var shape := PrismMesh.new()
	shape.size = Vector3(0.28, 0.34, 0.015)
	for k in FLAGS.size():
		var spots: Array[Transform3D] = []
		for i in range(k, count, FLAGS.size()):
			var t := (i + 0.5) / count
			var turn := Basis.from_euler(Vector3(0, way, PI + _random.randf_range(-0.12, 0.12)))
			spots.append(Transform3D(turn, from.lerp(to, t) + Vector3.DOWN * (2.4 * t * (1.0 - t) + 0.17)))
		_many(shape, spots, _plain(FLAGS[k]))


func _text_on(text: String, at: Vector3, yaw: float, size: float, color: Color) -> void:
	var label := _label(text, size, color)
	label.position = at
	label.rotation.y = yaw


func _label(text: String, size: float, color: Color) -> Label3D:
	var label := Label3D.new()
	label.text = text
	label.font_size = 64
	label.pixel_size = size
	label.modulate = color
	label.outline_size = 0
	label.shaded = true
	label.double_sided = false
	label.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	add_child(label)
	return label


func _plain(color: Color) -> StandardMaterial3D:
	var paint := StandardMaterial3D.new()
	paint.albedo_color = color
	paint.cull_mode = BaseMaterial3D.CULL_DISABLED
	return paint


func _lamp(at: Vector3, energy: float, reach: float) -> void:
	var light := OmniLight3D.new()
	light.position = at
	light.light_color = Color(1, 0.74, 0.42)
	light.light_energy = energy
	light.omni_range = reach
	add_child(light)
