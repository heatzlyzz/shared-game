class_name HouseOutside
extends Node3D
## The outside of the house: painted boards, a crooked tiled roof, chimney and front porch.
## The walls go around the rooms of house.tscn, with holes where the real windows are.

const MeshKit := preload("res://world/lib/mesh_kit.gd")
const Shell := preload("res://world/lib/room_shell.gd")
const TOP := 3.0
const THICK := 0.16
## Outline of the rooms, clockwise from the front left corner, seen from above. The front is at +Z.
const OUTLINE: Array[Vector2] = [Vector2(-4.6, 4.1), Vector2(-4.6, -10.7), Vector2(1.2, -10.7), Vector2(1.2, -9.9), Vector2(6.2, -9.9),
	Vector2(6.2, -9.7), Vector2(11.4, -9.7), Vector2(11.4, -4.1), Vector2(10.5, -4.1), Vector2(10.5, 4.1)]
const LOOKS := {
	"cottage": [Color("f3dfa6"), Color("c2473a"), Color("2f9c94")], "townhouse": [Color("ee96a4"), Color("3f5a9a"), Color("f0b63c")],
	"manor": [Color("93d2ab"), Color("2f6e58"), Color("d9503f")], "lighthouse": [Color("dfeaf2"), Color("31599a"), Color("dc4438")],
	"mansion": [Color("a995e0"), Color("613a8c"), Color("f2b93b")],
	"chalet": [Color("c08a55"), Color("8a4a34"), Color("3f8f5e")], "toyworks": [Color("d95b4a"), Color("39708f"), Color("f0b63c")],
	"igloo": [Color("bfe2f2"), Color("4f86b4"), Color("e2674a")], "observatory": [Color("8f94cf"), Color("3c3f74"), Color("d9a742")]}
## Mitten Peak is always white: snow on the roof, the sills and the porch.
const SNOW := Color("eef5ff")

var house_id := "cottage"
var door_x := 3.95
## Middle of each window, the way out of it, and its width.
var holes := []

var _kit := MeshKit.new(5)
var _solid := StaticBody3D.new()
var _wall := Color.WHITE
var _roof := Color.WHITE
var _accent := Color.WHITE
var _trim := Color("fff3da")


func _ready() -> void:
	add_child(_solid)
	var look: Array = LOOKS.get(house_id, LOOKS["cottage"])
	_wall = look[0]
	_roof = look[1]
	_accent = look[2]
	for i in OUTLINE.size():
		_add_wall(OUTLINE[i], OUTLINE[(i + 1) % OUTLINE.size()], i == OUTLINE.size() - 1)
	_add_roof()
	_add_porch()
	if Towns.ALL[Towns.of(house_id)]["is_snowy"]:
		_add_snow()
	_kit.commit(self)


## Finds the real windows in the rooms.
func read_windows(house: Node3D) -> void:
	for shell: Node3D in house.find_children("Shell", "StaticBody3D", true, false):
		if shell.get_script() != Shell:
			continue
		var origin := _place_in(shell, house)
		for w: Vector3 in shell.windows:
			var way: Vector3 = [Vector3.FORWARD, Vector3.RIGHT, Vector3.BACK, Vector3.LEFT][int(w.x)]
			holes.append([origin * shell._point(int(w.x), w.y, 1.65, 0.0), way, w.z])


func _place_in(node: Node3D, top: Node) -> Transform3D:
	var place := Transform3D.IDENTITY
	while node and node != top:
		place = node.transform * place
		node = node.get_parent() as Node3D
	return place


