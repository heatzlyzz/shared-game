class_name HouseShape
extends RefCounted
## The outline of one story of a house, worked out from the rooms in HousePlan. Used by the walls, the roof and the garden.

## Gaps between rooms that are smaller than this are filled up.
const GAP := 0.55

## Walls around the rooms, clockwise seen from above. Each has "from", "to", "out" and whether its ends are outer corners.
var walls: Array[Dictionary] = []
## Rectangle around everything.
var bounds := Rect2()

var _xs := PackedFloat32Array()
var _zs := PackedFloat32Array()
var _full := {}


func _init(house: String, story := 0) -> void:
	var rooms: Array[Rect2] = []
	for room: Array in HousePlan.of(house)["rooms"].values():
		if room[1] == story:
			rooms.append(room[0].grow(HousePlan.WALL))
	if story < 0 or rooms.is_empty():
		return
	bounds = HousePlan.bounds(house, story)
	_xs = _lines(rooms, 0)
	_zs = _lines(rooms, 1)
	for i in _xs.size() - 1:
		for k in _zs.size() - 1:
			var middle := Vector2(_xs[i] + _xs[i + 1], _zs[k] + _zs[k + 1]) / 2.0
			if rooms.any(func(room): return room.has_point(middle)):
				_full[Vector2i(i, k)] = true
	_fill()
	_trace()


func has(at: Vector2, margin := 0.0) -> bool:
	for cell: Vector2i in _full:
		if _rect(cell, cell).grow(margin).has_point(at):
			return true
	return false


## Cuts the outline into a few rectangles, the largest first. Slivers are left out.
func pieces() -> Array[Rect2]:
	var left := _full.duplicate()
	var found: Array[Rect2] = []
	while not left.is_empty() and found.size() < 8:
		var best := Rect2()
		var cells := [Vector2i.ZERO, Vector2i.ZERO]
		for a: Vector2i in left:
			for i in range(a.x, _xs.size() - 1):
				for k in range(a.y, _zs.size() - 1):
					var rect := _rect(a, Vector2i(i, k))
					if rect.get_area() > best.get_area() and _is_full(left, a, Vector2i(i, k)):
						best = rect
						cells = [a, Vector2i(i, k)]
		if best.get_area() < 1.0:
			break
		for i in range(cells[0].x, cells[1].x + 1):
			for k in range(cells[0].y, cells[1].y + 1):
				left.erase(Vector2i(i, k))
		if minf(best.size.x, best.size.y) > 0.95:
			found.append(best)
	return found


func area() -> float:
	var sum := 0.0
	for cell: Vector2i in _full:
		sum += _rect(cell, cell).get_area()
	return sum


static func _lines(rooms: Array[Rect2], axis: int) -> PackedFloat32Array:
	var all := PackedFloat32Array()
	for room in rooms:
		all.append(room.position[axis])
		all.append(room.end[axis])
	all.sort()
	var kept := PackedFloat32Array([all[0]])
	for line in all:
		if line - kept[-1] > 0.02:
			kept.append(line)
	return kept


func _rect(a: Vector2i, b: Vector2i) -> Rect2:
	var from := Vector2(_xs[a.x], _zs[a.y])
	return Rect2(from, Vector2(_xs[b.x + 1], _zs[b.y + 1]) - from)


func _is_full(cells: Dictionary, a: Vector2i, b: Vector2i) -> bool:
	for i in range(a.x, b.x + 1):
		for k in range(a.y, b.y + 1):
			if not cells.has(Vector2i(i, k)):
				return false
	return true


## Closes thin gaps between rooms, and everything that cannot be reached from outside.
func _fill() -> void:
	for i in _xs.size() - 1:
		for k in _zs.size() - 1:
			var cell := Vector2i(i, k)
			var size := _rect(cell, cell).size
			if not _full.has(cell) and (size.x < GAP and _full.has(cell + Vector2i.LEFT) and _full.has(cell + Vector2i.RIGHT) or size.y < GAP and _full.has(cell + Vector2i.UP) and _full.has(cell + Vector2i.DOWN)):
				_full[cell] = true
	var outside := {}
	var next: Array[Vector2i] = [Vector2i(-1, -1)]
	while not next.is_empty():
		var cell: Vector2i = next.pop_back()
		if outside.has(cell) or _full.has(cell) or cell.x < -1 or cell.y < -1 or cell.x > _xs.size() - 1 or cell.y > _zs.size() - 1:
			continue
		outside[cell] = true
		for way: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			next.append(cell + way)
	for i in _xs.size() - 1:
		for k in _zs.size() - 1:
			if not outside.has(Vector2i(i, k)):
				_full[Vector2i(i, k)] = true


## Walks along the edges of the full cells.
func _trace() -> void:
	var edges := {} # start corner -> end corner
	for cell: Vector2i in _full:
		var a := cell
		var b := cell + Vector2i.ONE
		for side: Array in [[Vector2i.LEFT, Vector2i(a.x, b.y), a], [Vector2i.UP, a, Vector2i(b.x, a.y)], [Vector2i.RIGHT, Vector2i(b.x, a.y), b], [Vector2i.DOWN, b, Vector2i(a.x, b.y)]]:
			if not _full.has(cell + side[0]):
				edges.get_or_add(side[1], []).append(side[2])
	while not edges.is_empty():
		var corners: Array[Vector2i] = [edges.keys()[0]]
		while edges.has(corners[-1]):
			var ends: Array = edges[corners[-1]]
			var to: Vector2i = ends.pop_back()
			if ends.is_empty():
				edges.erase(corners[-1])
			corners.append(to)
		corners.pop_back()
		var turns: Array[Vector2] = []
		for i in corners.size():
			var way := corners[(i + 1) % corners.size()] - corners[i]
			var before := corners[i] - corners[i - 1]
			if way.x * before.y - way.y * before.x != 0:
				turns.append(Vector2(_xs[corners[i].x], _zs[corners[i].y]))
		for i in turns.size():
			var from := turns[i]
			var to := turns[(i + 1) % turns.size()]
			var along := (to - from).normalized()
			var before := (from - turns[i - 1]).normalized()
			var after := (turns[(i + 2) % turns.size()] - to).normalized()
			walls.append({"from": from, "to": to, "out": Vector2(along.y, -along.x), "is_start_outer": before.cross(along) > 0.0, "is_end_outer": along.cross(after) > 0.0})


## The part of this story that has nothing on top of it.
func below(above: HouseShape) -> HouseShape:
	var open := HouseShape.new("", -1)
	var all: Array[Rect2] = pieces() + above.pieces()
	open._xs = _lines(all, 0)
	open._zs = _lines(all, 1)
	for i in open._xs.size() - 1:
		for k in open._zs.size() - 1:
			var middle := Vector2(open._xs[i] + open._xs[i + 1], open._zs[k] + open._zs[k + 1]) / 2.0
			if has(middle) and not above.has(middle):
				open._full[Vector2i(i, k)] = true
	if not open._full.is_empty():
		open._trace()
	return open
