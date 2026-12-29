class_name Garden
extends Node3D
## Lawn, path, fence, flower beds and garden junk around the house, plus moonlight.

const MeshKit := preload("res://world/lib/mesh_kit.gd")
const LEFT := -8.8
const RIGHT := 15.4
const BACK := -14.8
const FRONT := 17.4
const SNOW := Color("dfe9fb")

## What stands on the lawn tells who lives here: [model, place, turn in degrees, wall size or nothing].
const LAWN := {
	"cottage": [["gnome", Vector2(-3.6, 9.2), 30, 0.4], ["gnome_spy", Vector2(9.9, 13.6), -160, 0.4], ["logs", Vector2(-6.6, 7.6), 60, 1.3], ["sunflowers", Vector2(11.6, 9.6), -50, 0.0]],
	"townhouse": [["bicycle", Vector2(9.7, 7.6), 75, 1.0], ["parcels", Vector2(8.7, 5.2), 10, 0.8], ["duck_pond", Vector2(-4.6, 10.4), 40, 2.2]],
	"manor": [["topiary_goose", Vector2(-3.8, 9.0), 35, 0.7], ["topiary_goose", Vector2(10.4, 9.2), -35, 0.7], ["warning_sign", Vector2(-0.6, 13.4), 60, 0.4], ["duck_pond", Vector2(-5.4, 12.8), 60, 2.2], ["goose_asleep", Vector2(11.8, 7.4), 200, 0.5]],
	"lighthouse": [["boat", Vector2(-5.2, 11.0), 60, 1.8], ["anchor", Vector2(9.4, 7.8), -20, 0.6], ["lobster_pot", Vector2(10.8, 8.8), 15, 0.7], ["rocks", Vector2(12.4, 7.4), 0, 0.9]],
	"mansion": [["flamingo", Vector2(-3.4, 9.6), 30, 0.4], ["flamingo", Vector2(-4.1, 10.2), -25, 0.4], ["flamingo", Vector2(-3.2, 10.8), 95, 0.4], ["golden_toilet", Vector2(10.6, 9.6), -35, 0.7], ["bust", Vector2(9.4, 7.4), -20, 0.8]],
	"chalet": [["skis", Vector2(8.6, 5.4), 0, 1.0], ["logs", Vector2(-6.4, 8.6), 60, 1.3], ["pine_lights", Vector2(-4.4, 12.6), 0, 1.6]],
	"toyworks": [["nutcracker", Vector2(9.6, 9.8), -30, 0.7], ["parcels", Vector2(-4.6, 9.6), 25, 0.9], ["pine_lights", Vector2(-4.0, 13.2), 0, 1.6]],
	"igloo": [["snow_fort", Vector2(-4.8, 11.6), 40, 2.6], ["lobster_pot", Vector2(9.6, 11.2), 15, 0.7]],
	"houseboat": [["boat", Vector2(-5.4, 11.0), 60, 1.8], ["anchor", Vector2(9.4, 8.4), -20, 0.6], ["lobster_pot", Vector2(10.8, 9.2), 15, 0.7], ["flamingo", Vector2(-3.2, 9.4), 30, 0.4]],
	"observatory": [["bust", Vector2(9.8, 10.6), -25, 0.8], ["snow_fort", Vector2(-5.0, 11.8), 30, 2.6]],
}

var yard: Yard

var _kit := MeshKit.new(11)
var _random := RandomNumberGenerator.new()
var _slabs: Array[Vector3] = []


func _init(the_yard: Yard) -> void:
	yard = the_yard
	_random.seed = 4


func _ready() -> void:
	if _is_afloat():
		add_child(Quay.new(yard))
	_add_ground()
	_add_path()
	_add_fence()
	_add_plants()
	_add_junk()
	if yard.is_snowy:
		_add_snow()
	else:
		_add_grass()
	_kit.commit(self)
	# Too small or too far away for anybody to miss their shadows, and it keeps the game quick.
	for mesh: GeometryInstance3D in find_children("*", "GeometryInstance3D", true, false):
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var moon := DirectionalLight3D.new()
	moon.light_color = Color(0.6, 0.7, 1.0)
	moon.light_energy = 0.55
	moon.shadow_enabled = true
	moon.directional_shadow_max_distance = 45.0
	moon.light_cull_mask = 1 | Yard.OUTSIDE_LAYER
	add_child(moon)
	moon.look_at_from_position(Vector3(-0.7, 1.0, 0.75) * 10.0, Vector3.ZERO)


