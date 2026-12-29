extends SceneTree
## Looks for mistakes in the finished houses, without opening a window. Run from the project folder:
##   godot --headless --path . --script res://art/rooms/house_check.gd [-- house ... | aim]
## Every visible triangle becomes a wall for rays, so it sees what the player sees. It reports
## - photo cameras: a place for an item out of sight, something closer than CLOSE to the lens, or one thing
##   nearby (a chimney, a wall, a door) that fills more than MOST of a photo;
## - surfaces that flicker (two in one plane), holes in walls and ceilings, floating furniture;
## - boxes to bump into where nothing is seen.
## "house/Room" does only that room. With "aim" it looks for the best corner for each camera and writes art/rooms/cameras.json, which houses.py uses.

const SEEN := 1 << 19
const CLOSE := 0.6
const FOV := 68.0
const NEARBY := 1.7
const MOST := 0.12
## How much worse a camera may be in other ways when nothing stands in front of it.
const LESS := 34.0
const ASPECT := 16.0 / 9.0
const FILE := "res://art/rooms/cameras.json"

var space: PhysicsDirectSpaceState3D
var wrong := 0


func _init() -> void:
	_run()


func _run() -> void:
	await process_frame
	var wanted := Array(OS.get_cmdline_user_args())
	var is_aiming := wanted.has("aim")
	wanted.erase("aim")
	var found: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FILE)) if FileAccess.file_exists(FILE) else {}
	for id: String in load("res://shared/houses.gd").ALL:
		var only := wanted.filter(func(text): return text.begins_with(id + "/")).map(func(text): return text.get_slice("/", 1))
		if not wanted.is_empty() and not id in wanted and only.is_empty():
			continue
		var before := wrong
		var house: Node3D = load("res://shared/houses.gd").build(id)
		root.add_child(house)
		await process_frame
		for mesh: MeshInstance3D in house.find_children("*", "MeshInstance3D", true, false):
			_make_solid(mesh)
		for mesh: MeshInstance3D in _inner_meshes(house):
			_make_solid(mesh)
		await physics_frame
		await physics_frame
		space = house.get_world_3d().direct_space_state
		for room: Node3D in house.get_node("Rooms").get_children():
			if not only.is_empty() and not str(room.name) in only:
				continue
			if is_aiming:
				# places that were left out before stay on the list, because houses.py makes them again
				var known: Dictionary = found.get_or_add(id, {})
				var view := _aim(room, load("res://shared/house_plan.gd").of(id)["stairs"].map(func(one): return one["rect"]))
				for place: String in known.get(str(room.name), {}).get("hidden", []):
					if view.has("hidden") and not place in view["hidden"]:
						view["hidden"].append(place)
				known[str(room.name)] = view
			else:
				_check_camera(id, room)
				_check_gaps(id, room)
				_check_furniture(id, room)
		if not is_aiming and only.is_empty():
			_check_flicker(id, house)
		print("%s: %s" % [id, "aimed" if is_aiming else "%d to look at" % (wrong - before)])
		house.free()
		await process_frame
		if is_aiming:
			FileAccess.open(FILE, FileAccess.WRITE).store_string(JSON.stringify(found, "\t") + "\n")
	quit(1 if wrong else 0)


## Meshes that scripts made, which find_children skips because they are internal or have no owner.
func _inner_meshes(node: Node) -> Array:
	var all := []
	for child in node.get_children(true):
		if child is MeshInstance3D and not child.has_meta("solid"):
			all.append(child)
		all.append_array(_inner_meshes(child))
	return all


func _make_solid(mesh: MeshInstance3D) -> void:
	if mesh.has_meta("solid") or mesh.mesh == null or not mesh.is_visible_in_tree():
		return
	mesh.set_meta("solid", true)
	var shape := ConcavePolygonShape3D.new()
	shape.backface_collision = true
	var faces := mesh.mesh.get_faces()
	if faces.is_empty():
		return
	for i in faces.size():
		faces[i] = mesh.global_transform * faces[i]
	shape.set_faces(faces)
	var body := StaticBody3D.new()
	body.collision_layer = SEEN
	body.collision_mask = 0
	body.set_meta("mesh", mesh)
	var node := CollisionShape3D.new()
	node.shape = shape
	body.add_child(node)
	body.top_level = true
	mesh.add_child(body)


