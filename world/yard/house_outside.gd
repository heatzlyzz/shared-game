class_name HouseOutside
extends Node3D
## The outside of the house in the garden. The walls follow the rooms in HousePlan, one story on top of the other, with
## holes where the real windows are. Every house is dressed like its model on the street. HouseRoof puts the roof on.

const MeshKit := preload("res://world/lib/mesh_kit.gd")
const Shell := preload("res://world/lib/room_shell.gd")
## How high one story is.
const TOP := 3.0
const THICK := 0.16
## What each house looks like. "boards" and "door" pick another kind of wall and front door.
const LOOKS := {
	"cottage": {"wall": Color("f3dfa6"), "roof": Color("c2473a"), "accent": Color("2f9c94"), "timber": Color("7a4a2c")},
	"townhouse": {"wall": Color("ee96a4"), "roof": Color("3f5a9a"), "accent": Color("fff3e4"), "door": "awning", "quoins": Color("fff0dc")},
	"manor": {"wall": Color("93d2ab"), "roof": Color("2f6e58"), "accent": Color("2f6e58"), "door": "columns"},
	"lighthouse": {"wall": Color("eaf1f6"), "roof": Color("31599a"), "accent": Color("31599a"), "tower": true},
	"mansion": {"wall": Color("a995e0"), "roof": Color("613a8c"), "accent": Color("fff0dc"), "trim": Color("ffe2a0"), "door": "columns", "band": Color("e0aa3c")},
	"chalet": {"wall": Color("a8683c"), "roof": Color("8a4a34"), "accent": Color("3f8f5e"), "boards": "logs"},
	"toyworks": {"wall": Color("f2c253"), "roof": Color("d1493f"), "accent": Color("d1493f"), "door": "awning", "quoins": Color("d1493f")},
	"igloo": {"wall": Color("cfe8f6"), "roof": Color("cfe8f6"), "accent": Color("3b62b0"), "door": "arch", "boards": "ice"},
	"observatory": {"wall": Color("5a62ae"), "roof": Color("e9ddc6"), "accent": Color("d9a742"), "door": "star", "quoins": Color("f1e6d2")},
	"houseboat": {"wall": Color("f6ead0"), "roof": Color("2f5f7f"), "accent": Color("3f8f8a"), "door": "awning", "band": Color("d0503f"), "hull": Color("2f5f7f")},
	"submarine": {"wall": Color("7ba04e"), "roof": Color("6a9043"), "accent": Color("c94f3f"), "trim": Color("e0aa3c"), "door": "brick", "boards": "pickle", "band": Color("5c8440"), "hull": Color("4f7436")},
}
## The board over the porch.
const SIGNS := {"cottage": "GUS & PICKLES", "manor": "GOOSE MANOR", "lighthouse": "THE BRIGHT SIDE", "mansion": "ALL MINE", "chalet": "CUCKOO INN", "houseboat": "THE SLEEPY SOLE", "submarine": "S.S. GHERKIN"}
## Mitten Peak is always white: snow on the roof, the sills and the porch.
const SNOW := Color("eef5ff")
const STONE := Color("a9a7b5")

var house_id := "cottage"
var door_x := HousePlan.DOOR.x
var is_snowy := false
## Middle of each window, the way out of it, and its width.
var holes := []
## The outline of each story.
var shapes: Array[HouseShape] = []
var look := {}
var wall_color := Color.WHITE
var roof_color := Color.WHITE
var accent := Color.WHITE
var trim := Color("fff3da")
var kit := MeshKit.new(5)

var _solid := StaticBody3D.new()
## Curtained windows, one kit for each way they face.
var _facing := {}
## Windows you can look into: place, size and turn. See window_room.gdshader.
var _panes := []


func _ready() -> void:
	add_child(_solid)
	is_snowy = Towns.ALL[Towns.of(house_id)]["is_snowy"]
	look = LOOKS.get(house_id, LOOKS["cottage"])
	wall_color = look["wall"]
	roof_color = look["roof"]
	accent = look["accent"]
	trim = look.get("trim", trim)
	for story in HousePlan.stories(house_id):
		shapes.append(HouseShape.new(house_id, story))
	for story in shapes.size():
		for wall in shapes[story].walls:
			_add_wall(wall, story)
	_add_porch()
	HouseRoof.new(self).build()
	kit.commit(self)
	for yaw: float in _facing:
		var side := Node3D.new()
		side.rotation.y = yaw
		add_child(side)
		_facing[yaw].commit(side)
	_commit_panes()


## A window pane with a room behind it. The turn is in radians; 0 looks at the street.
func add_pane(at: Vector3, size: Vector2, yaw: float) -> void:
	_panes.append([at, size, yaw])


