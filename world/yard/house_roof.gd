class_name HouseRoof
extends RefCounted
## Roofs, towers, chimneys and everything else on top of HouseOutside. An L-shaped house gets one roof for each wing.

const OVER := 0.6
const SNOW := HouseOutside.SNOW
const GOLD := Color("e0aa3c")
## How steep the roof is: meters up for each meter in. Missing houses have a roof of another kind.
const STEEP := {"cottage": 0.57, "townhouse": 0.62, "manor": 0.4, "lighthouse": 0.5, "mansion": 0.56, "chalet": 0.42}
## These show their pointed end to the street.
const FRONT_GABLES := ["townhouse", "manor", "chalet"]

var o: HouseOutside

var _kit: MeshKit
var _base := 3.0
## The largest roof, for putting things on: its rectangle, whether the ridge runs along x, and how high it is.
var _main := Rect2()
var _is_along_x := true
var _rise := 0.0

const MeshKit := preload("res://world/lib/mesh_kit.gd")


func _init(outside: HouseOutside) -> void:
	o = outside
	_kit = o.kit
	_base = o.top()


func build() -> void:
	var shape := o.shapes[-1]
	var rects: Array[Rect2] = shape.pieces()
	if shape.area() > shape.bounds.get_area() * 0.86:
		rects = [shape.bounds]
	_main = rects[0]
	match o.house_id:
		"toyworks": _saw_teeth(rects)
		"igloo": _ice_dome(rects)
		"observatory": _observatory(rects, shape)
		"houseboat": _upper_deck(rects)
		"submarine": _tower_top(shape)
		_:
			_gables(rects)
	if o.shapes.size() > 1 and o.house_id != "submarine":
		_terrace(o.shapes[0].below(shape))
	for corner in o.turrets():
		if o.house_id == "lighthouse":
			_lighthouse(corner)
		else:
			_turret(corner)


func _gables(rects: Array[Rect2]) -> void:
	var steep: float = STEEP.get(o.house_id, 0.5)
	_is_along_x = not o.house_id in FRONT_GABLES
	_rise = steep * ((_main.size.y if _is_along_x else _main.size.x) / 2.0 + OVER)
	_gable(_main, _is_along_x, _rise)
	for rect in rects.slice(1):
		# The ridge of a wing runs into the roof beside it.
		var mate: Rect2 = _main
		for other in rects:
			if other != rect and other.grow(0.1).intersects(rect):
				mate = other
				break
		var is_beside: bool = rect.end.x <= mate.position.x + 0.1 or rect.position.x >= mate.end.x - 0.1
		var longer: Rect2 = rect
		if is_beside:
			longer = rect.expand(Vector2(mate.get_center().x, rect.get_center().y))
		else:
			longer = rect.expand(Vector2(rect.get_center().x, mate.get_center().y))
		_gable(longer, is_beside, minf(_rise * 0.86, steep * ((rect.size.y if is_beside else rect.size.x) / 2.0 + OVER)))
	match o.house_id:
		"cottage":
			for x: float in [_main.position.x + 2.9, _main.end.x - 3.4]:
				_dormer(x)
			_chimney(Vector2(_main.get_center().x - 3.8, _main.get_center().y + 2.1))
			_weather_vane(Vector2(_main.position.x + 0.6, _main.get_center().y))
		"townhouse":
			_attic_window()
			_balcony(2.6)
			_chimney(Vector2(_main.get_center().x + 2.0, _main.get_center().y - 1.0))
		"manor":
			_round_picture(true)
			_chimney(Vector2(_main.get_center().x - 3.4, _main.get_center().y))
			_chimney(Vector2(_main.get_center().x + 3.4, _main.get_center().y - 2.0))
			_weather_vane(Vector2(_main.get_center().x, _main.end.y - 0.3))
		"lighthouse":
			for x: float in [_main.get_center().x - 1.5, _main.end.x - 3.2]:
				_dormer(x)
			_chimney(Vector2(_main.get_center().x + 2.6, _main.get_center().y + 1.2))
		"mansion":
			# a middle part with a clock, and gold on every edge
			var front := _front_z()
			var middle := Rect2(HousePlan.DOOR.x - 2.7, _main.get_center().y, 5.4, front - _main.get_center().y + 0.02)
			_gable(middle, false, minf(_rise * 0.95, 3.3))
			_round_picture(false, Vector3(middle.get_center().x, _base + 1.15, front + HouseOutside.THICK + 0.05))
			for x: float in [_main.position.x + 1.6, _main.end.x - 1.6]:
				_chimney(Vector2(x, _main.get_center().y - 1.6))
		"chalet":
			_attic_window()
			_balcony(6.4)
			_chimney(Vector2(_main.get_center().x + 3.2, _main.get_center().y))


## The wall of the highest story that is closest to the street.
func _front_z() -> float:
	return o.shapes[-1].bounds.end.y


## How high the main roof is here.
func _height(at: Vector2) -> float:
	var half := (_main.size.y if _is_along_x else _main.size.x) / 2.0 + OVER
	var off := absf(at.y - _main.get_center().y if _is_along_x else at.x - _main.get_center().x)
	var v := clampf(1.0 - off / half, 0.0, 1.0)
	return _base - 0.12 + _rise * v - 0.32 * sin(v * PI) - 0.1


## One roof with two slopes. "along x" says which way the ridge runs. The rectangle is that of the walls.
func _gable(rect: Rect2, is_along_x: bool, rise: float) -> void:
	var a0 := (rect.position.x if is_along_x else rect.position.y) - OVER
	var a1 := (rect.end.x if is_along_x else rect.end.y) + OVER
	var c0 := (rect.position.y if is_along_x else rect.position.x) - OVER
	var c1 := (rect.end.y if is_along_x else rect.end.x) + OVER
	var ridge := (c0 + c1) / 2.0
	var half := (c1 - c0) / 2.0
	var low := _base - 0.12
	var sag := 0.014 * (a1 - a0)
	var place := func(a: float, c: float, y: float) -> Vector3:
		return Vector3(a, y, c) if is_along_x else Vector3(c, y, a)
	# Curves in a little on the way up, and hangs in the middle, like an old roof.
	var height := func(u: float, v: float) -> float:
		return low + rise * v - sag * sin(u * PI) * v - 0.32 * sin(clampf(v, 0.0, 1.0) * PI) * minf(1.0, half / 4.0)
	var gold: Color = o.look.get("band", o.trim)
	for side: float in [1.0, -1.0]:
		var edge := c1 if side > 0.0 else c0
		var is_turned := (side < 0.0) != (not is_along_x)
		var slope := func(u: float, v: float) -> Vector3:
			var along := 1.0 - u if is_turned else u
			return place.call(lerpf(a0, a1, along), edge - side * half * v, height.call(along, v))
		_tiles(slope, half, a1 - a0)
		_long_box("paint", place.call(a0, edge, low - 0.02), place.call(a1, edge, low - 0.02), Vector2(0.1, 0.24), o.trim, 0.03)
		_kit.rod("metal", place.call(a0, edge + side * 0.1, low - 0.02), place.call(a1, edge + side * 0.1, low - 0.02), 0.075, o.accent)
		_long_box("paint", place.call(a0, edge - side * (OVER / 2.0 + 0.1), low - 0.06), place.call(a1, edge - side * (OVER / 2.0 + 0.1), low - 0.06), Vector2(OVER + 0.2, 0.05), o.trim.darkened(0.1), 0.0)
		if o.is_snowy:
			_blanket(place, height, a0, a1, edge, side, half, is_turned, is_along_x)
	for end: float in [-1.0, 1.0]:
		var a := (a0 + OVER - HouseOutside.THICK) if end < 0.0 else (a1 - OVER + HouseOutside.THICK)
		var is_turned := (end < 0.0) == is_along_x
		var wall := func(u: float, v: float) -> Vector3:
			var c := lerpf(c0 + 0.1, c1 - 0.1, u if is_turned else 1.0 - u)
			var peak := 1.0 - absf(c - ridge) / half
			return place.call(a, c, lerpf(low - 0.1, height.call(0.0, peak) - 0.05, v))
		_kit.sheet("siding", 32, 2, wall, o.wall_color)
		for side: float in [1.0, -1.0]: # boards along the edge of the roof
			var edge := c1 if side > 0.0 else c0
			var before: Vector3 = place.call(a0 if end < 0.0 else a1, edge, low - 0.05)
			for i in range(1, 9):
				var next: Vector3 = place.call(a0 if end < 0.0 else a1, edge - side * half * i / 8.0, height.call(0.0, i / 8.0) - 0.05)
				_kit.rod("paint", before, next, 0.1, gold)
				before = next
	var count := maxi(4, roundi((a1 - a0) / 0.75))
	for i in count: # ridge tiles
		var u := (i + 0.5) / count
		var at: Vector3 = place.call(lerpf(a0, a1, u), ridge, height.call(u, 1.0) + 0.03)
		var size := Vector3((a1 - a0) / count + 0.05, 0.12, 0.36)
		_kit.box("shingles", size if is_along_x else Vector3(size.z, size.y, size.x), at, o.roof_color.darkened(0.12), 0.04)