## Is there water behind the house instead of a lawn? See Quay.
func _is_afloat() -> bool:
	return yard.house_id == "houseboat"


func _add_ground() -> void:
	# In front it lies a hair higher than behind, where the floors of the house cover it.
	for strip in [[Vector3(Yard.DOOR_X, 0, 34.1), Vector2(90, 60)], [Vector3(Yard.DOOR_X, -0.012, -25.9), Vector2(90, 60)]]:
		if _is_afloat():
			if strip[0].z < 0.0:
				continue
			strip[0].z += Quay.LAND - 4.1
		var lawn := MeshInstance3D.new()
		var plane := PlaneMesh.new()
		plane.size = strip[1]
		lawn.mesh = plane
		lawn.position = strip[0]
		lawn.material_override = Textures.make("plaster", SNOW, true) if yard.is_snowy else Textures.make("grass", Color("4c8a40"), true)
		add_child(lawn)
	_kit.box("paint", Vector3(90, 0.02, 7.0), Vector3(Yard.DOOR_X, 0.0, 21.6), Color("3d4156"), 0.0)
	for i in 18:
		_kit.box("paint", Vector3(1.3, 0.005, 0.14), Vector3(-34.0 + i * 4.4, 0.012, 21.6), Color("e8dfb8"), 0.0)
	for z: float in [18.0, 25.2]:
		_kit.box("stone", Vector3(90, 0.12, 0.22), Vector3(Yard.DOOR_X, 0.03, z), Color("b9b6c4"), 0.03)
	_kit.box("paving", Vector3(3.6, 0.02, 9.6), Vector3(Yard.DOOR_X, 0.0, 13.2), Color("8d8a9a"), 0.0) # the drive


func _add_path() -> void:
	# crooked slabs from the ramp to the door, and stepping stones all the way around the house
	for i in 4:
		for side: float in [-0.42, 0.42]:
			_slab(Vector3(Yard.DOOR_X + side + _random.randf_range(-0.04, 0.04), 0, 6.0 + i * 0.62), Vector2(0.78, 0.56))
	if _is_afloat():
		return
	var around := _house().grow(1.7)
	for corner in yard.outside.turrets():
		around = around.merge(Rect2(corner, Vector2.ZERO).grow(yard.outside.turret_radius() + 0.6))
	var left := around.position.x
	var right := around.end.x
	var back := around.position.y
	var stops: Array[Vector2] = [Vector2(2.6, 6.2), Vector2(left + 2.9, 6.2), Vector2(left, 4.6), Vector2(left, back + 1.6), Vector2(left + 1.6, back), Vector2(right - 1.5, back), Vector2(right, back + 2.0), Vector2(right, 4.2), Vector2(right - 1.9, 6.2), Vector2(5.4, 6.2)]
	for i in stops.size() - 1:
		var steps := int(stops[i].distance_to(stops[i + 1]) / 0.95)
		for k in steps:
			var at := stops[i].lerp(stops[i + 1], float(k) / steps)
			_slab(Vector3(at.x + _random.randf_range(-0.12, 0.12), 0, at.y + _random.randf_range(-0.12, 0.12)), Vector2(_random.randf_range(0.5, 0.66), _random.randf_range(0.42, 0.56)))


func _slab(at: Vector3, size: Vector2) -> void:
	_slabs.append(at)
	_kit.box("stone", Vector3(size.x, 0.05, size.y), at, Color("b4b0c0").darkened(_random.randf() * 0.18), 0.018, Vector3(0, _random.randf_range(-12, 12), 0))