func _add_wall(from: Vector2, to: Vector2, is_front: bool) -> void:
	var along := (to - from).normalized()
	var out := Vector3(along.y, 0, -along.x)
	var length := from.distance_to(to)
	var gaps := [] # start, end, bottom, top
	if is_front:
		gaps.append([from.x - door_x - 0.52, from.x - door_x + 0.52, 0.0, 2.12])
	for hole in holes:
		var at := Vector2(hole[0].x, hole[0].z) - from
		if hole[1].dot(out) > 0.9 and absf(at.dot(Vector2(out.x, out.z))) < 0.5:
			gaps.append([at.dot(along) - hole[2] / 2.0, at.dot(along) + hole[2] / 2.0, 1.0, 2.3])
	gaps.sort_custom(func(a, b): return a[0] < b[0])
	var start := 0.0
	for gap in gaps:
		_board(from, along, out, start, gap[0], 0.0, TOP)
		_board(from, along, out, gap[0], gap[1], 0.0, gap[2])
		_board(from, along, out, gap[0], gap[1], gap[3], TOP)
		if gap[2] > 0.0:
			_window_trim(from, along, out, gap)
		start = gap[1]
	_board(from, along, out, start, length, 0.0, TOP)
	# stone foot, a band under the roof and boards on the corners
	start = 0.0
	for gap in gaps + [[length, length, 1.0, 1.0]]:
		if gap[2] == 0.0 or gap[0] == length:
			_piece("stone", from, along, out, start, gap[0], 0.0, 0.3, 0.06, Color("a9a7b5"), 0.03)
			start = gap[1]
	_piece("paint", from, along, out, 0.0, length, TOP - 0.24, TOP, 0.05, _trim, 0.02)
	for x: float in [0.0, length]:
		_piece("paint", from, along, out, x - 0.1, x + 0.1, 0.3, TOP, 0.05, _trim, 0.025)
	if is_front:
		for x: float in [-3.1, -0.3, 6.6, 9.0]:
			_closed_window(Vector3(x, 1.65, from.y + THICK))


## A piece of wall with its collision. u runs along the wall.
func _board(from: Vector2, along: Vector2, out: Vector3, u0: float, u1: float, y0: float, y1: float) -> void:
	if u1 - u0 < 0.01 or y1 - y0 < 0.01:
		return
	var box := _span(from, along, out, u0, u1, y0, y1, 0.0, THICK)
	_kit.box("siding", box.size, box.get_center(), _wall, 0.0)
	_add_box(box.get_center(), box.size)


func _piece(mat: String, from: Vector2, along: Vector2, out: Vector3, u0: float, u1: float, y0: float, y1: float, depth: float, color: Color, radius: float) -> void:
	var box := _span(from, along, out, u0, u1, y0, y1, THICK - 0.02, THICK + depth)
	_kit.box(mat, box.size, box.get_center(), color, radius)


func _span(from: Vector2, along: Vector2, out: Vector3, u0: float, u1: float, y0: float, y1: float, near: float, far: float) -> AABB:
	var a := Vector3(from.x + along.x * u0, y0, from.y + along.y * u0) + out * near
	var b := Vector3(from.x + along.x * u1, y1, from.y + along.y * u1) + out * far
	return AABB(a, Vector3.ZERO).expand(b)


## A thick frame, a sill, shutters and a small roof, so that it is easy to spot in the dark.
func _window_trim(from: Vector2, along: Vector2, out: Vector3, gap: Array) -> void:
	var a: float = gap[0]
	var b: float = gap[1]
	for side in [[a - 0.13, a], [b, b + 0.13]]:
		_piece("paint", from, along, out, side[0], side[1], 0.98, 2.32, 0.07, _trim, 0.025)
	_piece("paint", from, along, out, a - 0.2, b + 0.2, 2.3, 2.46, 0.1, _trim, 0.03)
	_piece("paint", from, along, out, a - 0.22, b + 0.22, 0.88, 1.0, 0.2, _trim, 0.03)
	for side in [[a - 0.62, a - 0.16], [b + 0.16, b + 0.62]]:
		_piece("paint", from, along, out, side[0], side[1], 1.0, 2.3, 0.05, _accent, 0.02)
		for i in 9:
			_piece("paint", from, along, out, side[0] + 0.06, side[1] - 0.06, 1.1 + i * 0.125, 1.18 + i * 0.125, 0.075, _accent.lightened(0.08), 0.012)
	_piece("wood", from, along, out, a + 0.1, b - 0.1, 0.0, 0.34, 0.5, Color("a8703f"), 0.02) # a crate to step on
	_piece("wood", from, along, out, a + 0.06, b - 0.06, 0.33, 0.39, 0.54, Color("c08a52"), 0.012)