func _hit(from: Vector3, to: Vector3) -> Dictionary:
	return space.intersect_ray(PhysicsRayQueryParameters3D.create(from, to, SEEN))


func _say(house: String, room: Node, text: String) -> void:
	wrong += 1
	print("  %s %s: %s" % [house, room.name if room else &"", text])


static func _who(hit: Dictionary) -> String:
	var node: Node = hit["collider"].get_meta("mesh")
	while node.get_parent() and not str(node.get_parent().name) in ["Furniture", "Decor", "Rooms"] and node.name != &"Shell":
		node = node.get_parent()
	return str(node.name)


# --- cameras ---

## The nine points of an item standing here that should be in sight, from 0 to 1.
func _seen(from: Vector3, spot: Vector3) -> float:
	var side := (spot - from).cross(Vector3.UP).normalized() * 0.07
	var sum := 0.0
	for high: float in [0.05, 0.13, 0.22]:
		for wide: float in [-1.0, 0.0, 1.0]:
			var at := spot + Vector3.UP * high + side * wide
			sum += 1.0 if _hit(from, at).is_empty() else 0.0
	return sum / 9.0


func _frame(way: Vector3) -> Basis:
	return Basis.looking_at(way)


func _is_framed(view: Basis, way: Vector3, slack := 0.94) -> bool:
	var at := way * view
	var high := tan(deg_to_rad(FOV / 2.0)) * slack
	return at.z < 0.0 and absf(at.y / at.z) < high and absf(at.x / at.z) < high * ASPECT


## [nearest thing in the picture, its name, how much of the picture is closer than 1.3, average depth]
func _view(from: Vector3, view: Basis, columns := 17, rows := 11) -> Array:
	var high := tan(deg_to_rad(FOV / 2.0))
	var nearest := [99.0, "", 0.0, 0.0]
	for i in columns:
		for k in rows:
			var way := (view * Vector3((2.0 * i / (columns - 1) - 1.0) * high * ASPECT, (2.0 * k / (rows - 1) - 1.0) * high, -1.0)).normalized()
			var hit := _hit(from, from + way * 14.0)
			var far := 14.0 if hit.is_empty() else from.distance_to(hit["position"])
			if hit and far < nearest[0]:
				nearest[0] = far
				nearest[1] = _who(hit)
			nearest[2] += 1.0 / columns / rows if far < 1.3 else 0.0
			nearest[3] += minf(far, 7.0) / columns / rows
	return nearest


func _check_camera(id: String, room: Node3D) -> void:
	var from: Vector3 = room.get_node("PhotoCamera").global_position
	var view := _frame(room.get_node("PhotoTarget").global_position - from)
	var near := _view(from, view, 33, 19)
	if near[0] < CLOSE:
		_say(id, room, "%s is %.2f in front of the photo camera" % [near[1], near[0]])
	var full := _most_covered(from, room.get_node("PhotoTarget").global_position, room.get_node("Spots").get_children())
	if full[0] > MOST:
		_say(id, room, "%s fills %d%% of a photo" % [full[1], roundi(full[0] * 100.0)])
	for spot: Node3D in room.get_node("Spots").get_children():
		if not _is_framed(view, spot.global_position + Vector3.UP * 0.1 - from, 1.0):
			_say(id, room, "%s is outside the picture" % spot.name)
		elif _seen(from, spot.global_position) < 0.5:
			var hit := _hit(from, spot.global_position + Vector3.UP * 0.13)
			_say(id, room, "%s is hidden behind %s" % [spot.name, _who(hit) if hit else "something"])


## The job turns the camera to whatever lies in the room that night and zooms in, see Job._aim_photo.
## Returns the direction and the angle of view.
static func _photo(from: Vector3, target: Vector3, homes: Array) -> Array:
	var view := Transform3D(Basis.looking_at(target - from), from)
	var box := AABB()
	for i in homes.size():
		var at: Vector3 = view.affine_inverse() * (homes[i] + Vector3.UP * 0.15)
		var flat := Vector3(at.x / -at.z, at.y / -at.z, 0.0)
		box = AABB(flat, Vector3.ZERO) if i == 0 else box.expand(flat)
	var middle := box.get_center()
	var half := maxf(box.size.y / 2.0, box.size.x / 2.0 / ASPECT) * 1.3 + 0.16
	return [Basis.looking_at(view.basis * Vector3(middle.x, middle.y, -1.0)), clampf(rad_to_deg(atan(half)) * 2.0, 34.0, FOV)]