func _add_fence() -> void:
	for side in [[Vector2(LEFT, FRONT), Vector2(LEFT, BACK)], [Vector2(LEFT, BACK), Vector2(RIGHT, BACK)], [Vector2(RIGHT, BACK), Vector2(RIGHT, FRONT)], [Vector2(LEFT, FRONT), Vector2(1.7, FRONT)], [Vector2(6.2, FRONT), Vector2(RIGHT, FRONT)]]:
		if _is_afloat():
			if side[0].y < 0.0 and side[1].y < 0.0:
				continue
			for i in 2:
				side[i].y = maxf(side[i].y, Quay.LAND)
		var from: Vector2 = side[0]
		var way: Vector2 = side[1] - side[0]
		var yaw := rad_to_deg(-way.angle())
		var is_low := from.y == FRONT and way.y == 0.0
		var tall := 0.85 if is_low else 1.75
		var count := int(way.length() / 0.21)
		for i in count:
			var at := from + way * ((i + 0.5) / count)
			var high := tall * _random.randf_range(0.94, 1.05)
			var color := Color("fff0d6") if is_low else Color("c98f58").darkened(_random.randf() * 0.18)
			_kit.box("paint" if is_low else "wood", Vector3(0.16, high, 0.03), Vector3(at.x, high / 2.0, at.y), color, 0.012, Vector3(0, yaw, _random.randf_range(-1.8, 1.8)))
		for y: float in [tall * 0.25, tall * 0.75]:
			var middle := from + way / 2.0
			if is_low:
				yard.box(Vector3(middle.x, 1.0, middle.y), Vector3(way.length(), 2.0, 0.2))
			_kit.box("wood", Vector3(way.length(), 0.09, 0.05), Vector3(middle.x, y, middle.y) + Vector3(0, 0, -0.04).rotated(Vector3.UP, deg_to_rad(yaw)), Color("a8703f"), 0.012, Vector3(0, yaw, 0))


func _add_plants() -> void:
	for tree in [[Vector3(-6.6, 0, 11.8), 0.4, 1.0], [Vector3(12.4, 0, 12.6), 2.0, 1.15], [Vector3(-7.0, 0, -13.2), 1.2, 1.1], [Vector3(13.6, 0, -13.0), 3.0, 1.0]]:
		if _is_afloat() and tree[0].z < Quay.LAND:
			continue
		var kinds := ["pine_snow"] if yard.is_snowy else ["tree", "tree_birch", "tree_blossom"]
		yard.piece(kinds[absi(hash([yard.house_id, tree[1]])) % kinds.size()], tree[0], tree[1], tree[2])
		yard.box(tree[0] + Vector3.UP * 1.5, Vector3(1.8, 3, 1.8) if yard.is_snowy else Vector3(0.5, 3, 0.5))
	for thing: Array in LAWN[yard.house_id]:
		var at := Vector3(thing[1].x, 0, thing[1].y)
		yard.piece(thing[0], at, deg_to_rad(thing[2]))
		if thing[3] > 0.0:
			yard.box(at + Vector3.UP * 0.6, Vector3(thing[3], 1.2, thing[3]))
			_slabs.append(at)
		if thing[0] == "warning_sign":
			for line: Array in [["BEWARE", 1.0, 0.0034, 3.0], ["OF THE GEESE", 0.7, 0.0019, -2.0]]:
				var words := Label3D.new()
				words.text = line[0]
				words.font_size = 64
				words.pixel_size = line[2]
				words.modulate = Color(0.6, 0.1, 0.08)
				words.outline_size = 0
				words.shaded = true
				words.position = at + Vector3(0, line[1], 0.03).rotated(Vector3.UP, deg_to_rad(thing[2]))
				words.rotation = Vector3(0, deg_to_rad(thing[2]), deg_to_rad(line[3]))
				add_child(words)
	for x: float in [-7.4, -5.2, -3.0, 9.4, 11.6]:
		yard.piece("snow_heap" if yard.is_snowy else "hedge", Vector3(x, 0, 16.4), 0.0)
		yard.box(Vector3(x, 0.45, 16.4), Vector3(2.0, 0.9, 0.7))
	yard.piece("mailbox", Vector3(1.1, 0, 16.6), PI)
	yard.box(Vector3(1.1, 0.65, 16.6), Vector3(0.35, 1.3, 0.45))
	for x: float in [0.4, 7.6]:
		yard.piece("lamp_post", Vector3(x, 0, 8.6), 0.0)
		yard.box(Vector3(x, 1.5, 8.6), Vector3(0.3, 3, 0.3))
		yard.lamp(Vector3(x, 3.2, 8.6), Color(1, 0.8, 0.5), 1.8, 7.5)
	for i in 0 if _is_afloat() else 14:
		yard.piece("pine_snow" if yard.is_snowy else "pine", Vector3(-24.0 + i * 4.2, 0, -20.0 - 3.0 * sin(i * 2.3)), i, 1.3 + 0.4 * sin(i * 1.7), false)
	if not yard.is_snowy and not _is_afloat():
		for bed in _along_front():
			_flower_bed(bed)