## On the front the curtains are drawn.
func _closed_window(at: Vector3) -> void:
	_kit.box("paint", Vector3(1.64, 1.54, 0.08), at + Vector3(0, 0, 0.03), _trim, 0.03)
	_kit.box("glow", Vector3(1.36, 1.26, 0.03), at + Vector3(0, 0, 0.065), Color(0.66, 0.42, 0.2), 0.0)
	for side: float in [-1.0, 1.0]:
		var hang := func(u: float, v: float) -> Vector3:
			return at + Vector3(side * (0.66 - u * (0.34 + 0.22 * pow(v - 0.5, 2.0))), 0.62 - v * 1.24, 0.085 + 0.008 * sin(u * 26.0))
		_kit.sheet("fabric", 16, 6, hang, _accent)
		_kit.box("paint", Vector3(0.42, 1.36, 0.06), at + Vector3(side * 1.06, 0, 0.03), _accent, 0.02)
		for i in 9:
			_kit.box("paint", Vector3(0.32, 0.08, 0.03), at + Vector3(side * 1.06, -0.52 + i * 0.13, 0.07), _accent.lightened(0.08), 0.01, Vector3(-14, 0, 0))
	_kit.box("paint", Vector3(0.05, 1.26, 0.04), at + Vector3(0, 0, 0.1), _trim, 0.01)
	_kit.box("paint", Vector3(1.36, 0.05, 0.04), at + Vector3(0, 0.1, 0.1), _trim, 0.01)
	_kit.box("paint", Vector3(1.9, 0.13, 0.16), at + Vector3(0, 0.82, 0.07), _trim, 0.03)
	_kit.box("wood", Vector3(1.6, 0.24, 0.3), at + Vector3(0, -0.9, 0.18), Color("a8703f"), 0.02)
	if Towns.ALL[Towns.of(house_id)]["is_snowy"]:
		_kit.box("paint", Vector3(1.55, 0.16, 0.28), at + Vector3(0, -0.74, 0.19), SNOW, 0.07)
	else:
		_flowers(at + Vector3(0, -0.77, 0.2), 1.45, 9)


func _flowers(at: Vector3, wide: float, count: int) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = hash(at)
	for i in count:
		var spot := at + Vector3((float(i) / (count - 1) - 0.5) * wide, 0, random.randf_range(-0.05, 0.05))
		var height := random.randf_range(0.08, 0.2)
		_kit.rod("leaf", spot, spot + Vector3(0, height, 0), 0.008, Color("4f9a48"))
		var color: Color = [Color("ff6f7d"), Color("ffd257"), Color("ffffff"), Color("c58cf0")][random.randi() % 4]
		for k in 6:
			var way := Vector3(cos(k * TAU / 6.0), 0.15, sin(k * TAU / 6.0)) * 0.035
			_kit.ball("paint", 0.026, spot + Vector3(0, height, 0) + way, color, Vector3(1, 0.5, 1), 6)
		_kit.ball("paint", 0.02, spot + Vector3(0, height + 0.012, 0), Color("ffb52e"), Vector3.ONE, 6)