func _commit_panes() -> void:
	if _panes.is_empty():
		return
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var random := RandomNumberGenerator.new()
	random.seed = hash(house_id)
	for pane: Array in _panes:
		var turned := Basis(Vector3.UP, pane[2])
		# Now and then somebody has the light off already.
		var room := Vector2(random.randf(), 2.0 if random.randf() < 0.14 else 0.0)
		for c: Vector2 in [Vector2(-1, -1), Vector2(-1, 1), Vector2(1, 1), Vector2(-1, -1), Vector2(1, 1), Vector2(1, -1)]:
			var spot: Vector2 = c * pane[1] / 2.0
			tool.set_uv(spot)
			tool.set_uv2(room)
			tool.set_normal(turned.z)
			tool.add_vertex(pane[0] + turned * Vector3(spot.x, spot.y, 0))
	var node := MeshInstance3D.new()
	node.mesh = tool.commit()
	node.material_override = StreetSet.living("window", preload("res://world/street/window_room.gdshader"))
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)


## Finds the real windows in the rooms.
func read_windows(house: Node3D) -> void:
	for shell: Node3D in house.find_children("Shell", "StaticBody3D", true, false):
		if shell.get_script() != Shell:
			continue
		var origin := _place_in(shell, house)
		for w: Vector3 in shell.windows:
			var way: Vector3 = [Vector3.FORWARD, Vector3.RIGHT, Vector3.BACK, Vector3.LEFT][int(w.x)]
			holes.append([origin * shell._point(int(w.x), w.y, 1.65, 0.0), way, w.z])


## Is there a small roof over the front door in the way of a ladder here?
static func is_above_porch(house: String, at: Vector3) -> bool:
	var has_roof: bool = not LOOKS.get(house, {}).get("door", "porch") in ["star", "arch"]
	return has_roof and absf(at.x - HousePlan.DOOR.x) < 1.9 and at.z > HousePlan.DOOR.y - 0.5


## Top of the highest wall.
func top() -> float:
	return TOP * shapes.size()


## Is there a real window near this corner of the house, on either side of it?
func has_window_near(corner: Vector2, reach: float) -> bool:
	return holes.any(func(hole): return Vector2(hole[0].x, hole[0].z).distance_to(corner) < reach + hole[2] / 2.0)


func _place_in(node: Node3D, top_node: Node) -> Transform3D:
	var place := Transform3D.IDENTITY
	while node and node != top_node:
		place = node.transform * place
		node = node.get_parent() as Node3D
	return place


func _add_wall(wall: Dictionary, story: int) -> void:
	var from: Vector2 = wall["from"]
	var to: Vector2 = wall["to"]
	var along := (to - from).normalized()
	var out := Vector3(wall["out"].x, 0, wall["out"].y)
	var length := from.distance_to(to)
	var low := TOP * story
	var high := low + TOP
	var gaps := [] # start, end, bottom, top
	var door := HousePlan.DOOR - from
	if story == 0 and out.z > 0.9 and absf(door.y) < 0.3 and door.dot(along) > 0.0 and door.dot(along) < length:
		gaps.append([door.dot(along) - 0.52, door.dot(along) + 0.52, 0.0, 2.12])
	for hole in holes:
		var at := Vector2(hole[0].x, hole[0].z) - from
		if hole[1].dot(out) > 0.9 and absf(at.dot(wall["out"])) < 0.5 and hole[0].y > low and hole[0].y < high and at.dot(along) > 0.0 and at.dot(along) < length:
			gaps.append([at.dot(along) - hole[2] / 2.0, at.dot(along) + hole[2] / 2.0, hole[0].y - 0.65, hole[0].y + 0.65])
	gaps.sort_custom(func(a, b): return a[0] < b[0])
	# Outer corners are closed by the wall that starts there.
	var start := -THICK if wall["is_start_outer"] else 0.0
	for gap in gaps:
		_board(from, along, out, start, gap[0], low, high)
		_board(from, along, out, gap[0], gap[1], low, gap[2])
		_board(from, along, out, gap[0], gap[1], gap[3], high)
		if gap[2] > low:
			_window_trim(from, along, out, gap, story)
		start = gap[1]
	_board(from, along, out, start, length, low, high)
	var is_plain: bool = look.get("boards", "") == "ice"
	if story == 0 and not is_plain:
		start = 0.0
		for gap in gaps + [[length, length, 1.0, 1.0]]:
			if gap[2] == 0.0 or gap[0] == length:
				if look.has("hull"): # a red belly, a white line, and rivets
					_piece("paint", from, along, out, start, gap[0], -0.4, 0.5, 0.1, look["hull"], 0.03)
					_piece("paint", from, along, out, start, gap[0], 0.46, 0.58, 0.14, trim, 0.03)
					for k in int((gap[0] - start) / 0.45):
						_piece("metal", from, along, out, start + 0.2 + k * 0.45, start + 0.25 + k * 0.45, 0.32, 0.37, 0.13, look["hull"].lightened(0.35), 0.015)
				else:
					_piece("stone", from, along, out, start, gap[0], 0.0, 0.3, 0.06, STONE, 0.03)
				start = gap[1]
	if not is_plain:
		_piece("paint", from, along, out, -0.05, length + 0.05, high - 0.24, high, 0.05, look.get("band", trim), 0.02)
	if story > 0:
		_piece("paint", from, along, out, -0.08, length + 0.08, low - 0.1, low + 0.1, 0.09, look.get("band", trim), 0.03)
	for end: Array in [[0.0, wall["is_start_outer"], 1.0], [length, wall["is_end_outer"], -1.0]]:
		if not end[1] or is_plain:
			continue
		if look.has("quoins"): # big stones, long and short in turn
			for i in 9:
				var wide := 0.42 if i % 2 == 0 else 0.26
				var y := low + 0.34 + i * 0.27
				_piece("paint", from, along, out, minf(end[0] - THICK * end[2], end[0] + wide * end[2]), maxf(end[0] - THICK * end[2], end[0] + wide * end[2]), y, y + 0.245, 0.05, look["quoins"], 0.025)
		elif look.get("boards", "") == "pickle": # no corners on a pickle
			if end[2] > 0.0:
				var bend: Vector2 = from + along * (end[0] - THICK * 0.5) + Vector2(out.x, out.z) * THICK * 0.5
				kit.cylinder("gloss", 0.17, 0.17, high - low, Vector3(bend.x, low, bend.y), wall_color, 20)
		elif look.get("boards", "") != "logs":
			_piece("paint", from, along, out, end[0] - 0.13, end[0] + 0.1, low + 0.3, high, 0.05, trim, 0.025)
	if look.get("boards", "") == "pickle":
		_iron_bands(from, along, out, length, low, high, gaps)
	if story == 0 and look.has("timber"):
		_timbers(from, along, out, length, gaps)
	_add_curtained(wall, gaps, story, along, out, length)