## Many possible photos of this room: the most that one thing nearby fills of any of them, and its name.
func _most_covered(from: Vector3, target: Vector3, spots: Array, photos := 24) -> Array:
	var worst := [0.0, "", null]
	var random := RandomNumberGenerator.new()
	random.seed = 5
	var homes := spots.map(func(spot): return spot.global_position)
	for n in photos:
		var some := homes.duplicate()
		if n > 0:
			for i in homes.size() - mini(homes.size(), random.randi_range(2, 5)):
				some.remove_at(random.randi() % some.size())
		if some.is_empty():
			continue
		var photo := _photo(from, target, some)
		var high := tan(deg_to_rad(photo[1] / 2.0))
		var parts := {}
		for i in 25:
			for k in 15:
				var way: Vector3 = (photo[0] * Vector3((i / 12.0 - 1.0) * high * ASPECT, (k / 7.0 - 1.0) * high, -1.0)).normalized()
				var hit := _hit(from, from + way * NEARBY)
				if hit:
					var who := _who(hit)
					# the walls of a room are one thing each
					if who == "Shell":
						who = "a wall" if absf(hit["normal"].y) < 0.5 else "the ceiling"
					parts[who] = parts.get(who, 0.0) + 1.0 / 375.0
		for who: String in parts:
			if parts[who] > worst[0]:
				worst = [parts[who], who, some]
	return worst


func _nice(near: Array) -> float:
	return minf(near[0], 1.4) * 4.0 + near[3] * 1.5 - near[2] * 60.0


## Directions and how far one can see that way.
func _look_around(from: Vector3) -> Array:
	var all := []
	for i in 700:
		var y := 1.0 - 2.0 * (i + 0.5) / 700.0
		if y > 0.45:
			continue
		var way := Vector3(cos(i * 2.39996) * sqrt(1.0 - y * y), y, sin(i * 2.39996) * sqrt(1.0 - y * y))
		var hit := _hit(from, from + way * 14.0)
		all.append([way, 14.0 if hit.is_empty() else from.distance_to(hit["position"])])
	return all


func _glance(around: Array, view: Basis) -> Array:
	var sum := [99.0, "", 0.0, 0.0]
	var count := 0
	for look: Array in around:
		if _is_framed(view, look[0], 1.0):
			count += 1
			sum[0] = minf(sum[0], look[1])
			sum[2] += 1.0 if look[1] < 1.3 else 0.0
			sum[3] += minf(look[1], 7.0)
	sum[2] /= count
	sum[3] /= count
	return sum


