extends SceneTree
## Finds places for pianos and couches in every house and writes shared/big_spots.gd. Run it after rooms have changed:
## godot --headless --path . --script res://art/rooms/big_spots.gd

const Shell := preload("res://world/lib/room_shell.gd")
const SIZE := Vector3(1.52, 1.08, 0.66)
const STEP := 0.15
const MOST := 3

var _house: Node3D
var _space: PhysicsDirectSpaceState3D


func _init() -> void:
	_run()


func _run() -> void:
	await process_frame
	var text := ""
	var all: GDScript = load("res://shared/houses.gd") # it needs the autoloads, which are not there yet when this script loads
	for id: String in all.open():
		_house = all.build(id)
		root.add_child(_house)
		for i in 4:
			await physics_frame
		_space = _house.get_world_3d().direct_space_state
		text += '\t"%s": {\n' % id
		var plan: Dictionary = HousePlan.of(id)["rooms"]
		for room: Node3D in _house.get_node("Rooms").get_children():
			# A piano in the bathroom is a mistake, not a home.
			if room.name == "Bathroom" or plan[String(room.name)][1] != 0 or room.get_node("Spots").get_child_count() < 3:
				continue
			var spots := _spots(room, id)
			print(id, " ", room.name, " ", spots.size())
			if not spots.is_empty():
				text += '\t\t"%s": [%s],\n' % [room.name, ", ".join(spots.map(func(spot): return "[%.2f, %.2f, %.4f]" % spot))]
		text += "\t},\n"
		_house.free()
		await physics_frame
	var file := FileAccess.get_file_as_string("res://shared/big_spots.gd")
	var start := file.find("const ALL := {\n") + "const ALL := {\n".length()
	var end := file.find("\n}\n", start - 1) + 1
	var out := FileAccess.open("res://shared/big_spots.gd", FileAccess.WRITE)
	out.store_string(file.substr(0, start) + text + file.substr(end))
	quit()


func _spots(room: Node3D, id: String) -> Array:
	var shell: Node3D = room.find_children("*", "Node3D", true, false).filter(func(node): return node is Shell)[0]
	var size: Vector2 = shell.size
	var middle := room.global_position
	var doors: Array = shell.doorways.map(func(door: Vector3): return [shell.to_global(shell._point(int(door.x), door.y, 0.0, 0.35)), door.z])
	var people := _reachable(room, size, doors, 0.31)
	var wide := _reachable(room, size, doors, 0.37)
	var found := []
	for turn in 4:
		var yaw := turn * PI / 2.0
		var basis := Basis(Vector3.UP, yaw)
		var half := Vector2(SIZE.x, SIZE.z) / 2.0 if turn % 2 == 0 else Vector2(SIZE.z, SIZE.x) / 2.0
		var room_for := size / 2.0 - half - Vector2.ONE * 0.05
		if room_for.x < 0.0 or room_for.y < 0.0:
			continue
		# With its back to the wall: its front looks along +Z of the basis.
		var back := -basis.z
		var along := absf(basis.x.x) > 0.5
		var length := room_for.x if along else room_for.y
		var depth := room_for.y if along else room_for.x
		var from_wall := 0.0
		while from_wall < depth:
			var slide := -length
			while slide <= length:
				var at := middle + back * (depth - from_wall) + basis.x * slide
				var points := _judge(room, id, at, basis, people, wide, doors, from_wall)
				if points > 0.0:
					found.append([points, at, yaw])
				slide += STEP
			from_wall += 0.3
	found.sort_custom(func(a, b): return a[0] > b[0])
	var picked := []
	for one: Array in found:
		if picked.size() < MOST and picked.all(func(other): return Vector2(other[0] - one[1].x, other[1] - one[1].z).length() > 1.0):
			picked.append([one[1].x, one[1].z, one[2]])
	return picked