func _add_roof() -> void:
	var left := -5.2
	var right := 12.0
	var front := 4.85
	var back := -11.4
	var ridge_z := (front + back) / 2.0
	var rise := 4.6
	var low := TOP - 0.12
	for side: float in [1.0, -1.0]:
		var edge := front if side > 0.0 else back
		var run := absf(edge - ridge_z)
		# bows a little in the middle, like an old roof
		var slope := func(u: float, v: float) -> Vector3:
			var x := lerpf(left, right, u)
			var sag := -0.22 * sin(u * PI) * v + 0.32 * sin(v * PI) * -1.0
			return Vector3(x, low + rise * v + sag, edge - side * run * v)
		_slope(slope, run, rise)
		_kit.box("paint", Vector3(right - left, 0.24, 0.1), Vector3((left + right) / 2.0, low - 0.02, edge), _trim, 0.03)
		_kit.rod("metal", Vector3(left, low - 0.02, edge + side * 0.1), Vector3(right, low - 0.02, edge + side * 0.1), 0.075, _accent)
		_kit.box("paint", Vector3(right - left, 0.05, 0.75), Vector3((left + right) / 2.0, low - 0.06, edge - side * 0.4), _trim.darkened(0.1), 0.0)
	for x: float in [left + 0.45, right - 0.45]: # the ends under the roof
		var out := -1.0 if x < 0.0 else 1.0
		var end := func(u: float, v: float) -> Vector3:
			var z := lerpf(back + 0.6, front - 0.6, u)
			var peak := 1.0 - absf(z - ridge_z) / (front - ridge_z)
			return Vector3(x, low + (rise * peak - 0.34 * sin(peak * PI) - 0.1) * v, z)
		_kit.sheet("siding", 24, 2, end, _wall)
		_kit.cylinder("paint", 0.6, 0.6, 0.1, Vector3(x + out * 0.0, low + 1.7, ridge_z), _trim)
		for side: float in [1.0, -1.0]: # boards along the edge of the roof
			var before := Vector3(left if out < 0.0 else right, low - 0.05, front if side > 0.0 else back)
			for i in range(1, 9):
				var v := i / 8.0
				var next := Vector3(before.x, low - 0.05 + rise * v - 0.32 * sin(v * PI), (front if side > 0.0 else back) - side * absf(front - ridge_z) * v)
				_kit.rod("paint", before, next, 0.1, _trim)
				before = next
	for i in 22: # ridge tiles
		var u := (i + 0.5) / 22.0
		_kit.box("shingles", Vector3((right - left) / 22.0 + 0.05, 0.12, 0.36), Vector3(lerpf(left, right, u), low + rise - 0.2 * sin(u * PI) + 0.03, ridge_z), _roof.darkened(0.12), 0.04, Vector3(0, 0, 2.5 if i % 2 else -2.0))
	_add_dormer(Vector3(-1.7, 0, 2.6))
	_add_dormer(Vector3(8.0, 0, 2.6))
	# a crooked chimney
	for i in 5:
		_kit.box("brick", Vector3(0.95 - i * 0.03, 0.62, 0.95 - i * 0.03), Vector3(-0.4 + 0.05 * i * i * 0.4, 5.6 + i * 0.56, -1.2), Color.WHITE, 0.03, Vector3(0, i * 4.0, -2.0 - i))
	_kit.box("stone", Vector3(1.15, 0.16, 1.15), Vector3(-0.05, 8.35, -1.2), Color("a9a7b5"), 0.05, Vector3(0, 18, -7))
	for x: float in [-0.25, 0.2]:
		_kit.cylinder("paint", 0.16, 0.12, 0.5, Vector3(x, 8.4, -1.2), Color("cf7146"))


## Rows of overlapping tiles on a curved slope.
func _slope(shape: Callable, run: float, rise: float) -> void:
	var rows := 17
	for row in rows:
		var v0 := row / float(rows)
		var v1 := minf(1.0, (row + 1.18) / rows)
		var course := func(u: float, v: float) -> Vector3:
			var at: Vector3 = shape.call(u, lerpf(v0, v1, v))
			return at + Vector3(0, 0.085 * (1.0 - v) + 0.012 * sin(u * 190.0 + row * 2.0), 0)
		_kit.sheet("shingles", 48, 1, course, _roof.lightened(0.05 * (row % 3)))