## A box from one point to another along x or z.
func _long_box(mat: String, from: Vector3, to: Vector3, size: Vector2, color: Color, radius: float) -> void:
	var way := (to - from).abs()
	_kit.box(mat, Vector3(way.x, size.y, size.x) if way.x > way.z else Vector3(size.x, size.y, way.z), (from + to) / 2.0, color, radius)


## Rows of overlapping tiles on a curved slope.
func _tiles(shape: Callable, run: float, long: float) -> void:
	var rows := clampi(roundi(run * 2.0), 5, 18)
	for row in rows:
		var v0 := row / float(rows)
		var v1 := minf(1.0, (row + 1.18) / rows)
		var course := func(u: float, v: float) -> Vector3:
			var at: Vector3 = shape.call(u, lerpf(v0, v1, v))
			return at + Vector3(0, 0.085 * (1.0 - v) + 0.012 * sin(u * long * 11.0 + row * 2.0), 0)
		_kit.sheet("shingles", maxi(8, roundi(long * 2.8)), 1, course, o.roof_color.lightened(0.05 * (row % 3)))


## Snow on one slope, and icicles along its edge.
func _blanket(place: Callable, height: Callable, a0: float, a1: float, edge: float, side: float, half: float, is_turned: bool, is_along_x: bool) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = 12
	var long := a1 - a0
	var blanket := func(u: float, v: float) -> Vector3:
		var along := 1.0 - u if is_turned else u
		var x := along * long
		var hem := 0.1 * sin(x * 1.8) + 0.07 * sin(x * 4.5 + 1.0)
		var up := lerpf(-0.012, 1.0, v) + hem * 0.12 * (1.0 - v)
		var thick := 0.27 + 0.05 * sin(x * 1.35 + v * 9.0) + 0.04 * sin(x * 3.0 - v * 17.0)
		thick *= smoothstep(0.0, 0.05, v) * 0.75 + 0.25
		return place.call(lerpf(a0 - 0.05, a1 + 0.05, along), edge - side * half * up, height.call(along, up) + thick)
	_kit.sheet("paint", maxi(12, roundi(long * 5.0)), 26, blanket, SNOW)
	for i in roundi(long * 3.2):
		var a := lerpf(a0 + 0.2, a1 - 0.2, (i + random.randf()) / roundi(long * 3.2))
		if is_along_x and side > 0.0 and absf(a - o.door_x) < 1.7:
			continue
		_icicle(place.call(a, edge + side * 0.1, _base - 0.18), random.randf_range(0.12, 0.5))


func _icicle(at: Vector3, long: float) -> void:
	_kit.lathe("paint", PackedVector2Array([Vector2(0, 0), Vector2(0.012, long * 0.4), Vector2(0.032, long), Vector2(0, long + 0.02)]), at + Vector3.DOWN * long, Color("bfe4ff"), 8)


func _dormer(x: float) -> void:
	var z := _main.end.y + OVER - 2.25
	var y := _height(Vector2(x, z)) + 0.05
	_kit.box("siding", Vector3(1.7, 1.9, 2.2), Vector3(x, y + 0.05, z - 0.9), o.wall_color, 0.0)
	_kit.box("paint", Vector3(1.2, 1.1, 0.08), Vector3(x, y + 0.25, z + 0.22), o.trim, 0.03)
	o.add_pane(Vector3(x, y + 0.25, z + 0.281), Vector2(0.98, 0.88), 0.0)
	_kit.box("paint", Vector3(0.05, 0.9, 0.04), Vector3(x, y + 0.25, z + 0.29), o.trim, 0.01)
	_kit.box("paint", Vector3(0.98, 0.05, 0.04), Vector3(x, y + 0.25, z + 0.29), o.trim, 0.01)
	for side: float in [-1.0, 1.0]:
		_kit.box("shingles", Vector3(1.35, 0.1, 2.7), Vector3(x + side * 0.52, y + 1.3, z - 0.8), o.roof_color, 0.03, Vector3(0, 0, -side * 38.0))
		_kit.box("paint", Vector3(1.38, 0.14, 0.08), Vector3(x + side * 0.52, y + 1.28, z + 0.56), o.trim, 0.02, Vector3(0, 0, -side * 38.0))
	_kit.box("siding", Vector3(0.9, 0.9, 0.1), Vector3(x, y + 1.0, z + 0.14), o.wall_color, 0.0, Vector3(0, 0, 45))