## Rusty hoops round the hull, with rivets, wherever no window is in the way.
func _iron_bands(from: Vector2, along: Vector2, out: Vector3, length: float, low: float, high: float, gaps: Array) -> void:
	var count := floori(length / 4.2)
	for i in count:
		var x := length * (i + 1) / (count + 1)
		for gap in gaps:
			if x > gap[0] - 0.5 and x < gap[1] + 0.5:
				x = gap[1] + 0.55
		if x > length - 0.3:
			continue
		var box := _span(from, along, out, x - 0.11, x + 0.11, low, high, THICK - 0.02, THICK + 0.07)
		kit.box("paint", box.size, box.get_center(), Color("8a4a34"), 0.03)
		for k in 9:
			var at := from + along * x
			kit.ball("metal", 0.035, Vector3(at.x, low + 0.25 + k * 0.32, at.y) + out * (THICK + 0.075), Color("a9b3ae"), Vector3.ONE, 8)


## Dark beams between the windows.
func _timbers(from: Vector2, along: Vector2, out: Vector3, length: float, gaps: Array) -> void:
	_piece("wood", from, along, out, 0.0, length, 2.56, 2.72, 0.045, look["timber"], 0.02)
	var count := maxi(1, roundi(length / 2.3))
	for i in range(1, count):
		var x := length * i / count
		if gaps.all(func(gap): return x < gap[0] - 0.8 or x > gap[1] + 0.8):
			_piece("wood", from, along, out, x - 0.08, x + 0.08, 0.3, 2.56, 0.045, look["timber"], 0.02)


## On the front the curtains are drawn, and upstairs on the other sides too. These do not open.
func _add_curtained(wall: Dictionary, gaps: Array, story: int, along: Vector2, out: Vector3, length: float) -> void:
	if story == 0 and out.z < 0.9 or length < 2.4 or house_id == "igloo" and out.z < 0.9:
		return
	var free := []
	for gap in gaps:
		var is_door: bool = gap[2] == 0.0
		free.append([gap[0] - (1.9 if is_door else 1.7), gap[1] + (1.9 if is_door else 1.7)])
	for turret in turrets():
		var at: float = (turret - wall["from"]).dot(along)
		if absf((turret - wall["from"]).dot(wall["out"])) < 0.3:
			free.append([at - turret_radius() - 1.2, at + turret_radius() + 1.2])
	var room := 2.75 if story == 0 else 3.4
	var count := maxi(1, floori(length / room))
	for i in count:
		var x := length * (i + 0.5) / count
		if x < 1.25 or x > length - 1.25 or free.any(func(span): return x > span[0] and x < span[1]):
			continue
		var at: Vector2 = wall["from"] + along * x
		_closed_window(Vector3(at.x, TOP * story + 1.65, at.y) + out * THICK, out)