func _add_dormer(at: Vector3) -> void:
	var y := TOP + 1.05
	_kit.box("siding", Vector3(1.7, 1.7, 2.2), Vector3(at.x, y + 0.35, at.z - 0.9), _wall, 0.0)
	_kit.box("paint", Vector3(1.2, 1.1, 0.08), Vector3(at.x, y + 0.45, at.z + 0.22), _trim, 0.03)
	_kit.box("glow", Vector3(0.98, 0.88, 0.04), Vector3(at.x, y + 0.45, at.z + 0.26), Color(0.62, 0.4, 0.2), 0.0)
	_kit.box("paint", Vector3(0.05, 0.9, 0.04), Vector3(at.x, y + 0.45, at.z + 0.29), _trim, 0.01)
	_kit.box("paint", Vector3(0.98, 0.05, 0.04), Vector3(at.x, y + 0.45, at.z + 0.29), _trim, 0.01)
	for side: float in [-1.0, 1.0]:
		_kit.box("shingles", Vector3(1.35, 0.1, 2.7), Vector3(at.x + side * 0.52, y + 1.5, at.z - 0.8), _roof, 0.03, Vector3(0, 0, -side * 38.0))
		_kit.box("paint", Vector3(1.38, 0.14, 0.08), Vector3(at.x + side * 0.52, y + 1.48, at.z + 0.56), _trim, 0.02, Vector3(0, 0, -side * 38.0))
	_kit.box("siding", Vector3(0.9, 0.9, 0.1), Vector3(at.x, y + 1.2, at.z + 0.14), _wall, 0.0, Vector3(0, 0, 45))


func _add_porch() -> void:
	var z := OUTLINE[0].y + THICK
	var x := door_x
	for side: float in [-1.0, 1.0]:
		_kit.box("paint", Vector3(0.16, 2.2, 0.12), Vector3(x + side * 0.6, 1.1, z + 0.05), _trim, 0.025)
		# posts with braces hold up a small roof
		_kit.box("wood", Vector3(0.14, 2.45, 0.14), Vector3(x + side * 1.05, 1.22, z + 1.15), Color("b67c48"), 0.03)
		_kit.box("stone", Vector3(0.28, 0.24, 0.28), Vector3(x + side * 1.05, 0.12, z + 1.15), Color("a9a7b5"), 0.05)
		_kit.box("wood", Vector3(0.1, 0.6, 0.1), Vector3(x + side * 0.86, 2.2, z + 1.15), Color("b67c48"), 0.02, Vector3(0, 0, side * -42.0))
		_kit.box("shingles", Vector3(1.55, 0.09, 1.65), Vector3(x + side * 0.62, 2.86, z + 0.72), _roof, 0.03, Vector3(0, 0, -side * 30.0))
		_kit.box("paint", Vector3(1.58, 0.14, 0.08), Vector3(x + side * 0.62, 2.84, z + 1.56), _trim, 0.02, Vector3(0, 0, -side * 30.0))
		_kit.box("metal", Vector3(0.09, 0.09, 0.2), Vector3(x + side * 0.84, 1.84, z + 0.08), Color("3a3540"), 0.015)
		_kit.box("glow", Vector3(0.13, 0.2, 0.13), Vector3(x + side * 0.84, 1.7, z + 0.2), Color(1, 0.8, 0.5), 0.03)
		for y: float in [1.58, 1.82]:
			_kit.box("metal", Vector3(0.18, 0.035, 0.18), Vector3(x + side * 0.84, y, z + 0.2), Color("3a3540"), 0.01)
		_add_box(Vector3(x + side * 1.05, 1.2, z + 1.15), Vector3(0.24, 2.4, 0.24))
	_kit.box("paint", Vector3(1.4, 0.18, 0.14), Vector3(x, 2.22, z + 0.06), _trim, 0.03)
	_kit.box("wood", Vector3(2.3, 0.14, 0.14), Vector3(x, 2.46, z + 1.15), Color("b67c48"), 0.03)
	_kit.box("paint", Vector3(0.62, 0.3, 0.05), Vector3(x, 2.72, z + 1.5), _accent, 0.03, Vector3(0, 0, -4))
	_kit.box("wood", Vector3(1.04, 0.03, 0.3), Vector3(x, 0.004, z - 0.1), Color("a8703f"), 0.006)
	_kit.box("stone", Vector3(2.1, 0.02, 1.5), Vector3(x, 0.005, z + 0.8), Color("b7b3bf"), 0.006)