func _aim(room: Node3D, stairs: Array) -> Dictionary:
	var size: Vector2 = room.get_node("Shell").size
	var spots := room.get_node("Spots").get_children()
	var best := {"score": -INF}
	var good := []
	var steps_x := ceili(size.x / 0.45)
	var steps_z := ceili(size.y / 0.45)
	# close to the walls, or a step away from them where a wall would be in the way
	for place: Vector2 in [Vector2(2.5, 0.24), Vector2(2.25, 0.24), Vector2(2.45, 0.75)]:
		var high := place.x
		for i in steps_x + 1:
			for k in steps_z + 1:
				# only along the walls
				if i > 0 and i < steps_x and k > 0 and k < steps_z:
					continue
				var from := room.global_position + Vector3(lerpf(-size.x / 2.0 + place.y, size.x / 2.0 - place.y, float(i) / steps_x), high, lerpf(-size.y / 2.0 + place.y, size.y / 2.0 - place.y, float(k) / steps_z))
				# not from behind the railing of the stairs
				if stairs.any(func(rect): return rect.grow(0.35).has_point(Vector2(from.x, from.z))):
					continue
				# free air around the lens
				if range(12).any(func(n): return not _hit(from, from + Vector3.RIGHT.rotated(Vector3.UP, n * TAU / 12.0) * 0.18).is_empty()):
					continue
				var ways := []
				for spot: Node3D in spots:
					if _seen(from, spot.global_position) >= 0.6:
						ways.append([str(spot.name), spot.global_position + Vector3.UP * 0.1 - from])
				if ways.size() * 10.0 + 14.0 < best["score"] - LESS:
					continue
				var around := _look_around(from)
				var inward := atan2(-(room.global_position.x - from.x), -(room.global_position.z - from.z))
				for turn: float in [-0.7, -0.5, -0.3, -0.15, 0.0, 0.15, 0.3, 0.5, 0.7]:
					for tilt: float in [-0.3, -0.42, -0.55]:
						var view := Basis.from_euler(Vector3(tilt, inward + turn, 0.0))
						var framed := ways.filter(func(way): return _is_framed(view, way[1]))
						if framed.size() * 10.0 + 14.0 < best["score"] - LESS:
							continue
						# a rough look first, a sharp one for the best
						var near := _glance(around, view)
						if near[0] < CLOSE + 0.02 or framed.size() * 10.0 + _nice(near) + 0.5 < best["score"] - LESS:
							continue
						near = _view(from, view, 33, 19)
						if near[0] < CLOSE + 0.02:
							continue
						var score: float = framed.size() * 10.0 + _nice(near)
						good.append({"score": score, "at": from - room.global_position, "way": -view.z, "seen": framed.map(func(way): return way[0])})
						if score > best["score"]:
							best = good[-1]
	if not best.has("at"):
		_say("", room, "no place for a camera")
		return {}
	# Of the best, the one with the least in front of it.
	good.sort_custom(func(a, b): return a["score"] > b["score"])
	var top := -INF
	for one: Dictionary in good:
		if one["score"] < top:
			break
		var places := spots.filter(func(spot): return str(spot.name) in one["seen"])
		if places.size() < mini(3, spots.size()):
			continue
		var from: Vector3 = one["at"] + room.global_position
		var full: float = _most_covered(from, from + one["way"] * 3.0, places)[0]
		var score: float = one["score"] - maxf(0.0, full - 0.07) * 220.0 - (40.0 if full > MOST - 0.005 else 0.0)
		if score > top:
			top = score
			best = one
	# The target lies in the room, because the map and the truck use it as the middle of the room.
	var far := 6.0
	var at: Vector3 = best["at"]
	var way: Vector3 = best["way"]
	while far > 0.8 and (absf(at.x + way.x * far) > size.x * 0.42 or absf(at.z + way.z * far) > size.y * 0.42 or at.y + way.y * far < 0.3):
		far -= 0.05
	var target := at + way * far
	var lost := spots.filter(func(spot): return not str(spot.name) in best["seen"]).map(func(spot): return str(spot.name))
	print("  %s sees %d of %d%s" % [room.name, best["seen"].size(), spots.size(), "" if lost.is_empty() else ", not " + ", ".join(lost)])
	return {"camera": [snappedf(at.x, 0.001), snappedf(at.y, 0.001), snappedf(at.z, 0.001)], "target": [snappedf(target.x, 0.001), snappedf(target.y, 0.001), snappedf(target.z, 0.001)], "hidden": lost}


# --- the room ---

## Rays to all sides must end at something, except through windows and the front door.
func _check_gaps(id: String, room: Node3D) -> void:
	var size: Vector2 = room.get_node("Shell").size
	var bad := {}
	for spot: Vector2 in [Vector2.ZERO, Vector2(-0.4, -0.4), Vector2(0.4, -0.4), Vector2(0.4, 0.4), Vector2(-0.4, 0.4)]:
		var from := room.global_position + Vector3(spot.x * size.x, 1.9, spot.y * size.y)
		for i in 900:
			var y := 1.0 - 2.0 * (i + 0.5) / 900.0
			var way := Vector3(cos(i * 2.39996) * sqrt(1.0 - y * y), y, sin(i * 2.39996) * sqrt(1.0 - y * y))
			if _hit(from, from + way * 40.0).is_empty():
				# where does it leave the house? Doors and windows are holes in the wall between these heights.
				var out := _leave(from, way, room)
				if out != "":
					bad[out] = bad.get(out, 0) + 1
	for text: String in bad:
		if bad[text] > 1:
			_say(id, room, "see-through at %s (%d rays)" % [text, bad[text]])