## A flat deck with a railing, a little bridge, a funnel, and a mast with a gull on it. Laundry instead of flags.
func _upper_deck(rects: Array[Rect2]) -> void:
	var red := Color("d0503f")
	var cream := Color("f4ead2")
	for rect in rects:
		var area := rect.grow(0.42)
		var middle := Vector3(area.get_center().x, _base + 0.02, area.get_center().y)
		_kit.box("paint", Vector3(area.size.x, 0.2, area.size.y), middle, o.roof_color, 0.05)
		_kit.box("paint", Vector3(area.size.x + 0.06, 0.07, area.size.y + 0.06), middle + Vector3.UP * 0.1, cream, 0.025)
	var deck := _main.grow(0.34)
	var y := _base + 0.14
	for i in int(deck.size.y / 0.3):
		_kit.box("wood", Vector3(deck.size.x - 0.3, 0.03, 0.27), Vector3(deck.get_center().x, y, deck.position.y + 0.15 + (i + 0.5) * 0.29), Color("b98f62").darkened(0.05 * (i * 7 % 4)), 0.006)
	# the railing
	var edge := deck.grow(-0.1)
	var corners: Array[Vector2] = [edge.position, Vector2(edge.end.x, edge.position.y), edge.end, Vector2(edge.position.x, edge.end.y)]
	for i in 4:
		var from := corners[i]
		var to := corners[(i + 1) % 4]
		var count := roundi(from.distance_to(to) / 1.15)
		for k in count:
			var at := from.lerp(to, float(k) / count)
			_kit.rod("paint", Vector3(at.x, y, at.y), Vector3(at.x, y + 0.82, at.y), 0.035, cream, 8)
			_kit.ball("paint", 0.055, Vector3(at.x, y + 0.86, at.y), red, Vector3.ONE, 10)
		for high: float in [0.42, 0.8]:
			_kit.rod("paint", Vector3(from.x, y + high, from.y), Vector3(to.x, y + high, to.y), 0.026, cream, 8)
	for x: float in [_main.position.x + 2.6, _main.end.x - 2.0]:
		var at := Vector3(x, y + 0.45, edge.end.y + 0.07)
		for k in 20:
			var turned := k * TAU / 20.0
			_kit.ball("paint", 0.085, at + Vector3(cos(turned) * 0.29, sin(turned) * 0.29, 0), red if k % 5 < 3 else cream, Vector3(1.0, 1.0, 0.8), 8)
	var board := Vector3(o.door_x, y + 0.42, edge.end.y + 0.08)
	_kit.box("wood", Vector3(2.9, 0.52, 0.06), board, Color("23314f"), 0.04, Vector3(0, 0, -1.5))
	_kit.box("paint", Vector3(2.76, 0.4, 0.06), board + Vector3(0, 0, 0.012), cream, 0.03, Vector3(0, 0, -1.5))
	var words := Label3D.new()
	words.text = HouseOutside.SIGNS[o.house_id]
	words.font_size = 96
	words.pixel_size = 0.0026
	words.modulate = Color("8f2f28")
	words.outline_size = 0
	words.shaded = true
	words.position = board + Vector3(0, 0, 0.05)
	words.rotation.z = deg_to_rad(-1.5)
	o.add_child(words)
	# the bridge: nobody has been up here in years, except the plants
	var bridge := Vector3(_main.end.x - 3.1, y, _main.get_center().y + 1.2)
	_kit.box("siding", Vector3(3.2, 1.7, 2.6), bridge + Vector3.UP * 0.85, o.wall_color, 0.0)
	_kit.box("paint", Vector3(3.24, 0.24, 2.64), bridge + Vector3.UP * 0.12, red, 0.02)
	_kit.box("paint", Vector3(3.9, 0.16, 3.3), bridge + Vector3.UP * 1.78, o.roof_color, 0.06, Vector3(-3, 0, 0))
	for x: float in [-0.98, 0.0, 0.98]:
		_kit.box("paint", Vector3(0.92, 0.84, 0.07), bridge + Vector3(x, 1.05, 1.31), o.trim, 0.03)
		o.add_pane(bridge + Vector3(x, 1.05, 1.36), Vector2(0.74, 0.66), 0.0)
	for k in 14:
		var spot := bridge + Vector3(-1.4 + k * 0.215, 0.56 + 0.06 * sin(k * 2.3), 1.44)
		_kit.ball("leaf", 0.12, spot, Color("4f9a48").lightened(0.06 * (k % 3)), Vector3(1, 0.8, 0.8), 8)
		if k % 2:
			_kit.ball("paint", 0.045, spot + Vector3(0, 0.08, 0.07), [red, Color("ffd257"), cream][k % 3], Vector3.ONE, 8)
	_kit.box("wood", Vector3(3.1, 0.14, 0.26), bridge + Vector3(0, 0.42, 1.44), Color("a8703f"), 0.02)
	# the funnel, a bit bent from a bridge that was lower than it looked
	var funnel := Vector3(_main.position.x + 3.0, y, _main.get_center().y - 0.6)
	var bands: Array[Color] = [red, red, cream, red, Color("2c2a33")]
	for i in 5:
		_kit.cylinder("paint", 0.56 - i * 0.02, 0.54 - i * 0.02, 0.47, funnel + Vector3(-0.03 * i * i, i * 0.44, 0), bands[i], 24)
	_kit.cylinder("paint", 0.54, 0.54, 0.1, funnel + Vector3(-0.48, 2.17, 0), cream, 24)
	_kit.rod("metal", funnel + Vector3(0.72, 0, 0.1), funnel + Vector3(0.6, 1.5, 0.1), 0.07, GOLD, 12)
	_kit.lathe("metal", PackedVector2Array([Vector2(0.07, 0), Vector2(0.09, 0.1), Vector2(0.2, 0.24), Vector2(0.17, 0.25), Vector2(0, 0.12)]), funnel + Vector3(0.6, 1.48, 0.1), GOLD, 16)
	# the mast
	var mast := Vector3(_main.get_center().x - 0.4, y, _main.get_center().y + 2.2)
	_kit.rod("wood", mast, mast + Vector3.UP * 4.2, 0.09, Color("a8703f"), 12, 0.05)
	_kit.rod("wood", mast + Vector3(-0.9, 3.2, 0), mast + Vector3(0.9, 3.2, 0), 0.04, Color("a8703f"), 8)
	for side: float in [-1.0, 1.0]:
		var far := Vector3(_main.position.x + 0.1 if side < 0.0 else _main.end.x - 0.4, y + (0.8 if side < 0.0 else 1.9), mast.z)
		var top := mast + Vector3.UP * 3.9
		var last := top
		for i in 9:
			var part := (i + 1) / 9.0
			var next := top.lerp(far, part) + Vector3.DOWN * 1.3 * part * (1.0 - part)
			_kit.rod("fabric", last, next, 0.012, cream, 5)
			if i > 0 and i < 8:
				_sock(next, [red, Color("ffd257"), Color("3f8f8a"), cream][(i + int(side > 0.0)) % 4], i % 2 == 0)
			last = next
	# a gull that has seen it all
	var gull := mast + Vector3.UP * 4.24
	_kit.ball("paint", 0.2, gull + Vector3(0, 0.16, 0), Color("fbf8f0"), Vector3(1.5, 0.9, 0.9), 14)
	_kit.ball("paint", 0.17, gull + Vector3(-0.04, 0.21, 0), Color("a9b3c2"), Vector3(1.6, 0.7, 1.12), 12)
	_kit.ball("paint", 0.13, gull + Vector3(0.26, 0.38, 0), Color("fbf8f0"), Vector3.ONE, 12)
	_kit.box("paint", Vector3(0.2, 0.05, 0.05), gull + Vector3(0.43, 0.36, 0), Color("e8a03c"), 0.02, Vector3(0, 0, -8))
	for side: float in [-1.0, 1.0]:
		_kit.ball("gloss", 0.022, gull + Vector3(0.32, 0.42, side * 0.095), Color("23202a"), Vector3.ONE, 8)


func _sock(at: Vector3, color: Color, is_left: bool) -> void:
	_kit.box("fabric", Vector3(0.15, 0.36, 0.05), at + Vector3.DOWN * 0.2, color, 0.025)
	_kit.box("fabric", Vector3(0.27, 0.14, 0.05), at + Vector3(0.06 if is_left else -0.06, -0.38, 0), color, 0.025)
	_kit.box("fabric", Vector3(0.16, 0.07, 0.055), at + Vector3.DOWN * 0.05, Color("f4ead2"), 0.02)


## A crooked chimney.
func _chimney(at: Vector2) -> void:
	var y := _height(at) - 0.5
	for i in 5:
		_kit.box("brick", Vector3(0.95 - i * 0.03, 0.62, 0.95 - i * 0.03), Vector3(at.x + 0.02 * i * i, y + i * 0.56, at.y), Color.WHITE, 0.03, Vector3(0, i * 4.0, -2.0 - i))
	_kit.box("stone", Vector3(1.15, 0.16, 1.15), Vector3(at.x + 0.35, y + 2.75, at.y), HouseOutside.STONE, 0.05, Vector3(0, 18, -7))
	for x: float in [0.15, 0.6]:
		_kit.cylinder("paint", 0.16, 0.12, 0.5, Vector3(at.x + x, y + 2.8, at.y), Color("cf7146"))
	if o.is_snowy:
		_kit.box("paint", Vector3(1.0, 0.2, 1.0), Vector3(at.x + 0.35, y + 2.9, at.y), SNOW, 0.09, Vector3(0, 18, -7))


