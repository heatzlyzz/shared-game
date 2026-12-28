@tool
extends StaticBody3D
## Floor, walls, ceiling and trim of one room, centred on the origin with the floor at y = 0.
## Walls are 0.1 thick here; the neighbouring room adds the other half.
##
## Openings are Vector3(wall, middle, width). Wall: 0 north (-Z), 1 east (+X), 2 south, 3 west.
## "middle" is the x or z position along that wall.

enum LowerWall { PLAIN, PANELS, TILES }

const MeshKit := preload("res://world/lib/mesh_kit.gd")
const THICK := 0.1
const DOOR_HEIGHT := 2.12
const WINDOW_Y := Vector2(1.0, 2.3)

@export var size := Vector2(4, 4)
@export var height := 2.8
@export var doorways: Array[Vector3] = []
@export var windows: Array[Vector3] = []
## Stretches of wall without skirting or panels, for example behind the front door.
@export var bare: Array[Vector3] = []
@export_group("Look")
@export var wall_material := "wallpaper_living"
@export var floor_material := "floor_oak"
@export var lower_wall := LowerWall.PANELS
@export var tile_material := "tiles_splash"
@export var lower_height := 0.92
@export var trim_color := Color("d9ccb4")
@export var ceiling_color := Color("cbbfa9")
@export var beams := false

var kit: MeshKit
## The invisible walls in the windows, in the order of `windows`.
var panes: Array[CollisionShape3D] = []


func _ready() -> void:
	kit = MeshKit.new(7)
	panes.resize(windows.size())
	var full := Vector3(size.x + THICK * 2, 0.2, size.y + THICK * 2)
	_slab(floor_material, full, Vector3(0, -0.1, 0), Color.WHITE)
	_slab("plaster", full, Vector3(0, height + 0.1, 0), ceiling_color)
	for wall in 4:
		_wall(wall)
	if beams:
		for i in 4:
			var z := (i - 1.5) * size.y / 4.4
			kit.box("wood", Vector3(size.x, 0.13, 0.16), Vector3(0, height - 0.065, z), Color("6b4128"), 0.015)
	kit.commit(self)


func _wall(wall: int) -> void:
	var reach := _length(wall) / 2
	var end := reach + (THICK if wall % 2 == 0 else 0.0)
	var openings: Array[Vector4] = [] # from, to, bottom, top
	var gaps: Array[Vector2] = [] # where the lower trim stops
	for d in doorways:
		if int(d.x) == wall:
			openings.append(Vector4(d.y - d.z / 2, d.y + d.z / 2, 0.0, DOOR_HEIGHT))
			gaps.append(Vector2(d.y - d.z / 2 - 0.09, d.y + d.z / 2 + 0.09))
			_doorway(wall, d.y, d.z)
	for w in windows:
		if int(w.x) == wall:
			openings.append(Vector4(w.y - w.z / 2, w.y + w.z / 2, WINDOW_Y.x, WINDOW_Y.y))
			# nothing gets through while the window is shut
			var pane := _block(wall, w.y - w.z / 2, w.y + w.z / 2, WINDOW_Y.x, WINDOW_Y.y, 0.0, -THICK)
			panes[windows.find(w)] = _solid(pane.size, pane.get_center())
	for b in bare:
		if int(b.x) == wall:
			gaps.append(Vector2(b.y - b.z / 2, b.y + b.z / 2))
	openings.sort_custom(func(a: Vector4, b: Vector4) -> bool: return a.x < b.x)
	gaps.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x)
	var at := -end
	for o in openings:
		_wall_part(wall, at, o.x, 0.0, height)
		_wall_part(wall, o.x, o.y, 0.0, o.z)
		_wall_part(wall, o.x, o.y, o.w, height)
		at = o.y
	_wall_part(wall, at, end, 0.0, height)
	at = -reach
	for g in gaps + [Vector2(reach, reach)] as Array[Vector2]:
		if g.x - at > 0.05:
			_lower(wall, at, g.x)
		at = g.y
	_strip(wall, -reach, reach, height - 0.05, height, 0.12, 0.012)
	_strip(wall, -reach, reach, height - 0.1, height - 0.05, 0.075, 0.02)
	_strip(wall, -reach, reach, height - 0.14, height - 0.1, 0.035, 0.01)