## The ground floor from above.
func _house() -> Rect2:
	return HousePlan.bounds(yard.house_id)


## Strips below the front walls, beside the door, the towers and the windows that open.
func _along_front() -> Array[Rect2]:
	var strips: Array[Rect2] = []
	for wall: Dictionary in yard.outside.shapes[0].walls:
		if wall["out"].y < 0.9:
			continue
		var z: float = wall["from"].y + 0.3
		var gaps := [[HousePlan.DOOR.x - 1.65, HousePlan.DOOR.x + 1.65]]
		for corner in yard.outside.turrets():
			if absf(corner.y - wall["from"].y) < 2.0:
				gaps.append([corner.x - yard.outside.turret_radius() - 0.2, corner.x + yard.outside.turret_radius() + 0.2])
		for hole in yard.outside.holes:
			if hole[0].z > wall["from"].y - 0.5 and hole[1].z > 0.9:
				gaps.append([hole[0].x - 0.9, hole[0].x + 0.9])
		gaps.sort_custom(func(a, b): return a[0] < b[0])
		var from: float = minf(wall["from"].x, wall["to"].x) + 0.25
		var to: float = maxf(wall["from"].x, wall["to"].x) - 0.25
		for gap in gaps + [[to, to]]:
			if minf(gap[0], to) - from > 0.9:
				strips.append(Rect2(from, z, minf(gap[0], to) - from, 0.7))
			from = maxf(from, gap[1])
	return strips


## A piece of outside wall without windows, wide enough for something, as close as it can get to a place.
## Returns the place on the wall and the way out of it, or nothing.
func _free_wall(near: Vector2, wide: float, ways: Array[Vector2]) -> Array:
	var best := []
	var least := INF
	for wall: Dictionary in yard.outside.shapes[0].walls:
		var from: Vector2 = wall["from"]
		var to: Vector2 = wall["to"]
		var out: Vector2 = wall["out"]
		if not ways.has(out.round()):
			continue
		var steps := int(from.distance_to(to) / 0.2)
		for i in steps:
			var at := from.lerp(to, (i + 0.5) / steps)
			if minf(at.distance_to(from), at.distance_to(to)) < wide / 2.0 + 0.1 or at.distance_to(near) >= least:
				continue
			if yard.outside.holes.any(func(hole): return Vector2(hole[0].x, hole[0].z).distance_to(at) < wide / 2.0 + 1.15):
				continue
			if yard.outside.turrets().any(func(corner): return corner.distance_to(at) < wide / 2.0 + yard.outside.turret_radius() + 0.2):
				continue
			best = [at + out * HouseOutside.THICK, out]
			least = at.distance_to(near)
	return best


## Drifts along the walls and the fence, a snowman, and more of it falling. Never inside the house or the truck.
func _add_snow() -> void:
	var strips := [[Vector3(-8.5, 0, 1.0), Vector3(0.7, 0.34, 31)], [Vector3(15.1, 0, 1.0), Vector3(0.7, 0.34, 31)], [Vector3(3.3, 0, -14.5), Vector3(24, 0.4, 0.7)]]
	for bed in _along_front():
		strips.append([Vector3(bed.get_center().x, 0, bed.get_center().y), Vector3(maxf(1.0, bed.size.x), 0.26, 0.7)])
	for strip: Array in strips:
		var size: Vector3 = strip[1]
		var steps := int(maxf(size.x, size.z) / 0.8)
		for i in steps:
			var part := (i + 0.5) / steps - 0.5
			var at: Vector3 = strip[0] + (Vector3(part * size.x, 0, 0) if size.x > size.z else Vector3(0, 0, part * size.z))
			_kit.ball("paint", 0.5, at + Vector3.DOWN * 0.04, SNOW, Vector3(_random.randf_range(1.0, 1.5) if size.x > size.z else 0.8, size.y * _random.randf_range(1.0, 1.9), 0.8 if size.x > size.z else _random.randf_range(1.0, 1.5)), 12)
	for thing: Array in [["snowman", Vector3(-1.6, 0, 8.6), 0.5], ["snowman_spy", Vector3(11.2, 0, 9.0), -0.7], ["sled", Vector3(8.9, 0, 6.6), 1.2]]:
		yard.piece(thing[0], thing[1], thing[2])
		yard.box(thing[1] + Vector3.UP * 0.8, Vector3(0.8, 1.6, 0.8))
	add_child(Snowfall.new(AABB(Vector3(LEFT - 4.0, 0, BACK - 4.0), Vector3(RIGHT - LEFT + 8.0, 10, FRONT - BACK + 12.0)), 2600, _house().grow(0.9), 8.0))