## A golden goose that turns with the wind.
func _weather_vane(at: Vector2) -> void:
	var y := _height(at) + 0.1
	var top := Vector3(at.x, y + 1.0, at.y)
	_kit.rod("metal", Vector3(at.x, y - 0.3, at.y), top, 0.03, Color("3a3540"))
	_kit.rod("metal", top + Vector3(-0.5, -0.28, 0), top + Vector3(0.5, -0.28, 0), 0.02, GOLD)
	_kit.lathe_at("metal", PackedVector2Array([Vector2(0.09, 0), Vector2(0, 0.2)]), Transform3D(Basis(Vector3.BACK, PI / 2.0), top + Vector3(-0.48, -0.28, 0)), GOLD, 8)
	_kit.ball("metal", 0.24, top + Vector3(0.05, 0.16, 0), GOLD, Vector3(1.35, 0.8, 0.5), 14)
	_kit.rod("metal", top + Vector3(-0.16, 0.2, 0), top + Vector3(-0.26, 0.56, 0), 0.055, GOLD)
	_kit.ball("metal", 0.095, top + Vector3(-0.28, 0.6, 0), GOLD, Vector3(1.2, 1, 0.8), 12)
	_kit.rod("metal", top + Vector3(-0.34, 0.6, 0), top + Vector3(-0.52, 0.56, 0), 0.035, Color("d8693a"), 8, 0.01)


## A lit window high up under the point of the roof.
func _attic_window() -> void:
	var at := Vector3(_main.get_center().x, _base + _rise * 0.36, _front_z() + HouseOutside.THICK)
	_kit.box("paint", Vector3(1.4, 1.4, 0.09), at + Vector3(0, 0, 0.04), o.trim, 0.03)
	o.add_pane(at + Vector3(0, 0, 0.096), Vector2(1.14, 1.14), 0.0)
	_kit.box("paint", Vector3(0.05, 1.14, 0.04), at + Vector3(0, 0, 0.11), o.trim, 0.01)
	_kit.box("paint", Vector3(1.14, 0.05, 0.04), at + Vector3(0, 0, 0.11), o.trim, 0.01)
	for side: float in [-1.0, 1.0]:
		_kit.box("paint", Vector3(0.38, 1.3, 0.07), at + Vector3(side * 0.93, 0, 0.04), o.accent if o.accent.s > 0.2 else o.roof_color, 0.02)


## A railing below the attic window, or above the front door.
func _balcony(wide: float) -> void:
	var is_chalet := o.house_id == "chalet"
	var x := _main.get_center().x if is_chalet else o.door_x
	var y := _base + 0.12 if is_chalet else HouseOutside.TOP + 0.12
	var z := _front_z() + HouseOutside.THICK
	var wood := Color("6b3f22")
	var mat := "wood" if is_chalet else "metal"
	var color := wood if is_chalet else Color("3a3540")
	_kit.box("wood" if is_chalet else "stone", Vector3(wide, 0.12, 0.85), Vector3(x, y, z + 0.42), wood if is_chalet else Color("fff0dc"), 0.02)
	for i in 3:
		_kit.box("wood" if is_chalet else "paint", Vector3(0.14, 0.4, 0.14), Vector3(x + (i - 1) * (wide / 2.0 - 0.3), y - 0.2, z + 0.12), wood if is_chalet else Color("fff0dc"), 0.03)
	_kit.box(mat, Vector3(wide, 0.07, 0.08), Vector3(x, y + 0.85, z + 0.8), color, 0.015)
	var count := roundi(wide / 0.26)
	for i in count + 1:
		var at := Vector3(x - wide / 2.0 + wide * i / count, y + 0.45, z + 0.8)
		_kit.box(mat, Vector3(0.15 if is_chalet else 0.03, 0.8, 0.03), at, color.lightened(0.05 * (i % 2)), 0.012)
	for side: float in [-1.0, 1.0]:
		_kit.box(mat, Vector3(0.07, 0.07, 0.8), Vector3(x + side * wide / 2.0, y + 0.85, z + 0.42), color, 0.015)
	if is_chalet:
		_kit.box("wood", Vector3(wide - 0.3, 0.2, 0.24), Vector3(x, y + 0.72, z + 0.97), Color("a8703f"), 0.02)
		for i in 9:
			_kit.ball("paint", 0.13, Vector3(x + (i - 4) * wide * 0.105, y + 0.86, z + 0.97), Color("d8404a") if i % 2 == 0 else Color("fff3da"), Vector3(1, 0.8, 1), 10)
		if o.is_snowy:
			_kit.box("paint", Vector3(wide, 0.1, 0.16), Vector3(x, y + 0.93, z + 0.8), SNOW, 0.045)


## A round window with a goose on it, or a clock.
func _round_picture(is_goose: bool, where := Vector3.INF) -> void:
	var at := where if where != Vector3.INF else Vector3(_main.get_center().x, _base + _rise * 0.42, _front_z() + HouseOutside.THICK + 0.05)
	var front := Basis(Vector3.RIGHT, PI / 2.0)
	_kit.lathe_at("paint", PackedVector2Array([Vector2(0, 0), Vector2(0.74, 0), Vector2(0.74, 0.07), Vector2(0.62, 0.1), Vector2(0, 0.1)]), Transform3D(front, at), GOLD if not is_goose else o.trim, 32)
	_kit.lathe_at("glow", PackedVector2Array([Vector2(0.6, 0), Vector2(0, 0.012)]), Transform3D(front, at + Vector3(0, 0, 0.1)), Color(0.8, 0.55, 0.28) if is_goose else Color(0.78, 0.74, 0.62), 32)
	if is_goose:
		_kit.ball("paint", 0.27, at + Vector3(0.05, -0.12, 0.12), Color("5a3d2c"), Vector3(1.2, 0.75, 0.1), 16)
		_kit.rod("paint", at + Vector3(-0.17, -0.05, 0.12), at + Vector3(-0.22, 0.26, 0.12), 0.055, Color("5a3d2c"))
		_kit.ball("paint", 0.09, at + Vector3(-0.25, 0.29, 0.12), Color("5a3d2c"), Vector3(1.25, 1, 0.3), 12)
		_kit.rod("paint", at + Vector3(-0.3, 0.28, 0.12), at + Vector3(-0.44, 0.25, 0.12), 0.03, Color("5a3d2c"), 6, 0.008)
		return
	for i in 12:
		var turned := TAU * i / 12.0
		_kit.box("paint", Vector3(0.035, 0.1, 0.02), at + Vector3(sin(turned) * 0.49, cos(turned) * 0.49, 0.12), Color("3a2a4a"), 0.0, Vector3(0, 0, -rad_to_deg(turned)))
	_kit.box("paint", Vector3(0.045, 0.34, 0.02), at + Vector3(0.09, 0.13, 0.13), Color("3a2a4a"), 0.0, Vector3(0, 0, -35))
	_kit.box("paint", Vector3(0.04, 0.44, 0.02), at + Vector3(-0.14, 0.13, 0.14), Color("3a2a4a"), 0.0, Vector3(0, 0, 47))