## Skirting, plus panels or tiles up to lower_height.
func _lower(wall: int, from: float, to: float) -> void:
	_strip(wall, from, to, 0.0, 0.13, 0.026, 0.006)
	_strip(wall, from, to, 0.13, 0.15, 0.018, 0.006)
	if lower_wall == LowerWall.PLAIN:
		return
	var top := lower_height
	if lower_wall == LowerWall.TILES:
		var tiles := _block(wall, from, to, 0.13, top - 0.02, 0.0, 0.012)
		kit.box(tile_material, tiles.size, tiles.get_center(), Color.WHITE, 0.0)
		_strip(wall, from, to, top - 0.03, top + 0.01, 0.028, 0.012)
		return
	_strip(wall, from, to, 0.0, top, 0.012, 0.0)
	_strip(wall, from, to, top - 0.02, top + 0.02, 0.045, 0.012)
	_strip(wall, from, to, top - 0.06, top - 0.02, 0.025, 0.006)
	var count := maxi(1, roundi((to - from) / 0.72))
	var step := (to - from) / count
	if step < 0.3:
		return
	for i in count:
		var a := from + step * i + 0.08
		var b := from + step * (i + 1) - 0.08
		for y: float in [0.23, top - 0.12]:
			_strip(wall, a, b, y - 0.013, y + 0.013, 0.03, 0.008)
		for x: float in [a, b - 0.026]:
			_strip(wall, x, x + 0.026, 0.23, top - 0.12, 0.03, 0.008)


## Lining, moulding and threshold of an open doorway.
func _doorway(wall: int, middle: float, width: float) -> void:
	var a := middle - width / 2
	var b := middle + width / 2
	for side: Array in [[a - 0.09, a], [b, b + 0.09]]:
		_strip(wall, side[0], side[1], 0.0, DOOR_HEIGHT, 0.045, 0.012)
	_strip(wall, a - 0.11, b + 0.11, DOOR_HEIGHT, DOOR_HEIGHT + 0.11, 0.055, 0.014)
	for part: Array in [[a, a + 0.015, 0.0, DOOR_HEIGHT], [b - 0.015, b, 0.0, DOOR_HEIGHT],
			[a, b, DOOR_HEIGHT - 0.015, DOOR_HEIGHT], [a, b, 0.0, 0.006]]:
		var box := _block(wall, part[0], part[1], part[2], part[3], 0.0, -THICK)
		if part[3] == 0.006:
			kit.box("wood", box.size, box.get_center(), Color("6b4128"), 0.0)
		else:
			kit.box("paint", box.size, box.get_center(), trim_color, 0.0)


func _wall_part(wall: int, from: float, to: float, y0: float, y1: float) -> void:
	if to - from < 0.001 or y1 - y0 < 0.001:
		return
	var box := _block(wall, from, to, y0, y1, 0.0, -THICK)
	_slab(wall_material, box.size, box.get_center(), Color.WHITE)


func _strip(wall: int, from: float, to: float, y0: float, y1: float, depth: float, radius: float) -> void:
	var box := _block(wall, from, to, y0, y1, 0.0, depth)
	kit.box("paint", box.size, box.get_center(), trim_color, radius)


## Box on a wall: along it, up it, and in front (+) or behind (-) its surface.
func _block(wall: int, from: float, to: float, y0: float, y1: float, near: float, far: float) -> AABB:
	var a := _point(wall, from, y0, near)
	return AABB(a, Vector3.ZERO).expand(_point(wall, to, y1, far))


func _point(wall: int, along: float, y: float, out: float) -> Vector3:
	match wall:
		0: return Vector3(along, y, -size.y / 2 + out)
		1: return Vector3(size.x / 2 - out, y, along)
		2: return Vector3(along, y, size.y / 2 - out)
	return Vector3(-size.x / 2 + out, y, along)


func _length(wall: int) -> float:
	return size.x if wall % 2 == 0 else size.y


func _slab(mat: String, box_size: Vector3, pos: Vector3, color: Color) -> void:
	kit.box(mat, box_size, pos, color, 0.0)
	_solid(box_size, pos)


func _solid(box_size: Vector3, pos: Vector3) -> CollisionShape3D:
	var shape := BoxShape3D.new()
	shape.size = box_size
	var node := CollisionShape3D.new()
	node.shape = shape
	node.position = pos
	add_child(node, false, Node.INTERNAL_MODE_BACK)
	return node