## A piece of wall with its collision. u runs along the wall.
func _board(from: Vector2, along: Vector2, out: Vector3, u0: float, u1: float, y0: float, y1: float) -> void:
	if u1 - u0 < 0.01 or y1 - y0 < 0.01:
		return
	var box := _span(from, along, out, u0, u1, y0, y1, 0.0, THICK)
	_add_box(box.get_center(), box.size)
	match look.get("boards", ""):
		"logs":
			kit.box("siding", box.size, box.get_center(), wall_color.darkened(0.35), 0.0)
			var a := from + along * (u0 - (0.2 if u0 < 0.0 else 0.0))
			var b := from + along * u1
			var rows := ceili((y1 - y0) / 0.25)
			var high := (y1 - y0) / rows
			for i in rows:
				var y := y0 + (i + 0.5) * high
				kit.rod("wood", Vector3(a.x, y, a.y) + out * 0.13, Vector3(b.x, y, b.y) + out * 0.13, high * 0.56, wall_color.lightened(0.06 * ((i * 7) % 3)), 10)
		"ice":
			kit.box("paint", box.size, box.get_center(), wall_color.darkened(0.3), 0.0)
			var rows := maxi(1, roundi((y1 - y0) / 0.5))
			var high := (y1 - y0) / rows
			for i in rows:
				var count := maxi(1, roundi((u1 - u0) / 0.95))
				var wide := (u1 - u0) / count
				var shift := wide * 0.5 if i % 2 and count > 1 else 0.0
				for k in count + int(shift > 0.0):
					var left := maxf(u0, u0 + k * wide - shift)
					var right := minf(u1, u0 + (k + 1) * wide - shift)
					var block := _span(from, along, out, left + 0.012, right - 0.012, y0 + i * high + 0.012, y0 + (i + 1) * high - 0.012, 0.1, THICK + 0.045)
					kit.box("paint", block.size, block.get_center(), [Color("d9eef9"), Color("bfe0f3"), Color("eaf6fd"), Color("a9d3ee")][hash([k, i, roundi(from.x * 10)]) % 4], 0.03)
		"pickle": # smooth, with darker stripes and warts
			kit.box("gloss", box.size, box.get_center(), wall_color, 0.0)
			for i in int((u1 - u0) / 0.62):
				var u := u0 + 0.31 + i * 0.62
				var stripe := _span(from, along, out, u - 0.07, u + 0.07, y0, y1, 0.1, THICK + 0.02)
				kit.box("gloss", stripe.size, stripe.get_center(), wall_color.darkened(0.16), 0.02)
			for i in int((u1 - u0) * (y1 - y0) * 2.2):
				var dice := hash([i, roundi(from.x * 10), roundi(from.y * 10), roundi(u0 * 10), roundi(y0 * 10)])
				var at := from + along * lerpf(u0 + 0.08, maxf(u0 + 0.08, u1 - 0.08), (dice % 997) / 997.0)
				kit.ball("gloss", 0.03 + 0.03 * ((dice / 7) % 10) / 10.0, Vector3(at.x, lerpf(y0 + 0.08, maxf(y0 + 0.08, y1 - 0.08), ((dice / 997) % 991) / 991.0), at.y) + out * THICK, wall_color.lightened(0.14), Vector3.ONE, 8)
		_:
			kit.box("siding", box.size, box.get_center(), wall_color, 0.0)


func _piece(mat: String, from: Vector2, along: Vector2, out: Vector3, u0: float, u1: float, y0: float, y1: float, depth: float, color: Color, radius: float) -> void:
	var box := _span(from, along, out, u0, u1, y0, y1, THICK - 0.02, THICK + depth + (0.08 if look.has("boards") else 0.0))
	kit.box(mat, box.size, box.get_center(), color, radius)


func _span(from: Vector2, along: Vector2, out: Vector3, u0: float, u1: float, y0: float, y1: float, near: float, far: float) -> AABB:
	var a := Vector3(from.x + along.x * u0, y0, from.y + along.y * u0) + out * near
	var b := Vector3(from.x + along.x * u1, y1, from.y + along.y * u1) + out * far
	return AABB(a, Vector3.ZERO).expand(b)


## A thick frame, a sill, shutters and a small roof, so that it is easy to spot in the dark.
func _window_trim(from: Vector2, along: Vector2, out: Vector3, gap: Array, story: int) -> void:
	var a: float = gap[0]
	var b: float = gap[1]
	var low: float = gap[2]
	for side in [[a - 0.13, a], [b, b + 0.13]]:
		_piece("paint", from, along, out, side[0], side[1], low - 0.02, low + 1.32, 0.07, trim, 0.025)
	_piece("paint", from, along, out, a - 0.2, b + 0.2, low + 1.3, low + 1.46, 0.1, trim, 0.03)
	_piece("paint", from, along, out, a - 0.22, b + 0.22, low - 0.12, low, 0.2, trim, 0.03)
	for side in [[a - 0.62, a - 0.16], [b + 0.16, b + 0.62]] if look.get("boards", "") != "pickle" else []:
		_piece("paint", from, along, out, side[0], side[1], low, low + 1.3, 0.05, accent, 0.02)
		for i in 9:
			_piece("paint", from, along, out, side[0] + 0.06, side[1] - 0.06, low + 0.1 + i * 0.125, low + 0.18 + i * 0.125, 0.075, accent.lightened(0.08), 0.012)
	if story == 0: # a crate to step on
		_piece("wood", from, along, out, a + 0.1, b - 0.1, 0.0, 0.34, 0.5, Color("a8703f"), 0.02)
		_piece("wood", from, along, out, a + 0.06, b - 0.06, 0.33, 0.39, 0.54, Color("c08a52"), 0.012)