## A flat roof with a railing over rooms that have nothing upstairs.
## The back of a pickle: soft green humps over the hull, warts, a fin, a screw behind and a cork in front. On the tower
## there is a small garden, the periscope in its woolly sleeve, and an aerial.
func _tower_top(tower: HouseShape) -> void:
	var red := Color("c94f3f")
	var cream := Color("f4ead2")
	var hull: HouseShape = o.shapes[0]
	for rect in hull.below(tower).pieces():
		_hump(rect.grow(0.2), HouseOutside.TOP - 0.04, 0.95 if rect.position.y < -2.0 else 0.75)
	for rect in tower.pieces():
		_hump(rect.grow(0.24), _base - 0.04, 0.34)
	var bounds := hull.bounds
	# the fin and the screw at the stern
	var stern := Vector3(bounds.position.x, HouseOutside.TOP + 0.3, -2.9)
	var fin := func(u: float, v: float) -> Vector3:
		return stern + Vector3(0.15 + u * lerpf(2.1, 0.9, v) - 0.25 * v, v * 1.9, 0)
	for side: float in [-0.07, 0.07]:
		var turned := side
		_kit.sheet("paint", 6, 8, func(u: float, v: float) -> Vector3: return fin.call(u if turned > 0.0 else 1.0 - u, v) + Vector3(0, 0, turned), red)
	_kit.rod("paint", fin.call(0.0, 0.0), fin.call(0.0, 1.0), 0.08, red, 10)
	_kit.rod("paint", fin.call(0.0, 1.0), fin.call(1.0, 1.0), 0.08, red, 10)
	_kit.rod("paint", fin.call(1.0, 1.0), fin.call(1.0, 0.0), 0.08, red, 10)
	var screw := Vector3(bounds.position.x - 0.42, 2.55, -2.9)
	_kit.rod("metal", screw + Vector3(0.4, 0, 0), screw, 0.07, GOLD, 12)
	_kit.ball("metal", 0.16, screw, GOLD, Vector3(1.3, 1, 1), 16)
	for i in 3:
		var a := TAU * i / 3.0 + 0.4
		_kit.ball("metal", 0.3, screw + Vector3(0, sin(a) * 0.36, cos(a) * 0.36), GOLD, Vector3(0.16, 0.5 + 0.7 * absf(sin(a)), 0.5 + 0.7 * absf(cos(a))), 16)
	_kit.lathe_at("wood", PackedVector2Array([Vector2(0.42, 0), Vector2(0.36, 0.34), Vector2(0.33, 0.38), Vector2(0, 0.38)]), Transform3D(Basis(Vector3.FORWARD, PI / 2), Vector3(bounds.end.x + 0.14, 2.45, -2.9)), Color("d8b07a"), 26)
	# railing on the tower
	var deck := tower.bounds.grow(-0.1)
	var y := _base + 0.18
	var corners: Array[Vector2] = [deck.position, Vector2(deck.end.x, deck.position.y), deck.end, Vector2(deck.position.x, deck.end.y)]
	for i in 4:
		var from := corners[i]
		var to := corners[(i + 1) % 4]
		var count := roundi(from.distance_to(to) / 0.95)
		for k in count:
			var at := from.lerp(to, float(k) / count)
			_kit.rod("paint", Vector3(at.x, y - 0.2, at.y), Vector3(at.x, y + 0.72, at.y), 0.035, cream, 8)
			_kit.ball("paint", 0.055, Vector3(at.x, y + 0.76, at.y), red, Vector3.ONE, 10)
		for high: float in [0.36, 0.7]:
			_kit.rod("paint", Vector3(from.x, y + high, from.y), Vector3(to.x, y + high, to.y), 0.026, cream, 8)
	# a life ring on the front, and a bed of flowers up there
	var middle := deck.get_center()
	for x: float in [deck.position.x + 0.9, deck.end.x - 0.9]:
		var at := Vector3(x, y + 0.4, deck.end.y + 0.07)
		for k in 20:
			var turned := k * TAU / 20.0
			_kit.ball("paint", 0.085, at + Vector3(cos(turned) * 0.27, sin(turned) * 0.27, 0), red if k % 5 < 3 else cream, Vector3(1, 1, 0.8), 8)
	_kit.box("wood", Vector3(2.6, 0.34, 0.8), Vector3(middle.x - 1.4, y + 0.28, middle.y + 1.7), Color("a8703f"), 0.03)
	for k in 26:
		var spot := Vector3(middle.x - 2.55 + (k % 13) * 0.19, y + 0.5 + 0.07 * sin(k * 2.3), middle.y + 1.5 + 0.38 * (k / 13))
		_kit.ball("leaf", 0.13, spot, Color("4f9a48").lightened(0.06 * (k % 3)), Vector3(1, 0.9, 0.9), 8)
		if k % 2:
			_kit.ball("paint", 0.05, spot + Vector3(0, 0.12, 0.05), [red, Color("ffd257"), cream][k % 3], Vector3.ONE, 8)
	# the periscope
	var pipe := Vector3(middle.x + 1.3, y, middle.y - 0.2)
	_kit.cylinder("metal", 0.17, 0.17, 2.7, pipe, Color("a9b3ae"), 20)
	for i in 12:
		_kit.lathe("fabric", PackedVector2Array([Vector2(0.17, 0), Vector2(0.23, 0.02), Vector2(0.24, 0.07), Vector2(0.23, 0.12), Vector2(0.17, 0.14)]), pipe + Vector3(0.01 * sin(i * 2.0), 0.35 + i * 0.13, 0), [red, cream, Color("3f8f8a")][i % 3], 22)
	_kit.ball("metal", 0.21, pipe + Vector3(0, 2.72, 0), Color("a9b3ae"), Vector3.ONE, 18)
	_kit.rod("metal", pipe + Vector3(0, 2.72, 0), pipe + Vector3(-0.05, 2.76, 0.5), 0.19, Color("a9b3ae"), 20)
	_kit.rod("metal", pipe + Vector3(-0.045, 2.755, 0.44), pipe + Vector3(-0.055, 2.765, 0.53), 0.215, GOLD, 20)
	_kit.ball("glow", 0.16, pipe + Vector3(-0.055, 2.765, 0.52), Color(0.75, 1.0, 0.85), Vector3(1, 1, 0.3), 16)
	# the aerial, and laundry from there to the fin
	var pole := Vector3(deck.position.x + 0.7, y, middle.y - 1.4)
	_kit.rod("metal", pole, pole + Vector3.UP * 2.5, 0.035, Color("5b636c"), 8)
	for bar: Array in [[1.9, 0.62], [2.12, 0.46], [2.34, 0.3]]:
		_kit.rod("metal", pole + Vector3(0, bar[0], -bar[1]), pole + Vector3(0, bar[0], bar[1]), 0.018, Color("5b636c"), 6)
	var top: Vector3 = fin.call(0.6, 1.0)
	var last := pole + Vector3.UP * 1.6
	for i in 10:
		var part := (i + 1) / 10.0
		var next := (pole + Vector3.UP * 1.6).lerp(top, part) + Vector3.DOWN * 1.3 * part * (1.0 - part)
		_kit.rod("fabric", last, next, 0.014, Color("e2cf9f"), 5)
		if i in [1, 2, 4, 5, 6, 8]:
			var color: Color = [cream, red, Color("3f8f8a"), Color("ffd257")][i % 4]
			_kit.box("fabric", Vector3(0.34, 0.42 + 0.12 * (i % 2), 0.03), next + Vector3(-0.1, -0.26, 0), color, 0.02, Vector3(4 * sin(i), 0, 3 * cos(i)))
		last = next


## A soft green cushion with stripes and warts over a rectangle.
func _hump(area: Rect2, y: float, high: float) -> void:
	var place := func(u: float, v: float, lift := 0.0) -> Vector3:
		var round_off := pow(maxf(0.0, 1.0 - pow(absf(u * 2.0 - 1.0), 6.0)) * maxf(0.0, 1.0 - pow(absf(v * 2.0 - 1.0), 4.0)), 0.5)
		return Vector3(area.position.x + u * area.size.x, y + high * round_off + lift, area.end.y - v * area.size.y)
	_kit.sheet("gloss", maxi(12, roundi(area.size.x * 4.0)), maxi(10, roundi(area.size.y * 4.0)), func(u: float, v: float) -> Vector3: return place.call(u, v), o.roof_color)
	for i in maxi(1, int(area.size.x / 1.1)):
		var middle := (i + 0.5) / maxi(1, int(area.size.x / 1.1))
		var wide := 0.11 / area.size.x
		_kit.sheet("gloss", 2, 18, func(u: float, v: float) -> Vector3: return place.call(middle + (u - 0.5) * 2.0 * wide, v, 0.008), o.roof_color.darkened(0.16))
	var random := RandomNumberGenerator.new()
	random.seed = hash(area)
	for i in int(area.get_area() * 1.6):
		_kit.ball("gloss", random.randf_range(0.04, 0.09), place.call(random.randf_range(0.05, 0.95), random.randf_range(0.06, 0.94)), o.roof_color.lightened(0.14), Vector3(1, 0.7, 1), 8)


