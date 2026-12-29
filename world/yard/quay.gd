class_name Quay
extends Node3D
## Where other houses have a lawn behind them, the houseboat has the harbor: water, a jetty all the way around the hull
## to creep along, ropes, and what floats by. In front of it the land begins.

const MeshKit := preload("res://world/lib/mesh_kit.gd")
## The edge of the land.
const LAND := 5.75
const WATER := -0.34
const WIDE := 1.95
const PLANK := Color("a98a66")
const POST := Color("7d6247")
const ROPE := Color("e2cf9f")

var yard: Yard

var _kit := MeshKit.new(17)
var _random := RandomNumberGenerator.new()
var _floating: Array[Node3D] = []
var _time := 0.0


func _init(the_yard: Yard) -> void:
	yard = the_yard
	_random.seed = 9


func _ready() -> void:
	_add_water()
	_add_wall()
	_add_jetty()
	_add_moorings()
	_add_far_shore()
	_kit.commit(self)
	for mesh: GeometryInstance3D in find_children("*", "GeometryInstance3D", true, false):
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _process(delta: float) -> void:
	_time += delta
	for i in _floating.size():
		var thing := _floating[i]
		thing.position.y = WATER + 0.05 * sin(_time * 1.1 + i * 1.7)
		thing.rotation.z = 0.07 * sin(_time * 0.9 + i)
		thing.rotation.x = 0.05 * sin(_time * 0.7 + i * 2.0)


func _add_water() -> void:
	var node := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(110, 70)
	plane.subdivide_width = 54
	plane.subdivide_depth = 34
	node.mesh = plane
	node.position = Vector3(Yard.DOOR_X, WATER, LAND - 35.0)
	node.material_override = StreetSet.living("harbor", preload("res://world/yard/harbor.gdshader"))
	add_child(node)


## Big old stones hold back the land, with tires for boats that park by ear.
func _add_wall() -> void:
	for i in 60:
		var x := -40.0 + i * 1.5
		_kit.box("stone", Vector3(1.46, 0.6, 0.5), Vector3(x, -0.27, LAND + 0.2), Color("8f8fa2").darkened(_random.randf() * 0.2), 0.06)
	for x: float in [-7.9, 14.6]:
		for k in 14:
			var turned := k * TAU / 14.0
			_kit.ball("paint", 0.13, Vector3(x + cos(turned) * 0.26, -0.2 + sin(turned) * 0.26, LAND - 0.12), Color("2c2a33"), Vector3.ONE, 8)


## Planks around the hull. They end at the walls, because the rooms have floors of their own.
func _add_jetty() -> void:
	var hull := HousePlan.bounds(yard.house_id)
	var shape: HouseShape = yard.outside.shapes[0]
	var around := Rect2(hull.position - Vector2(WIDE, WIDE), hull.size + Vector2(WIDE, WIDE) * 2.0)
	around.end.y = LAND
	var gap := 0.235
	for i in int(around.size.x / gap):
		var x := around.position.x + (i + 0.5) * gap
		for strip: Vector2 in [Vector2(around.position.y, hull.position.y - 0.14), Vector2(hull.end.y + 0.14, around.end.y)]:
			_plank(Vector2(x, (strip.x + strip.y) / 2.0), Vector2(gap - 0.02, strip.y - strip.x))
	for i in int(hull.size.y / gap) + 2:
		var z := hull.position.y + i * gap
		for strip: Vector2 in [Vector2(around.position.x, hull.position.x - 0.14), Vector2(hull.end.x + 0.14, around.end.x)]:
			_plank(Vector2((strip.x + strip.y) / 2.0, z), Vector2(strip.y - strip.x, gap - 0.02))
	# the notch beside the wheelhouse
	for i in int(hull.size.x / gap) + 1:
		var x := hull.position.x + i * gap
		var from := hull.position.y - 0.14
		var to := from
		while to < hull.end.y and not shape.has(Vector2(x, to + 0.1), 0.16):
			to += 0.1
		if to - from > 0.35:
			_plank(Vector2(x, (from + to) / 2.0), Vector2(gap - 0.02, to - from))
	# posts with a rope that hangs through, too high to climb over with full hands
	var corners: Array[Vector2] = [Vector2(around.position.x, LAND), around.position, Vector2(around.end.x, around.position.y), Vector2(around.end.x, LAND)]
	for i in 3:
		var way := corners[i + 1] - corners[i]
		var middle := (corners[i] + corners[i + 1]) / 2.0
		yard.box(Vector3(middle.x, 1.0, middle.y), Vector3(absf(way.x) + 0.2, 2.0, absf(way.y) + 0.2))
		var count := roundi(way.length() / 2.1)
		for k in count + int(i == 2):
			var spot := corners[i] + way * k / count
			_post(Vector3(spot.x, 0, spot.y))
			if k < count:
				var next := corners[i] + way * (k + 1) / count
				_rope(Vector3(spot.x, 0.84, spot.y), Vector3(next.x, 0.84, next.y), 0.2)
	# Beyond the jetty nobody walks on water.
	yard.box(Vector3(around.position.x - 0.9, 1.0, LAND), Vector3(1.7, 2.0, 0.2))
	yard.box(Vector3((around.end.x + 15.6) / 2.0, 1.0, LAND), Vector3(15.6 - around.end.x, 2.0, 0.2))


func _plank(at: Vector2, size: Vector2) -> void:
	_kit.box("wood", Vector3(size.x, 0.05, size.y - _random.randf() * 0.05), Vector3(at.x, -0.024 + _random.randf_range(-0.004, 0.0), at.y), PLANK.darkened(_random.randf() * 0.24), 0.008, Vector3(0, _random.randf_range(-0.5, 0.5), 0))