func _leave(from: Vector3, way: Vector3, room: Node3D) -> String:
	var shell: Node3D = room.get_node("Shell")
	var size: Vector2 = shell.size
	var start := from - room.global_position
	var far := INF
	var wall := -1
	for axis: Array in [[way.z, -size.y / 2.0, start.z, 0], [way.x, size.x / 2.0, start.x, 1], [way.z, size.y / 2.0, start.z, 2], [way.x, -size.x / 2.0, start.x, 3], [way.y, shell.height, start.y, 4], [way.y, 0.0, start.y, 5]]:
		var t: float = (axis[1] - axis[2]) / axis[0] if absf(axis[0]) > 0.0001 else INF
		if t > 0.001 and t < far:
			far = t
			wall = axis[3]
	var at := start + way * far
	if wall > 3:
		for hole: Rect2 in shell.ceiling_holes if wall == 4 else shell.holes:
			if hole.grow(0.05).has_point(Vector2(at.x, at.z)):
				return ""
		return "%s %.1f, %.1f" % [["ceiling", "floor"][wall - 4], at.x, at.z]
	var along := at.x if wall % 2 == 0 else at.z
	for opening: Vector3 in shell.doorways + shell.windows:
		if int(opening.x) == wall and absf(along - opening.y) < opening.z / 2.0 + 0.05:
			return ""
	return "wall %s %.1f, height %.1f" % ["NESW"[wall], along, at.y]


## Furniture stands on the floor or on other furniture, and is as big as it looks.
func _check_furniture(id: String, room: Node3D) -> void:
	for thing: Node3D in room.get_node("Furniture").get_children():
		var looks := AABB()
		for mesh: MeshInstance3D in _all_meshes(thing):
			var box := mesh.global_transform * mesh.get_aabb()
			looks = box if looks.size == Vector3.ZERO else looks.merge(box)
		if looks.size == Vector3.ZERO:
			continue
		var low := looks.position.y - room.global_position.y
		if low < -0.3 and not thing.name.begins_with("Stairs") and not thing.name.begins_with("Balustrade"):
			_say(id, room, "%s sinks %.2f into the floor" % [thing.name, -low])
		if low > 0.03:
			var middle := looks.get_center()
			var is_held := false
			for corner: Vector2 in [Vector2.ZERO, Vector2(0.4, 0.4), Vector2(-0.4, 0.4), Vector2(0.4, -0.4), Vector2(-0.4, -0.4)]:
				var from := Vector3(middle.x + corner.x * looks.size.x, looks.position.y + 0.005, middle.z + corner.y * looks.size.z)
				is_held = is_held or not _hit(from, from + Vector3.DOWN * 0.05).is_empty()
			var size: Vector2 = room.get_node("Shell").size
			var there := middle - room.global_position
			var gap := minf(size.x / 2.0 - absf(there.x) - looks.size.x / 2.0, size.y / 2.0 - absf(there.z) - looks.size.z / 2.0)
			if not is_held and gap > 0.04:
				_say(id, room, "%s floats %.2f above the floor" % [thing.name, low])
		for shape: CollisionShape3D in thing.find_children("*", "CollisionShape3D", true, false):
			if shape.shape is BoxShape3D:
				var box: AABB = shape.global_transform * AABB(-shape.shape.size / 2.0, shape.shape.size)
				var over := 0.0
				for axis in 3:
					over = maxf(over, maxf(looks.position[axis] - box.position[axis], box.end[axis] - looks.end[axis]))
				if over > 0.12:
					_say(id, room, "%s bumps %.2f outside what you see" % [thing.name, over])
	for thing: Node3D in room.get_node("Decor").get_children():
		for mesh: MeshInstance3D in _all_meshes(thing):
			var box := mesh.global_transform * mesh.get_aabb()
			box.position -= room.global_position
			var size: Vector2 = room.get_node("Shell").size
			if maxf(absf(box.get_center().x) - size.x / 2.0, absf(box.get_center().z) - size.y / 2.0) > 0.15:
				_say(id, room, "%s hangs outside the room" % thing.name)


func _all_meshes(node: Node) -> Array:
	var all := []
	for child in node.get_children(true):
		if child is MeshInstance3D and child.mesh:
			all.append(child)
		all.append_array(_all_meshes(child))
	return all