func _terrace(open: HouseShape) -> void:
	var y := HouseOutside.TOP
	for rect in open.pieces():
		_kit.box("stone", Vector3(rect.size.x + 0.3, 0.1, rect.size.y + 0.3), Vector3(rect.get_center().x, y + 0.03, rect.get_center().y), SNOW if o.is_snowy else Color("c9c2cc"), 0.03)
	var upper := o.shapes[-1]
	for wall in open.walls:
		var from: Vector2 = wall["from"]
		var to: Vector2 = wall["to"]
		var middle := (from + to) / 2.0
		if upper.has(middle + wall["out"] * 0.3) or from.distance_to(to) < 0.4:
			continue
		var out := Vector3(wall["out"].x, 0, wall["out"].y) * 0.08
		var a := Vector3(from.x, y, from.y) + out
		var b := Vector3(to.x, y, to.y) + out
		_long_box("paint", a + Vector3.UP * 0.78, b + Vector3.UP * 0.78, Vector2(0.16, 0.1), o.look.get("band", o.trim), 0.03)
		var count := maxi(2, roundi(a.distance_to(b) / 0.34))
		for i in count + 1:
			var at := a.lerp(b, float(i) / count)
			if i % 6 == 0 or i == count:
				_kit.box("paint", Vector3(0.2, 0.86, 0.2), at + Vector3.UP * 0.45, o.trim, 0.03)
				_kit.ball("paint", 0.12, at + Vector3.UP * 0.98, o.look.get("band", o.trim), Vector3.ONE, 12)
			else:
				_kit.lathe("paint", PackedVector2Array([Vector2(0.05, 0), Vector2(0.03, 0.1), Vector2(0.065, 0.3), Vector2(0.03, 0.52), Vector2(0.05, 0.7)]), at + Vector3.UP * 0.06, o.trim, 10)


# --- round towers ---

## A wall around the outside of a corner. It leaves out the quarter where the rooms are.
func _round_wall(corner: Vector2, low: float, high: float, r_low: float, r_high: float, color: Color, mat := "siding", is_whole := false) -> void:
	var way := o.inward(corner)
	var start := atan2(way.y, way.x)
	var from := start + (0.0 if is_whole else PI / 4.0)
	var to := start + TAU - (0.0 if is_whole else PI / 4.0)
	var round_shape := func(u: float, v: float) -> Vector3:
		var turned := lerpf(to, from, u)
		var r := lerpf(r_low, r_high, v)
		return Vector3(corner.x + cos(turned) * r, lerpf(low, high, v), corner.y + sin(turned) * r)
	_kit.sheet(mat, 40, 1, round_shape, color)


func _tower_solid(corner: Vector2, r: float) -> void:
	var way := o.inward(corner)
	for quarter: Vector2 in [Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]:
		var at := corner + way * quarter * r * 0.41
		o.add_solid(Vector3(at.x, 2.0, at.y), Vector3(r * 0.82, 4.0, r * 0.82))


func _tower_window(corner: Vector2, y: float, r: float, turned: float) -> void:
	var out := Vector3(cos(turned), 0, sin(turned))
	var at := Vector3(corner.x, y, corner.y) + out * r
	var yaw := 90.0 - rad_to_deg(turned)
	_kit.box("paint", Vector3(0.86, 1.26, 0.16), at, o.trim, 0.03, Vector3(0, yaw, 0))
	o.add_pane(at + out * 0.101, Vector2(0.64, 1.04), deg_to_rad(yaw))
	_kit.box("paint", Vector3(0.05, 1.04, 0.04), at + out * 0.11, o.trim, 0.01, Vector3(0, yaw, 0))
	_kit.box("paint", Vector3(0.64, 0.05, 0.04), at + out * 0.11, o.trim, 0.01, Vector3(0, yaw, 0))
	_kit.box("paint", Vector3(1.0, 0.1, 0.26), at + out * 0.05 + Vector3.DOWN * 0.66, o.trim, 0.03, Vector3(0, yaw, 0))


func _turret(corner: Vector2) -> void:
	var r := o.turret_radius()
	var high := _base + 1.7
	var middle := Vector3(corner.x, 0, corner.y)
	var way := o.inward(corner)
	var away := atan2(-way.y, -way.x)
	_round_wall(corner, 0.0, 0.35, r + 0.1, r + 0.08, HouseOutside.STONE, "stone")
	_round_wall(corner, 0.35, _base, r, r, o.wall_color)
	_round_wall(corner, _base - 0.1, high, r, r, o.wall_color, "siding", true)
	for story in o.shapes.size():
		_round_wall(corner, HouseOutside.TOP * (story + 1) - 0.12, HouseOutside.TOP * (story + 1) + 0.08, r + 0.07, r + 0.07, GOLD, "paint")
		for off: float in [-0.75, 0.75]:
			_tower_window(corner, HouseOutside.TOP * story + 1.65, r, away + off)
	_kit.lathe("paint", PackedVector2Array([Vector2(r, 0), Vector2(r + 0.2, 0.1), Vector2(r + 0.2, 0.22), Vector2(r, 0.24)]), middle + Vector3.UP * (high - 0.12), GOLD, 40)
	for row in 9: # a pointed hat of tiles
		var a := row / 9.0
		var b := (row + 1.15) / 9.0
		var profile := PackedVector2Array([Vector2((r + 0.35) * (1.0 - a) + 0.05, a * 3.6), Vector2(maxf(0.0, (r + 0.35) * (1.0 - b)), b * 3.6)])
		_kit.lathe("shingles", profile, middle + Vector3.UP * (high + 0.08), o.roof_color.lightened(0.05 * (row % 3)), 28)
	var tip := middle + Vector3.UP * (high + 3.6)
	_kit.rod("metal", tip, tip + Vector3.UP * 1.1, 0.03, GOLD)
	_kit.ball("metal", 0.11, tip + Vector3.UP * 0.1, GOLD)
	var flag := func(u: float, v: float) -> Vector3:
		return tip + Vector3(u * 0.8, 1.08 - v * 0.42 * (1.0 - 0.45 * u), 0.06 * sin(u * 6.0))
	_kit.sheet("fabric", 10, 3, flag, GOLD)
	_tower_solid(corner, r)


## Red and white, with the lamp on top.
func _lighthouse(corner: Vector2) -> void:
	var r := o.turret_radius()
	var high := _base + 5.4
	var walls := HouseOutside.TOP * (1 + o.story_at(corner))
	var middle := Vector3(corner.x, 0, corner.y)
	var way := o.inward(corner)
	var away := atan2(-way.y, -way.x)
	var red := Color("dc4438")
	_round_wall(corner, 0.0, 0.4, r + 0.12, r + 0.1, HouseOutside.STONE, "stone")
	var bands := 6
	for i in bands:
		var y0 := lerpf(0.4, high, float(i) / bands)
		var y1 := lerpf(0.4, high, float(i + 1) / bands)
		var r0 := lerpf(r, r * 0.72, y0 / high)
		var r1 := lerpf(r, r * 0.72, y1 / high)
		_round_wall(corner, y0, y1, r0, r1, red if i % 2 == 0 else Color("fbf6ec"), "plaster", y0 >= walls - 0.1)
		if y0 < walls - 0.1 and y1 > walls: # the part above the eaves goes all the way round
			_round_wall(corner, walls - 0.1, y1, lerpf(r, r * 0.72, (walls - 0.1) / high), r1, red if i % 2 == 0 else Color("fbf6ec"), "plaster", true)
	for i in 3:
		_tower_window(corner, 1.7 + i * 3.1, lerpf(r, r * 0.72, (1.7 + i * 3.1) / high), away + [0.5, -0.4, 0.3][i])
	var deck := middle + Vector3.UP * high
	_kit.cylinder("paint", r * 0.78, r * 1.05, 0.3, deck, Color("3a3540"), 32)
	for i in 16:
		var turned := TAU * i / 16.0
		var foot := deck + Vector3(cos(turned) * r, 0.3, sin(turned) * r)
		_kit.rod("metal", foot, foot + Vector3.UP * 0.7, 0.025, Color("3a3540"), 6)
		var next := deck + Vector3(cos(turned + TAU / 16.0) * r, 0.3, sin(turned + TAU / 16.0) * r)
		for y: float in [0.36, 0.7]:
			_kit.rod("metal", foot + Vector3.UP * y, next + Vector3.UP * y, 0.022, Color("3a3540"), 6)
	_kit.cylinder("glow", 0.62, 0.62, 1.15, deck + Vector3.UP * 0.3, Color(1.0, 0.82, 0.42), 20)
	for i in 8:
		var turned := TAU * i / 8.0
		_kit.rod("paint", deck + Vector3(cos(turned) * 0.72, 0.3, sin(turned) * 0.72), deck + Vector3(cos(turned) * 0.72, 1.45, sin(turned) * 0.72), 0.035, Color("fbf6ec"), 6)
	_kit.lathe("paint", PackedVector2Array([Vector2(0, 0), Vector2(0.95, 0), Vector2(0.92, 0.12), Vector2(0.62, 0.5), Vector2(0.2, 0.72), Vector2(0, 0.76)]), deck + Vector3.UP * 1.43, red, 28)
	_kit.ball("metal", 0.13, deck + Vector3.UP * 2.25, GOLD)
	_kit.rod("metal", deck + Vector3.UP * 2.2, deck + Vector3.UP * 3.0, 0.02, Color("3a3540"))
	_tower_solid(corner, r)