## A window with drawn curtains, a flower box and shutters.
func _closed_window(where: Vector3, out: Vector3) -> void:
	if look.get("boards", "") == "pickle":
		_porthole(where, out)
		return
	var yaw := atan2(out.x, out.z)
	var on: MeshKit = _facing.get_or_add(yaw, MeshKit.new(6))
	var at := where.rotated(Vector3.UP, -yaw) + Vector3(0, 0, 0.1 if look.has("boards") else 0.0)
	on.box("paint", Vector3(1.64, 1.54, 0.08), at + Vector3(0, 0, 0.03), trim, 0.03)
	add_pane((at + Vector3(0, 0, 0.082)).rotated(Vector3.UP, yaw), Vector2(1.36, 1.26), yaw)
	var shutter := accent
	for side: float in [-1.0, 1.0]:
		var hang := func(u: float, v: float) -> Vector3:
			return at + Vector3(side * (0.66 - u * (0.34 + 0.22 * pow(v - 0.5, 2.0))), 0.62 - v * 1.24, 0.085 + 0.008 * sin(u * 26.0))
		on.sheet("fabric", 16, 6, hang, accent if accent.s > 0.2 else roof_color.lightened(0.3))
		# One in four hangs from its last hinge.
		var tilt := side * 5.0 if hash([roundi(where.x * 10.0), roundi(where.z * 10.0), side]) % 4 == 0 else 0.0
		on.box("paint", Vector3(0.42, 1.36, 0.06), at + Vector3(side * 1.06, 0, 0.03), shutter, 0.02, Vector3(0, 0, tilt))
		for i in 9:
			var slat := Vector3(0, -0.52 + i * 0.13, 0.07).rotated(Vector3.BACK, deg_to_rad(tilt))
			on.box("paint", Vector3(0.32, 0.08, 0.03), at + Vector3(side * 1.06, 0, 0) + slat, shutter.lightened(0.08), 0.01, Vector3(-14, 0, tilt))
	on.box("paint", Vector3(0.05, 1.26, 0.04), at + Vector3(0, 0, 0.1), trim, 0.01)
	on.box("paint", Vector3(1.36, 0.05, 0.04), at + Vector3(0, 0.1, 0.1), trim, 0.01)
	on.box("paint", Vector3(1.9, 0.13, 0.16), at + Vector3(0, 0.82, 0.07), trim, 0.03)
	on.box("wood", Vector3(1.6, 0.24, 0.3), at + Vector3(0, -0.9, 0.18), Color("a8703f"), 0.02)
	if is_snowy:
		on.box("paint", Vector3(1.55, 0.16, 0.28), at + Vector3(0, -0.74, 0.19), SNOW, 0.07)
		on.box("paint", Vector3(1.86, 0.1, 0.2), at + Vector3(0, 0.92, 0.09), SNOW, 0.045)
	else:
		_flowers(on, at + Vector3(0, -0.77, 0.2), 1.45, 9)


## A big brass porthole with curtains and a box of flowers.
func _porthole(where: Vector3, out: Vector3) -> void:
	var yaw := atan2(out.x, out.z)
	var on: MeshKit = _facing.get_or_add(yaw, MeshKit.new(6))
	var at := where.rotated(Vector3.UP, -yaw)
	var ahead := Transform3D(Basis(Vector3.RIGHT, PI / 2), at)
	add_pane((at + Vector3(0, 0, 0.03)).rotated(Vector3.UP, yaw), Vector2(0.86, 0.86), yaw)
	on.lathe_at("metal", PackedVector2Array([Vector2(0.44, 0.02), Vector2(0.46, 0.09), Vector2(0.55, 0.12), Vector2(0.64, 0.09), Vector2(0.68, 0.0)]), ahead, trim, 40)
	for i in 10:
		var a := TAU * (i + 0.5) / 10.0
		on.ball("metal", 0.034, at + Vector3(cos(a) * 0.57, sin(a) * 0.57, 0.105), trim.lightened(0.2), Vector3(1, 1, 0.6), 8)
	for side: float in [-1.0, 1.0]:
		on.sheet("fabric", 10, 6, func(u: float, v: float) -> Vector3:
			var down := lerpf(0.43, -0.3, v)
			var edge := sqrt(maxf(0.0, 0.2 - down * down))
			var x := lerpf(edge, maxf(0.0, edge - 0.1 - 0.18 * v), u)
			return at + Vector3(side * x, down, 0.045 + 0.008 * sin(u * 22.0)), accent)
	on.box("metal", Vector3(0.035, 0.88, 0.03), at + Vector3(0, 0, 0.055), trim, 0.01)
	on.box("wood", Vector3(1.2, 0.22, 0.26), at + Vector3(0, -0.84, 0.15), Color("f4ead2"), 0.02)
	_flowers(on, at + Vector3(0, -0.74, 0.17), 1.05, 7)