## Thousands of tufts on the lawn, and wild flowers here and there.
func _add_grass() -> void:
	var model: Node = load(StreetSet.MODELS % "tuft").instantiate()
	var tuft: Mesh = model.find_children("*", "MeshInstance3D", true, false)[0].mesh
	model.free()
	var look := StreetSet.living("tuft", preload("res://world/street/foliage.gdshader"))
	look.set_shader_parameter("color", Color(0.3, 0.56, 0.2))
	look.set_shader_parameter("strength", 0.16)
	# In a few pieces, so that what is behind you costs nothing.
	var pieces := {}
	for i in 9000:
		var at := Vector3(_random.randf_range(-13.0, 19.0), 0, _random.randf_range(BACK - 2.0, FRONT + 0.4))
		if not _is_lawn(at):
			continue
		var size := _random.randf_range(0.6, 1.35)
		pieces.get_or_add(Vector2i(floori(at.x / 9.0), floori(at.z / 9.0)), []).append(Transform3D(Basis(Vector3.UP, _random.randf() * TAU).scaled(Vector3(size, size, size)), at))
	for spots: Array in pieces.values():
		var all := MultiMesh.new()
		all.transform_format = MultiMesh.TRANSFORM_3D
		all.mesh = tuft
		all.instance_count = spots.size()
		for i in spots.size():
			all.set_instance_transform(i, spots[i])
		var node := MultiMeshInstance3D.new()
		node.multimesh = all
		node.material_override = look
		add_child(node)
	for spot: Vector2 in [Vector2(-5.4, 8.8), Vector2(-2.6, 12.6), Vector2(-0.6, 9.6), Vector2(9.2, 8.4), Vector2(11.4, 14.4), Vector2(-7.6, 2.4), Vector2(14.2, 1.0), Vector2(13.9, -6.4), Vector2(8.0, -12.6), Vector2(-7.4, -6.0)]:
		if _is_afloat() and spot.y < Quay.LAND:
			continue
		yard.piece("daisies", Vector3(spot.x, 0, spot.y), _random.randf() * TAU, 1.0, false)


## Not under the house, the truck, the paths or the flower beds.
func _is_lawn(at: Vector3) -> bool:
	if yard.outside.shapes[0].has(Vector2(at.x, at.z), 0.4) or absf(at.x - Yard.DOOR_X) < 1.95 and at.z > 5.0:
		return false
	if _is_afloat() and at.z < Quay.LAND + 0.4:
		return false
	return _slabs.all(func(slab: Vector3): return slab.distance_squared_to(at) > 0.12)