# --- special roofs ---

## Gunther's factory: a row of slanted roofs, chimneys like candy canes, and a duck on a spring.
func _saw_teeth(rects: Array[Rect2]) -> void:
	for rect in rects:
		var area := rect.grow(HouseOutside.THICK + 0.12)
		var count := maxi(1, roundi(area.size.x / 5.2))
		var wide := area.size.x / count
		var high := 2.3 if count > 1 or rect == rects[0] else 1.5
		for i in count:
			var x0 := area.position.x + i * wide
			var x1 := x0 + wide
			var top := func(u: float, v: float) -> Vector3:
				return Vector3(lerpf(x0 - 0.12, x1, u), _base + 0.06 + high * (1.0 - u) + (0.1 if o.is_snowy else 0.0) * sin(u * PI), lerpf(area.end.y + 0.25, area.position.y - 0.25, v))
			_kit.sheet("shingles", 10, 12, top, o.roof_color)
			if o.is_snowy:
				var snow := func(u: float, v: float) -> Vector3:
					var at: Vector3 = top.call(lerpf(-0.01, 0.985, u), lerpf(-0.012, 1.012, v))
					var edge := smoothstep(0.0, 0.06, minf(minf(u, 1.0 - u), minf(v, 1.0 - v) * 2.0))
					return at + Vector3.UP * (0.04 + (0.24 + 0.05 * sin(at.x * 2.1 + at.z * 1.3)) * edge)
				_kit.sheet("paint", 24, 40, snow, SNOW)
			# the upright side is all glass
			var glass := func(u: float, v: float) -> Vector3:
				return Vector3(x0, _base + v * high, lerpf(area.position.y, area.end.y, u))
			_kit.sheet("siding", 6, 1, glass, o.wall_color)
			for front: bool in [true, false]:
				var z := area.end.y - 0.12 if front else area.position.y + 0.12
				var end := func(u: float, v: float) -> Vector3:
					var part := u if front else 1.0 - u
					return Vector3(lerpf(x0, x1, part), _base - 0.1 + v * (0.12 + high * (1.0 - part)), z)
				_kit.sheet("siding", 6, 1, end, o.wall_color)
				var side := 1.0 if front else -1.0
				_kit.rod("paint", Vector3(x0 - 0.08, _base + high + 0.06, z + side * 0.2), Vector3(x1, _base + 0.04, z + side * 0.2), 0.09, Color("b3372f"))
				_kit.rod("paint", Vector3(x0, _base, z + side * 0.06), Vector3(x0, _base + high, z + side * 0.06), 0.08, Color("b3372f"))
				var turn := Basis(Vector3.RIGHT, side * PI / 2.0)
				var spot := Vector3(x0 + wide * 0.27, _base + high * 0.36, z + side * 0.01)
				_kit.lathe_at("paint", PackedVector2Array([Vector2(0, 0), Vector2(0.52, 0), Vector2(0.5, 0.08), Vector2(0, 0.09)]), Transform3D(turn, spot), o.trim, 28)
				_kit.lathe_at("glow", PackedVector2Array([Vector2(0.4, 0), Vector2(0, 0.01)]), Transform3D(turn, spot + Vector3(0, 0, side * 0.09)), Color(0.75, 0.5, 0.24), 28)
				for k in 2:
					_kit.box("paint", Vector3(0.8, 0.05, 0.03), spot + Vector3(0, 0, side * 0.11), o.trim, 0.01, Vector3(0, 0, k * 90))
	var random := RandomNumberGenerator.new()
	random.seed = 5
	for i in roundi(_main.size.x * 2.6):
		_icicle(Vector3(_main.position.x + (i + random.randf()) / 2.6, _base - 0.04, _main.end.y + 0.42), random.randf_range(0.1, 0.32))
	for at: Vector2 in [Vector2(_main.position.x + 1.6, _main.position.y + 3.0), Vector2(_main.end.x - 1.3, _main.end.y - 3.4)]:
		for i in 7:
			_kit.cylinder("paint", 0.42, 0.42, 0.52, Vector3(at.x, _base + 0.2 + i * 0.52, at.y), Color("d8404a") if i % 2 == 0 else Color("fff6ea"), 24)
		_kit.cylinder("paint", 0.52, 0.55, 0.22, Vector3(at.x, _base + 3.84, at.y), Color("fff6ea"), 24)
	# the duck
	var foot := Vector3(HousePlan.DOOR.x, _base + 1.5, _main.end.y - 1.6)
	var before := foot
	for i in range(1, 60):
		var part := i / 60.0
		var next := foot + Vector3(cos(part * TAU * 5.0) * 0.3, part * 1.6, sin(part * TAU * 5.0) * 0.3)
		_kit.rod("metal", before, next, 0.045, Color("b8bfd0"), 6)
		before = next
	var duck := foot + Vector3.UP * 2.1
	_kit.ball("paint", 0.75, duck, Color("ffc640"), Vector3(1, 0.8, 1.15), 24)
	_kit.ball("paint", 0.48, duck + Vector3(0, 0.85, 0.3), Color("ffc640"), Vector3.ONE, 20)
	_kit.ball("paint", 0.2, duck + Vector3(0, 0.78, 0.8), Color("ff7a2e"), Vector3(1.4, 0.5, 1.2), 14)
	for side: float in [-1.0, 1.0]:
		_kit.ball("paint", 0.08, duck + Vector3(side * 0.2, 1.0, 0.7), Color("23232b"), Vector3.ONE, 10)
		_kit.ball("paint", 0.4, duck + Vector3(side * 0.62, 0.05, -0.1), Color("f2ae22"), Vector3(0.35, 0.7, 1.1), 14)
	# gears above the door
	for gear: Array in [[Vector3(-0.75, 0.0, 0), 0.42, GOLD], [Vector3(0.0, 0.16, 0), 0.4, Color("2f9c94")], [Vector3(0.62, -0.1, 0), 0.3, Color("d8404a")]]:
		var at: Vector3 = Vector3(o.door_x, _base + 0.35, _main.end.y + 0.4) + gear[0]
		_kit.lathe_at("paint", PackedVector2Array([Vector2(gear[1] * 0.35, 0), Vector2(gear[1] * 0.82, 0), Vector2(gear[1] * 0.82, 0.12), Vector2(gear[1] * 0.35, 0.12)]), Transform3D(Basis(Vector3.RIGHT, PI / 2.0), at), gear[2], 24)
		for i in 9:
			var turned := TAU * i / 9.0
			_kit.box("paint", Vector3(gear[1] * 0.3, gear[1] * 0.3, 0.11), at + Vector3(cos(turned), sin(turned), 0) * gear[1] * 0.9 + Vector3(0, 0, 0.06), gear[2], 0.02, Vector3(0, 0, rad_to_deg(turned)))