func _post(at: Vector3) -> void:
	_kit.cylinder("wood", 0.1, 0.085, 1.5, at + Vector3.DOWN * 0.55, POST.darkened(_random.randf() * 0.15), 12)
	_kit.cylinder("paint", 0.098, 0.092, 0.12, at + Vector3.UP * 0.86, Color("f4ead2"), 12)
	for k in 3:
		_kit.cylinder("fabric", 0.112, 0.112, 0.035, at + Vector3.UP * (0.76 - k * 0.036), ROPE.darkened(0.06 * k), 12)


func _rope(from: Vector3, to: Vector3, sag: float) -> void:
	for i in 8:
		var a := i / 8.0
		var b := (i + 1) / 8.0
		_kit.rod("fabric", from.lerp(to, a) + Vector3.DOWN * sag * 4.0 * a * (1.0 - a), from.lerp(to, b) + Vector3.DOWN * sag * 4.0 * b * (1.0 - b), 0.022, ROPE, 6)


## Two bollards keep the home from going for a walk. One of them wears a hat.
func _add_moorings() -> void:
	for x: float in [-6.6, 13.0]:
		var at := Vector3(x, 0, LAND + 0.55)
		_kit.lathe("metal", PackedVector2Array([Vector2(0, 0), Vector2(0.24, 0), Vector2(0.24, 0.06), Vector2(0.13, 0.12), Vector2(0.12, 0.38), Vector2(0.22, 0.44), Vector2(0.22, 0.52), Vector2(0, 0.58)]), at, Color("b8473d"), 18)
		for k in 4:
			_kit.cylinder("fabric", 0.155, 0.155, 0.045, at + Vector3(0, 0.15 + k * 0.045, 0), ROPE.darkened(0.05 * (k % 2)), 14)
		var hull := HousePlan.bounds(yard.house_id)
		_rope(at + Vector3(0, 0.25, 0), Vector3(hull.position.x - 0.1 if x < 0.0 else hull.end.x + 0.1, 0.9, hull.end.y - 0.3), 0.12)
		yard.box(at + Vector3.UP * 0.3, Vector3(0.5, 0.6, 0.5))
	var hat := Vector3(13.0, 0.56, LAND + 0.55)
	_kit.cylinder("fabric", 0.19, 0.2, 0.07, hat, Color("23314f"), 18)
	_kit.ball("fabric", 0.22, hat + Vector3(0, 0.1, 0), Color("f4ead2"), Vector3(1.05, 0.45, 1.05), 16)


func _add_far_shore() -> void:
	yard.piece("lighthouse", Vector3(-17.0, -1.4, -42.0), 0.5, 1.0, false)
	for i in 9:
		_kit.ball("stone", 3.0, Vector3(-22.0 + i * 1.6, -1.7, -43.0 + 2.0 * sin(i * 2.1)), Color("4d5570"), Vector3(1.0, 0.7 + 0.2 * sin(i * 1.7), 1.0), 10)
	# buoys, and a duck who thinks he is one
	for thing: Array in [[Vector3(-10.8, 0, -1.0), Color("d9483b")], [Vector3(16.6, 0, -8.6), Color("e0a63c")], [Vector3(2.0, 0, -11.8), Color("d9483b")]]:
		var buoy := Node3D.new()
		buoy.position = thing[0]
		var kit := MeshKit.new(3)
		kit.lathe("paint", PackedVector2Array([Vector2(0, -0.2), Vector2(0.42, -0.1), Vector2(0.46, 0.08), Vector2(0.4, 0.22), Vector2(0.2, 0.32), Vector2(0.13, 0.85), Vector2(0, 0.88)]), Vector3.ZERO, thing[1], 20)
		kit.cylinder("paint", 0.465, 0.465, 0.07, Vector3(0, 0.04, 0), Color("f4ead2"), 20)
		kit.ball("glow", 0.1, Vector3(0, 0.98, 0), Color(1.0, 0.72, 0.4), Vector3.ONE, 12)
		kit.commit(buoy)
		add_child(buoy)
		_floating.append(buoy)
	var duck := Node3D.new()
	duck.position = Vector3(5.6, 0, -10.4)
	duck.rotation.y = 0.7
	var kit := MeshKit.new(3)
	var yellow := Color("f7c93e")
	kit.lathe("gloss", PackedVector2Array([Vector2(0, -0.06), Vector2(0.34, -0.02), Vector2(0.48, 0.18), Vector2(0.44, 0.4), Vector2(0.24, 0.56), Vector2(0, 0.58)]), Vector3.ZERO, yellow, 22)
	kit.box("gloss", Vector3(0.26, 0.18, 0.4), Vector3(0, 0.46, -0.42), yellow, 0.08, Vector3(38, 0, 0))
	kit.ball("gloss", 0.29, Vector3(0, 0.78, 0.16), yellow, Vector3.ONE, 20)
	kit.box("gloss", Vector3(0.28, 0.08, 0.24), Vector3(0, 0.74, 0.46), Color("e8742c"), 0.035, Vector3(-8, 0, 0))
	for side: float in [-1.0, 1.0]:
		kit.ball("gloss", 0.05, Vector3(side * 0.12, 0.86, 0.4), Color("23202a"), Vector3.ONE, 10)
	kit.cylinder("glow", 0.05, 0.07, 0.1, Vector3(0, 1.06, 0.16), Color(1.0, 0.72, 0.4), 12)
	kit.commit(duck)
	add_child(duck)
	_floating.append(duck)