func _flowers(on: MeshKit, at: Vector3, wide: float, count: int) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = hash(at)
	for i in count:
		var spot := at + Vector3((float(i) / (count - 1) - 0.5) * wide, 0, random.randf_range(-0.05, 0.05))
		var height := random.randf_range(0.08, 0.2)
		on.rod("leaf", spot, spot + Vector3(0, height, 0), 0.008, Color("4f9a48"))
		var color: Color = [Color("ff6f7d"), Color("ffd257"), Color("ffffff"), Color("c58cf0")][random.randi() % 4]
		for k in 6:
			var way := Vector3(cos(k * TAU / 6.0), 0.15, sin(k * TAU / 6.0)) * 0.035
			on.ball("paint", 0.026, spot + Vector3(0, height, 0) + way, color, Vector3(1, 0.5, 1), 6)
		on.ball("paint", 0.02, spot + Vector3(0, height + 0.012, 0), Color("ffb52e"), Vector3.ONE, 6)


## The corners of the house with a round tower on them. It stands around the corner, never inside a room.
func turrets() -> Array[Vector2]:
	var found: Array[Vector2] = []
	if house_id not in ["lighthouse", "mansion"]:
		return found
	var corners: Array[Vector2] = []
	for wall in shapes[0].walls:
		if wall["is_start_outer"]:
			corners.append(wall["from"])
	# From the front to the back.
	corners.sort_custom(func(a, b): return a.y > b.y + 0.1 or absf(a.y - b.y) <= 0.1 and a.x < b.x)
	for corner in corners:
		var is_free := not has_window_near(corner, turret_radius() + 0.2) and corner.distance_to(HousePlan.DOOR) > turret_radius() + 2.2
		# Either the rooms upstairs have the same corner, or they stay away from the tower.
		if is_free and (story_at(corner) == shapes.size() - 1 or not shapes[-1].has(corner, turret_radius() + 0.3)):
			found.append(corner)
		if found.size() == (1 if house_id == "lighthouse" else 2):
			break
	return found


## The highest story that has a wall corner here.
func story_at(corner: Vector2) -> int:
	for story in range(shapes.size() - 1, -1, -1):
		if shapes[story].walls.any(func(wall): return wall["is_start_outer"] and wall["from"].distance_to(corner) < 0.05):
			return story
	return 0


func turret_radius() -> float:
	return 1.55 if house_id == "mansion" else 1.75


## Which way the house lies from an outer corner: -1 or 1 along x and z.
func inward(corner: Vector2) -> Vector2:
	for way: Vector2 in [Vector2(1, 1), Vector2(1, -1), Vector2(-1, 1), Vector2(-1, -1)]:
		if shapes[0].has(corner + way * 0.3):
			return way
	return Vector2.ONE


# --- the front door ---