## Blocks of ice in rings, on a floor that is a rectangle. Later rectangles get lower domes.
func _ice_dome(rects: Array[Rect2]) -> void:
	var tints: Array[Color] = [Color("d9eef9"), Color("bfe0f3"), Color("eaf6fd"), Color("a9d3ee"), Color("cde7f6")]
	for index in rects.size():
		var rect := rects[index].grow(HouseOutside.THICK + 0.1)
		var middle := rect.get_center()
		var half := rect.size / 2.0
		var high := minf(4.6, minf(half.x, half.y) * 0.72)
		# Straight up from the middle to the walls, rounded at the corners.
		var dome := func(turned: float, up: float, out: float) -> Vector3:
			var way := Vector2(cos(turned), sin(turned))
			var reach := 1.0 / pow(pow(absf(way.x) / half.x, 7.0) + pow(absf(way.y) / half.y, 7.0), 1.0 / 7.0)
			var flat := way * reach * cos(up)
			return Vector3(middle.x + flat.x, _base - 0.05 + high * sin(up), middle.y + flat.y) + Vector3(way.x * cos(up), sin(up), way.y * cos(up)) * out
		var under := func(u: float, v: float) -> Vector3:
			return dome.call(-u * TAU, v * PI / 2.0, 0.0)
		_kit.sheet("paint", 48, 12, under, Color("7fb4d8"))
		var rows := 8 if index == 0 else 5
		for row in rows:
			var a := PI / 2.0 * row / rows
			var b := PI / 2.0 * (row + 1) / rows
			var count := maxi(5, roundi((half.x + half.y) * 4.0 * cos((a + b) / 2.0) / 1.25))
			for i in count:
				var from := TAU * (i + 0.5 * (row % 2)) / count
				var to := from + TAU / count
				var block := func(u: float, v: float) -> Vector3:
					var side := smoothstep(0.0, 0.12, minf(u, 1.0 - u)) * smoothstep(0.0, 0.14, minf(v, 1.0 - v))
					return dome.call(-lerpf(from + 0.006, to - 0.006, u), lerpf(a + 0.008, b - 0.008, v), 0.09 * side + 0.005)
				_kit.sheet("paint", 6, 5, block, tints[hash([row, i, index]) % tints.size()])
	var top := Vector3(_main.get_center().x, _base + minf(4.6, minf(_main.size.x, _main.size.y) * 0.36), _main.get_center().y)
	_kit.rod("wood", top, top + Vector3.UP * 1.9, 0.045, Color("7a4a2c"))
	var flag := func(u: float, v: float) -> Vector3:
		return top + Vector3(u * 1.2, 1.85 - 0.3 * u + (0.5 - v) * 0.6 * (1.0 - u), 0.08 * sin(u * 6.0))
	_kit.sheet("fabric", 10, 3, flag, Color("d8404a"))
	var pipe := top + Vector3(2.6, -1.0, 1.0)
	_kit.cylinder("metal", 0.17, 0.17, 2.0, pipe, Color("5b6076"), 16)
	_kit.lathe("metal", PackedVector2Array([Vector2(0, 0), Vector2(0.34, 0), Vector2(0.05, 0.24), Vector2(0, 0.24)]), pipe + Vector3.UP * 2.1, Color("4a4f64"), 16)


## A flat roof with a big dome, and a telescope that looks out of it.
func _observatory(rects: Array[Rect2], shape: HouseShape) -> void:
	for rect in rects:
		_kit.box("plaster", Vector3(rect.size.x + 0.5, 0.2, rect.size.y + 0.5), Vector3(rect.get_center().x, _base + 0.1, rect.get_center().y), o.roof_color, 0.04)
		if o.is_snowy:
			var snow := func(u: float, v: float) -> Vector3:
				var edge := smoothstep(0.0, 0.05, minf(minf(u, 1.0 - u), minf(v, 1.0 - v)))
				return Vector3(rect.position.x + u * rect.size.x, _base + 0.2 + edge * (0.16 + 0.05 * sin(u * 21.0 + v * 9.0)), rect.end.y - v * rect.size.y)
			_kit.sheet("paint", 40, 40, snow, SNOW)
	var random := RandomNumberGenerator.new()
	random.seed = 8
	for wall in shape.walls:
		var from: Vector2 = wall["from"]
		var to: Vector2 = wall["to"]
		var out := Vector3(wall["out"].x, 0, wall["out"].y)
		var a := Vector3(from.x, _base + 0.02, from.y) + out * 0.25
		var b := Vector3(to.x, _base + 0.02, to.y) + out * 0.25
		_long_box("paint", a, b, Vector2(0.5, 0.2), o.roof_color.lightened(0.2), 0.04)
		if o.is_snowy:
			for i in roundi(a.distance_to(b) / 1.1):
				var at := a.lerp(b, (i + random.randf_range(0.3, 0.7)) / roundf(a.distance_to(b) / 1.1))
				_kit.ball("paint", 0.55, at + Vector3.UP * 0.16, SNOW, Vector3(random.randf_range(0.8, 1.25), 0.4, random.randf_range(0.7, 1.0)), 14)
	var r := minf(4.1, minf(_main.size.x, _main.size.y) * 0.36)
	var middle := Vector3(_main.get_center().x, _base + 0.2, _main.get_center().y)
	var green := Color("3fa07f")
	_kit.cylinder("siding", r, r, 1.1, middle, o.wall_color.lightened(0.1), 48)
	_kit.lathe("paint", PackedVector2Array([Vector2(r, 0), Vector2(r + 0.18, 0.06), Vector2(r + 0.18, 0.22), Vector2(r, 0.28)]), middle + Vector3.UP * 1.0, GOLD, 48)
	var ball := middle + Vector3.UP * 1.2
	var profile := PackedVector2Array()
	for i in 13:
		var up := PI / 2.0 * i / 12.0
		profile.append(Vector2(cos(up), sin(up)) * r)
	_kit.lathe("metal", profile, ball, green, 48)
	for i in 10: # golden ribs
		var turned := TAU * (i + 0.5) / 10.0
		var before := ball + Vector3(cos(turned), 0, sin(turned)) * r
		for k in range(1, 11):
			var up := PI / 2.0 * k / 10.0
			var next := ball + Vector3(cos(turned) * cos(up), sin(up), sin(turned) * cos(up)) * (r + 0.02)
			_kit.rod("metal", before, next, 0.05, GOLD, 6)
			before = next
	# the open slit, towards the street
	var slit := func(u: float, v: float) -> Vector3:
		var up := lerpf(0.12, 1.45, v)
		var aside := lerpf(-0.62, 0.62, u)
		return ball + Vector3(aside, sin(up) * r, cos(up) * r).normalized() * (r + 0.05)
	_kit.sheet("glow", 6, 14, slit, Color(0.3, 0.2, 0.36))
	var way := Vector3(0.12, 0.72, 0.68).normalized()
	var eye := ball + way * (r * 0.72)
	_kit.rod("paint", eye, eye + way * 2.2, 0.42, Color("fbf6ec"), 24, 0.5)
	for at: float in [0.9, 2.15]:
		_kit.rod("metal", eye + way * at, eye + way * (at + 0.16), 0.55, GOLD, 24)
	_kit.rod("glow", eye + way * 2.3, eye + way * 2.33, 0.46, Color(0.35, 0.6, 0.85), 24)