## Two flat pieces that face the same way in the same plane, in view.
func _check_flicker(id: String, house: Node3D) -> void:
	var planes := {} # axis, side and place -> [Rect2, name, color]
	for mesh: MeshInstance3D in _all_meshes(house):
		if not mesh.is_visible_in_tree():
			continue
		for surface in mesh.mesh.get_surface_count():
			var arrays: Array = mesh.mesh.surface_get_arrays(surface)
			var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var colors: Variant = arrays[Mesh.ARRAY_COLOR]
			var index: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] else PackedInt32Array(range(verts.size()))
			var material := mesh.get_active_material(surface)
			var look := str(material.get_instance_id() if material else 0)
			var place := mesh.global_transform
			for t in range(0, index.size() - 2, 3):
				var a := place * verts[index[t]]
				var b := place * verts[index[t + 1]]
				var c := place * verts[index[t + 2]]
				var normal := (c - a).cross(b - a)
				if normal.length() < 0.012: # small triangles do not matter
					continue
				normal = normal.normalized()
				var axis := normal.abs().max_axis_index()
				if absf(normal[axis]) < 0.9999:
					continue
				var u := (axis + 1) % 3
				var v := (axis + 2) % 3
				var rect := Rect2(a[u], a[v], 0, 0).expand(Vector2(b[u], b[v])).expand(Vector2(c[u], c[v]))
				var key := "%d%d%d" % [axis, signf(normal[axis]), roundi(a[axis] * 1000.0)]
				planes.get_or_add(key, {}).get_or_add("%s %.2f %.2f %.2f %.2f %.2f" % [mesh.get_instance_id(), rect.position.x, rect.position.y, rect.size.x, rect.size.y, a[u] + b[u] + c[u]], [rect, mesh, look + (str(colors[index[t]]) if colors else ""), a, axis, normal, PackedVector2Array([Vector2(a[u], a[v]), Vector2(b[u], b[v]), Vector2(c[u], c[v])])])
	var told := {}
	for key: String in planes:
		var list: Array = planes[key].values()
		for i in list.size():
			for k in range(i + 1, list.size()):
				if list[i][2] == list[k][2]:
					continue
				var both: Rect2 = list[i][0].intersection(list[k][0])
				if both.get_area() < 0.004 or minf(both.size.x, both.size.y) < 0.012:
					continue
				# the rectangles of turned furniture overlap although the triangles do not
				both = Rect2()
				for part in Geometry2D.intersect_polygons(list[i][6], list[k][6]):
					var around := Rect2(part[0], Vector2.ZERO)
					for point in part:
						around = around.expand(point)
					if around.get_area() > both.get_area():
						both = around
				if both.get_area() < 0.003 or minf(both.size.x, both.size.y) < 0.012:
					continue
				var axis: int = list[i][4]
				var at := Vector3.ZERO
				at[axis] = list[i][3][axis]
				at[(axis + 1) % 3] = both.get_center().x
				at[(axis + 2) % 3] = both.get_center().y
				var out: Vector3 = list[i][5]
				if not _hit(at + out * 0.004, at + out * 0.25).is_empty() or not _is_inside(house, at + out * 0.004):
					continue # covered
				var names := [_named(list[i][1]), _named(list[k][1])]
				names.sort()
				var text := "%s and %s flicker" % names
				if not told.has(text):
					told[text] = true
					_say(id, null, "%s at %s, %.2f x %.2f" % [text, at.snappedf(0.01), both.size.x, both.size.y])


func _is_inside(house: Node3D, at: Vector3) -> bool:
	return house.get_node("Rooms").get_children().any(func(room):
		var size: Vector2 = room.get_node("Shell").size
		var there: Vector3 = at - room.global_position
		return absf(there.x) < size.x / 2.0 and absf(there.z) < size.y / 2.0 and there.y > 0.002 and there.y < room.get_node("Shell").height - 0.002)


func _named(node: Node) -> String:
	var names := []
	while node and node.name != &"Rooms":
		if not str(node.name) in ["Furniture", "Decor", "Model"] and not str(node.name).begins_with("@"):
			names.push_front(str(node.name))
		node = node.get_parent()
	return "/".join(names.slice(0, 3))