func _add_porch() -> void:
	var z := HousePlan.DOOR.y + THICK
	var x := door_x
	var kind: String = look.get("door", "porch")
	var gold := Color("e0aa3c")
	for side: float in [-1.0, 1.0]:
		kit.box("paint", Vector3(0.16, 2.2, 0.12), Vector3(x + side * 0.594, 1.1, z + 0.05), trim, 0.025)
		kit.box("metal", Vector3(0.09, 0.09, 0.2), Vector3(x + side * 0.84, 1.84, z + 0.08), Color("3a3540"), 0.015)
		kit.box("glow", Vector3(0.13, 0.2, 0.13), Vector3(x + side * 0.84, 1.7, z + 0.2), Color(1, 0.8, 0.5), 0.03)
		for y: float in [1.58, 1.82]:
			kit.box("metal", Vector3(0.18, 0.035, 0.18), Vector3(x + side * 0.84, y, z + 0.2), Color("3a3540"), 0.01)
	kit.box("paint", Vector3(1.4, 0.18, 0.14), Vector3(x, 2.22, z + 0.06), trim, 0.03)
	kit.box("wood", Vector3(1.04, 0.03, 0.3), Vector3(x, 0.004, z - 0.1), Color("a8703f"), 0.006)
	kit.box("stone", Vector3(2.1, 0.02, 1.5), Vector3(x, 0.005, z + 0.8), Color("b7b3bf"), 0.006)
	match kind:
		"porch":
			for side: float in [-1.0, 1.0]: # posts with braces hold up a small roof
				kit.box("wood", Vector3(0.14, 2.45, 0.14), Vector3(x + side * 1.05, 1.22, z + 1.15), Color("b67c48"), 0.03)
				kit.box("stone", Vector3(0.28, 0.24, 0.28), Vector3(x + side * 1.05, 0.12, z + 1.15), STONE, 0.05)
				kit.box("wood", Vector3(0.1, 0.6, 0.1), Vector3(x + side * 0.86, 2.2, z + 1.15), Color("b67c48"), 0.02, Vector3(0, 0, side * -42.0))
				_add_box(Vector3(x + side * 1.05, 1.2, z + 1.15), Vector3(0.24, 2.4, 0.24))
			kit.box("wood", Vector3(2.3, 0.14, 0.14), Vector3(x, 2.46, z + 1.15), Color("b67c48"), 0.03)
			_small_roof(x, z, 1.55, accent)
		"columns":
			for side: float in [-1.0, 1.0]:
				kit.lathe("paint", PackedVector2Array([Vector2(0, 0), Vector2(0.24, 0), Vector2(0.24, 0.12), Vector2(0.17, 0.18), Vector2(0.145, 1.0), Vector2(0.13, 2.22), Vector2(0.2, 2.3), Vector2(0.22, 2.4), Vector2(0, 2.4)]), Vector3(x + side * 1.12, 0, z + 1.2), trim, 20)
				kit.box("paint", Vector3(0.2, 2.35, 0.06), Vector3(x + side * 1.12, 1.18, z + 0.03), trim, 0.02)
				_add_box(Vector3(x + side * 1.12, 1.2, z + 1.2), Vector3(0.34, 2.4, 0.34))
			kit.box("paint", Vector3(2.7, 0.2, 1.42), Vector3(x, 2.5, z + 0.72), trim, 0.03)
			_small_roof(x, z, 1.75, look.get("band", accent))
			if house_id == "mansion": # a red carpet
				kit.box("cloth", Vector3(1.0, 0.026, 1.6), Vector3(x, 0.008, z + 0.9), Color("c02f3c"), 0.006)
		"awning":
			var red := Color("d8404a")
			for i in 9: # striped cloth on a frame
				var left := x - 1.35 + i * 0.3
				var strip := func(u: float, v: float) -> Vector3:
					var hem := 0.05 * sin(u * PI) if v > 0.99 else 0.0
					return Vector3(left + u * 0.3, 2.86 - 0.5 * pow(v, 1.25) - hem, z + 0.02 + 1.2 * v)
				kit.sheet("fabric", 5, 10, strip, red if i % 2 == 0 else Color("fff6e6"))
				kit.box("fabric", Vector3(0.3, 0.17, 0.02), Vector3(left + 0.15, 2.29, z + 1.22), red if i % 2 == 0 else Color("fff6e6"), 0.008)
			for side: float in [-1.0, 1.0]:
				kit.rod("metal", Vector3(x + side * 1.33, 2.3, z), Vector3(x + side * 1.33, 2.38, z + 1.2), 0.018, Color("3a3540"))
				# potted trees
				kit.lathe("paint", PackedVector2Array([Vector2(0, 0), Vector2(0.17, 0), Vector2(0.23, 0.36), Vector2(0.26, 0.4), Vector2(0, 0.38)]), Vector3(x + side * 1.2, 0, z + 0.36), Color("cf7146"))
				kit.rod("wood", Vector3(x + side * 1.2, 0.36, z + 0.36), Vector3(x + side * 1.2, 0.8, z + 0.36), 0.03, Color("7a4a2c"))
				for y: Array in [[0.95, 0.27], [1.28, 0.2]]:
					kit.ball("leaf", y[1], Vector3(x + side * 1.2, y[0], z + 0.36), Color("3f8a4c"), Vector3.ONE, 14)
				_add_box(Vector3(x + side * 1.2, 0.7, z + 0.36), Vector3(0.44, 1.4, 0.44))
			if is_snowy:
				kit.box("paint", Vector3(2.72, 0.14, 0.62), Vector3(x, 2.88, z + 0.34), SNOW, 0.07, Vector3(9, 0, 0))
		"arch":
			_ice_tunnel(x, z)
		"brick": # the front of a house that was not using it
			var paints: Array[Color] = [Color("b5533c"), Color("a24532"), Color("c56a4d"), Color("ad4c38")]
			for row in 19:
				for side: float in [-1.0, 1.0]:
					var wide := 0.3 if row % 2 else 0.24
					kit.box("stone", Vector3(wide, 0.125, 0.3), Vector3(x + side * (0.98 - (0.3 - wide) / 2.0), 0.07 + row * 0.14, z + 0.9), paints[(row * 3 + int(side)) % 4], 0.02)
					for k in 2:
						kit.box("stone", Vector3(0.18, 0.125, 0.35), Vector3(x + side * 1.03, 0.07 + row * 0.14, z + 0.2 + k * 0.37 + (0.05 if row % 2 else 0.0)), paints[(row + k * 2) % 4], 0.02)
			for side: float in [-1.0, 1.0]:
				_add_box(Vector3(x + side * 1.0, 1.3, z + 0.52), Vector3(0.28, 2.6, 1.04))
				kit.lathe("paint", PackedVector2Array([Vector2(0, 0), Vector2(0.17, 0), Vector2(0.23, 0.36), Vector2(0.26, 0.4), Vector2(0, 0.38)]), Vector3(x + side * 1.5, 0, z + 1.0), Color("f4ead2"), 22)
				for k in 9:
					kit.ball("leaf", 0.15, Vector3(x + side * 1.5 + 0.13 * sin(k * 2.4), 0.5 + k * 0.05, z + 1.0 + 0.13 * cos(k * 2.4)), Color("4f9a48").lightened(0.05 * (k % 3)), Vector3.ONE, 8)
			for k in 7: # bricks over the door
				kit.box("stone", Vector3(0.25, 0.26, 0.3), Vector3(x - 0.81 + k * 0.27, 2.62, z + 0.9), paints[k % 4], 0.02)
			var old := roof_color
			roof_color = Color("b8432f")
			_small_roof(x, z - 0.15, 1.56, accent)
			roof_color = old
			kit.rod("metal", Vector3(x + 0.72, 2.45, z + 1.05), Vector3(x + 0.78, 2.5, z + 1.45), 0.02, Color("3a3540"), 8)
			kit.lathe("paint", PackedVector2Array([Vector2(0.2, 0), Vector2(0.17, 0.06), Vector2(0.05, 0.13), Vector2(0, 0.13)]), Vector3(x + 0.78, 2.33, z + 1.45), Color("2f8f7c"), 20)
			kit.ball("glow", 0.07, Vector3(x + 0.78, 2.32, z + 1.45), Color(1, 0.8, 0.5), Vector3.ONE, 12)
		"star":
			for i in 13:
				var turned := PI * i / 12.0
				kit.box("paint", Vector3(0.3, 0.2, 0.2), Vector3(x + cos(turned) * 0.86, 2.05 + sin(turned) * 0.72, z + 0.08), Color("f1e6d2") if i % 2 else Color("fff8ea"), 0.03, Vector3(0, 0, rad_to_deg(turned) + 90.0))
			kit.box("glow", Vector3(1.1, 0.34, 0.03), Vector3(x, 2.45, z + 0.04), Color(1.0, 0.8, 0.42), 0.0)
			_star(Vector3(x, 2.96, z + 0.2), 0.32, gold)
			for side: float in [-1.0, 1.0]:
				_star(Vector3(x + side * 1.75, 2.35, z + 0.05), 0.13, gold)
				_star(Vector3(x + side * 1.35, 2.72, z + 0.05), 0.09, gold)