func _flower_bed(bed: Rect2) -> void:
	var middle := bed.get_center()
	_kit.box("cloth", Vector3(bed.size.x, 0.12, bed.size.y), Vector3(middle.x, 0.02, middle.y), Color("5a3d2c"), 0.04)
	for i in int(bed.size.x / 0.24):
		_kit.box("stone", Vector3(0.22, 0.16, 0.13), Vector3(bed.position.x + 0.12 + i * 0.24, 0.06, bed.end.y), Color("c4bfcc").darkened(_random.randf() * 0.2), 0.04, Vector3(0, _random.randf_range(-14, 14), _random.randf_range(-6, 6)))
	for i in int(bed.size.x * 7.0):
		var at := Vector3(_random.randf_range(bed.position.x + 0.1, bed.end.x - 0.1), 0.07, _random.randf_range(bed.position.y + 0.1, bed.end.y - 0.15))
		var high := _random.randf_range(0.16, 0.42)
		var color: Color = [Color("ff6f7d"), Color("ffd257"), Color("ffffff"), Color("c58cf0"), Color("ff9a4d")][_random.randi() % 5]
		_kit.rod("leaf", at, at + Vector3(0, high, 0), 0.009, Color("4f9a48"))
		for k in 3:
			var turned := _random.randf() * TAU
			_kit.rod("leaf", at + Vector3(0, high * 0.2, 0), at + Vector3(cos(turned) * 0.09, high * 0.55, sin(turned) * 0.09), 0.014, Color("5fae50"))
		for k in 6:
			var way := Vector3(cos(k * TAU / 6.0), 0.2, sin(k * TAU / 6.0)) * 0.045
			_kit.ball("paint", 0.032, at + Vector3(0, high, 0) + way, color, Vector3(1, 0.5, 1), 6)
		_kit.ball("paint", 0.024, at + Vector3(0, high + 0.015, 0), Color("ffb52e"), Vector3.ONE, 6)