func _judge(room: Node3D, id: String, at: Vector3, basis: Basis, people: Dictionary, wide: Dictionary, doors: Array, from_wall: float) -> float:
	if not _is_free(at, basis, SIZE):
		return 0.0
	for stairs: Dictionary in HousePlan.of(id)["stairs"]:
		if stairs["rect"].grow(1.0).has_point(Vector2(at.x, at.z)):
			return 0.0
	for door: Array in doors:
		var way: Vector3 = basis.inverse() * (door[0] - at)
		if absf(way.x) < SIZE.x / 2.0 + 0.55 and absf(way.z) < SIZE.z / 2.0 + 0.55:
			return 0.0
	for spot: Node3D in room.get_node("Spots").get_children():
		var way := basis.inverse() * (spot.global_position - at)
		if absf(way.x) < SIZE.x / 2.0 + 0.2 and absf(way.z) < SIZE.z / 2.0 + 0.2:
			return 0.0
	var front := at + basis.z * (SIZE.z / 2.0 + 0.42)
	if not _is_in(front, people):
		return 0.0
	var ends := int(_is_in(at + basis.x * (SIZE.x / 2.0 + 0.42), people)) + int(_is_in(at - basis.x * (SIZE.x / 2.0 + 0.42), people))
	if ends == 0 or not _is_in(at + basis.z * 0.45, wide) and not _is_in(front, wide):
		return 0.0
	# The photo must show most of it.
	var camera: Vector3 = room.get_node("PhotoCamera").global_position
	var view := Transform3D(Basis.IDENTITY, camera).looking_at(room.get_node("PhotoTarget").global_position)
	var seen := 0
	for x: float in [-0.65, 0.0, 0.65]:
		for y: float in [0.35, 0.75]:
			var point := at + basis * Vector3(x, y, 0.2)
			var flat := view.affine_inverse() * point
			if flat.z > -1.3 or absf(flat.y / flat.z) > 0.6 or absf(flat.x / flat.z) > 1.05:
				continue
			var hit := _space.intersect_ray(PhysicsRayQueryParameters3D.create(camera, point))
			seen += int(hit.is_empty())
	if seen < 5:
		return 0.0
	return 10.0 + ends * 6.0 + seen * 2.0 - from_wall * 3.0 - at.distance_to(camera) * 0.4


func _is_free(at: Vector3, basis: Basis, size: Vector3) -> bool:
	var shape := BoxShape3D.new()
	shape.size = size - Vector3(0, 0.06, 0)
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.transform = Transform3D(basis, at + Vector3.UP * (size.y / 2.0 + 0.03))
	return _space.intersect_shape(query, 1).is_empty()


func _is_in(at: Vector3, cells: Dictionary) -> bool:
	return cells.has(Vector2i(roundi(at.x / STEP), roundi(at.z / STEP)))


## Every place in the room that something this wide gets to from a door.
func _reachable(room: Node3D, size: Vector2, doors: Array, radius: float) -> Dictionary:
	var shape := CylinderShape3D.new()
	shape.radius = radius
	shape.height = 1.4
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	var next: Array[Vector2i] = []
	for door: Array in doors:
		next.append(Vector2i(roundi(door[0].x / STEP), roundi(door[0].z / STEP)))
	var seen := {}
	var free := {}
	var area := Rect2(Vector2(room.global_position.x, room.global_position.z) - size / 2.0, size)
	while not next.is_empty():
		var cell: Vector2i = next.pop_back()
		if seen.has(cell) or not area.has_point(Vector2(cell) * STEP):
			continue
		seen[cell] = true
		query.transform = Transform3D(Basis.IDENTITY, Vector3(cell.x * STEP, room.global_position.y + 0.78, cell.y * STEP))
		if not _space.intersect_shape(query, 1).is_empty():
			continue
		free[cell] = true
		next.append_array([cell + Vector2i.LEFT, cell + Vector2i.RIGHT, cell + Vector2i.UP, cell + Vector2i.DOWN])
	return free