func _small_roof(x: float, z: float, wide: float, sign_color: Color) -> void:
	for side: float in [-1.0, 1.0]:
		kit.box("shingles", Vector3(wide, 0.09, 1.65), Vector3(x + side * wide * 0.4, 2.86, z + 0.72), roof_color, 0.03, Vector3(0, 0, -side * 30.0))
		kit.box("paint", Vector3(wide + 0.03, 0.14, 0.08), Vector3(x + side * wide * 0.4, 2.84, z + 1.56), trim, 0.02, Vector3(0, 0, -side * 30.0))
		if is_snowy:
			kit.box("paint", Vector3(wide, 0.16, 1.7), Vector3(x + side * wide * 0.4, 2.97, z + 0.72), SNOW, 0.07, Vector3(0, 0, -side * 30.0))
	kit.box("paint", Vector3(1.24, 0.34, 0.05), Vector3(x, 2.7, z + 1.52), sign_color, 0.03, Vector3(0, 0, -3))
	kit.box("paint", Vector3(1.14, 0.24, 0.05), Vector3(x, 2.7, z + 1.53), trim, 0.02, Vector3(0, 0, -3))
	for side: float in [-1.0, 1.0]:
		kit.ball("metal", 0.018, Vector3(x + side * 0.52, 2.7 - side * 0.027, z + 1.56), Color("3a3540"), Vector3.ONE, 8)
	var words := Label3D.new()
	words.text = SIGNS.get(house_id, "")
	words.font_size = 64
	words.pixel_size = minf(0.0026, 0.95 / (words.text.length() * 40.0))
	words.modulate = Color(0.25, 0.14, 0.1)
	words.outline_size = 0
	words.shaded = true
	words.position = Vector3(x, 2.7, z + 1.56)
	words.rotation.z = deg_to_rad(-3)
	add_child(words)


## Two rings of ice blocks to walk through.
func _ice_tunnel(x: float, z: float) -> void:
	for ring in 3:
		var at := z + 0.22 + ring * 0.42
		for i in 11:
			var turned := PI * (i + 0.5) / 11.0
			var spot := Vector3(x + cos(turned) * 1.22, 1.35 + sin(turned) * 1.2, at)
			kit.box("paint", Vector3(0.4, 0.3, 0.39), spot, [Color("d9eef9"), Color("bfe0f3"), Color("a9d3ee")][(i + ring) % 3], 0.05, Vector3(0, 0, rad_to_deg(turned) + 90.0))
		for side: float in [-1.0, 1.0]:
			for k in 3:
				kit.box("paint", Vector3(0.3, 0.43, 0.39), Vector3(x + side * 1.22, 0.22 + k * 0.45, at), [Color("bfe0f3"), Color("eaf6fd"), Color("d9eef9")][(k + ring) % 3], 0.05)
	for side: float in [-1.0, 1.0]:
		_add_box(Vector3(x + side * 1.22, 1.2, z + 0.64), Vector3(0.34, 2.4, 1.28))


## A flat star with five points, facing the street.
func _star(at: Vector3, big: float, color: Color) -> void:
	for i in 5:
		var turned := TAU * i / 5.0 + PI / 2.0
		var tip := at + Vector3(cos(turned), sin(turned), 0) * big
		kit.rod("metal", at, tip, big * 0.36, color, 4, 0.004)


func add_solid(at: Vector3, size: Vector3) -> void:
	_add_box(at, size)


func _add_box(at: Vector3, size: Vector3) -> void:
	var shape := BoxShape3D.new()
	shape.size = size
	var node := CollisionShape3D.new()
	node.shape = shape
	node.position = at
	_solid.add_child(node)