## Things that tell something about who lives here, and give cover from the lamps.
func _add_junk() -> void:
	if _is_afloat():
		return
	# a washing line behind the house
	for x: float in [2.0, 7.6]:
		_kit.box("wood", Vector3(0.1, 2.1, 0.1), Vector3(x, 1.05, -13.6), Color("b67c48"), 0.02)
		_kit.box("wood", Vector3(0.08, 0.08, 0.8), Vector3(x, 2.0, -13.6), Color("b67c48"), 0.02)
		yard.box(Vector3(x, 1.0, -13.6), Vector3(0.2, 2.0, 0.2))
	_kit.rod("paint", Vector3(2.0, 2.02, -13.6), Vector3(7.6, 2.02, -13.6), 0.008, Color.WHITE)
	for wash in [[2.7, 0.7, 0.95, Color("8fc3f2")], [3.6, 0.5, 0.6, Color("fff0d6")], [4.6, 0.95, 0.8, Color("ff8d7a")], [5.9, 0.55, 0.62, Color("ffd257")], [6.8, 0.6, 1.0, Color("8fc3f2")]]:
		var hang := func(u: float, v: float) -> Vector3:
			return Vector3(wash[0] + (u - 0.5) * wash[1] * (1.0 - 0.08 * v), 2.02 - v * wash[2], -13.6 + 0.05 * sin(u * 9.0 + v * 2.0) * (0.3 + v))
		_kit.sheet("fabric", 14, 8, hang, wash[3])
	# bins and a water butt beside the house
	var wall := _free_wall(Vector2(_house().position.x, 2.2), 1.7, [Vector2.LEFT, Vector2.UP])
	if wall:
		for i in 2:
			var spot: Vector2 = wall[0] + wall[1] * 0.6 + wall[1].orthogonal() * (i - 0.5) * 0.85
			var at := Vector3(spot.x, 0, spot.y)
			var color := [Color("4f8f5a"), Color("4a6fb0")][i] as Color
			var yaw := rad_to_deg(atan2(wall[1].x, wall[1].y))
			_kit.box("paint", Vector3(0.6, 0.95, 0.62), at + Vector3(0, 0.55, 0), color, 0.06, Vector3(0, yaw + _random.randf_range(-6, 6), 0))
			_kit.box("paint", Vector3(0.68, 0.09, 0.72), at + Vector3(0, 1.06, 0), color.darkened(0.2), 0.04, Vector3(0, yaw, 4))
			yard.box(at + Vector3(0, 0.55, 0), Vector3(0.66, 1.1, 0.66))
	wall = _free_wall(Vector2(_house().end.x, 2.9), 0.9, [Vector2.RIGHT])
	if wall:
		var butt := Vector3(wall[0].x + 0.45, 0, wall[0].y)
		_kit.cylinder("wood", 0.36, 0.4, 1.0, butt, Color("a8703f"))
		for y: float in [0.16, 0.5, 0.84]:
			_kit.cylinder("metal", 0.405, 0.405, 0.05, butt + Vector3(0, y, 0), Color("6b6f80"))
		yard.box(butt + Vector3(0, 0.5, 0), Vector3(0.75, 1.0, 0.75))
	# a vegetable patch with a scarecrow in grandpa's old pajamas
	_kit.box("cloth", Vector3(3.0, 0.14, 1.7), Vector3(-1.4, 0.02, -13.3), Color("5a3d2c"), 0.05)
	for i in 5:
		for k in 3:
			var at := Vector3(-2.6 + i * 0.6, 0.09, -13.85 + k * 0.52)
			for leaf in 6:
				var turned := leaf * TAU / 6.0
				_kit.rod("leaf", at, at + Vector3(cos(turned) * 0.13, 0.2, sin(turned) * 0.13), 0.022, Color("6fbf55"))
			if k == 1:
				_kit.ball("paint", 0.07, at + Vector3(0, 0.03, 0), Color("ff8a3c"), Vector3(1, 0.8, 1), 10)
	var pole := Vector3(0.6, 0, -13.4)
	_kit.box("wood", Vector3(0.09, 2.0, 0.09), pole + Vector3(0, 1.0, 0), Color("a8703f"), 0.02)
	_kit.box("wood", Vector3(1.5, 0.08, 0.08), pole + Vector3(0, 1.35, 0), Color("a8703f"), 0.02, Vector3(0, 0, 4))
	var shirt := func(u: float, v: float) -> Vector3:
		var turned := u * TAU
		var wide := lerpf(0.2, 0.34, v) + 0.02 * sin(turned * 7.0) * v
		return pole + Vector3(cos(turned) * wide, 1.5 - v * 0.85, sin(turned) * wide * 0.6)
	_kit.sheet("fabric", 36, 8, shirt, Color("7ea7e8"))
	for side: float in [-1.0, 1.0]:
		_kit.rod("fabric", pole + Vector3(side * 0.15, 1.36, 0), pole + Vector3(side * 0.68, 1.35 + side * 0.03, 0), 0.085, Color("7ea7e8"))
	_kit.ball("fabric", 0.19, pole + Vector3(0, 1.75, 0), Color("e3c28a"), Vector3(1, 1.1, 1))
	_kit.cylinder("fabric", 0.36, 0.34, 0.03, pole + Vector3(0, 1.88, 0), Color("d9a848"))
	_kit.cylinder("fabric", 0.19, 0.15, 0.2, pole + Vector3(0, 1.9, 0), Color("d9a848"))
	yard.box(pole + Vector3(0, 1, 0), Vector3(0.4, 2, 0.4))
	# a bench by the back wall, and a lamp above it
	wall = _free_wall(Vector2(_house().end.x - 2.6, _house().position.y), 1.7, [Vector2.UP])
	if wall:
		var seat := Vector3(wall[0].x, 0, wall[0].y - 0.1)
		for z: float in [0.0, 0.15, 0.3]:
			_kit.box("wood", Vector3(1.5, 0.045, 0.12), seat + Vector3(0, 0.46, -0.1 - z), Color("c98f58"), 0.012)
		for y: float in [0.62, 0.8]:
			_kit.box("wood", Vector3(1.5, 0.12, 0.04), seat + Vector3(0, y, 0), Color("c98f58"), 0.012, Vector3(8, 0, 0))
		for x: float in [-0.65, 0.65]:
			_kit.box("metal", Vector3(0.06, 0.46, 0.4), seat + Vector3(x, 0.23, -0.25), Color("3a3540"), 0.015)
		yard.box(seat + Vector3(0, 0.4, -0.25), Vector3(1.5, 0.8, 0.5))
	wall = _free_wall(Vector2(HousePlan.DOOR.x, _house().position.y), 0.3, [Vector2.UP])
	if wall:
		var lamp := Vector3(wall[0].x, 2.4, wall[0].y)
		yard.lamp(lamp + Vector3(0, 0, -0.5), Color(1, 0.78, 0.45), 1.1, 5.5)
		_kit.box("metal", Vector3(0.1, 0.1, 0.35), lamp + Vector3(0, 0.05, -0.12), Color("3a3540"), 0.02)
		_kit.box("glow", Vector3(0.18, 0.2, 0.18), lamp + Vector3(0, -0.08, -0.28), Color(1, 0.8, 0.5), 0.04)