## A lumpy blanket on both slopes, icicles along the edges, and caps on whatever sticks out.
func _add_snow() -> void:
	var random := RandomNumberGenerator.new()
	random.seed = 12
	var left := -5.25
	var right := 12.05
	var front := 4.9
	var back := -11.45
	var ridge_z := (front + back) / 2.0
	var low := TOP - 0.12
	for side: float in [1.0, -1.0]:
		var edge := front if side > 0.0 else back
		var run := absf(edge - ridge_z)
		var blanket := func(u: float, v: float) -> Vector3:
			var x := lerpf(left, right, u)
			var hem := 0.1 * sin(u * 31.0) + 0.07 * sin(u * 77.0 + 1.0)
			var along := lerpf(-0.012, 1.0, v) + hem * 0.12 * (1.0 - v)
			var thick := 0.27 + 0.05 * sin(u * 23.0 + v * 9.0) + 0.04 * sin(u * 51.0 - v * 17.0)
			thick *= smoothstep(0.0, 0.05, v) * 0.75 + 0.25
			return Vector3(x, low + 4.6 * along - 0.22 * sin(u * PI) * along - 0.32 * sin(clampf(along, 0.0, 1.0) * PI) + thick, edge - side * run * along)
		_kit.sheet("paint", 90, 26, blanket, SNOW)
		for i in 58:
			var x := lerpf(left + 0.2, right - 0.2, (i + random.randf()) / 58.0)
			if side > 0.0 and absf(x - door_x) < 1.7:
				continue
			var long := random.randf_range(0.12, 0.5)
			_kit.lathe("paint", PackedVector2Array([Vector2(0, 0), Vector2(0.012, long * 0.4), Vector2(0.032, long), Vector2(0, long + 0.02)]), Vector3(x, low - long - 0.06, edge + side * 0.1), Color("bfe4ff"))
	for x: float in [-1.7, 8.0]: # on the dormers
		for side: float in [-1.0, 1.0]:
			_kit.box("paint", Vector3(1.32, 0.17, 2.72), Vector3(x + side * 0.5, TOP + 2.66, 1.82), SNOW, 0.07, Vector3(0, 0, -side * 38.0))
	var z := OUTLINE[0].y + THICK
	for side: float in [-1.0, 1.0]:
		_kit.box("paint", Vector3(1.55, 0.16, 1.7), Vector3(door_x + side * 0.62, 2.97, z + 0.72), SNOW, 0.07, Vector3(0, 0, -side * 30.0))
	_kit.box("paint", Vector3(1.0, 0.2, 1.0), Vector3(-0.05, 8.5, -1.2), SNOW, 0.09, Vector3(0, 18, -7))
	for x: float in [-3.1, -0.3, 6.6, 9.0]:
		_kit.box("paint", Vector3(1.86, 0.1, 0.2), Vector3(x, 2.57, z + 0.09), SNOW, 0.045)


func _add_box(at: Vector3, size: Vector3) -> void:
	var shape := BoxShape3D.new()
	shape.size = size
	var node := CollisionShape3D.new()
	node.shape = shape
	node.position = at
	_solid.add_child(node)
