class_name HouseModel
extends SubViewport
## The house as a small cardboard pop-up model, seen from the front like from the truck. The roof is off, the walls are
## cut low, and the upper floor stands beside the lower one. Built from the real rooms, so it is always right.

const Shell := preload("res://world/lib/room_shell.gd")
const WALL_TOP := 1.45
const GLASS := Vector2(0.75, 1.3)
const PITCH := 0.86
## How far the mouse turns the model, to each side.
const TURN := 0.42
const MOST_ZOOM := 3.6
const ROOM_SECONDS := 0.09
const POP_SECONDS := 0.4
const APART_SECONDS := 0.9
const FLOORS: Array[Color] = [Color("f2b84b"), Color("7cc7a2"), Color("ef8a72"), Color("8fb8ea"), Color("c79be0"), Color("e9d27a"), Color("f0a3bd"), Color("9fd0d6"), Color("c9b48c"), Color("a8cf7a"), Color("d99a5b")]
const BOARD := Color("d9ab74")
const EDGE := Color("8f6334")
const WINDOW := Color("5cc4ff")
const DOOR := Color("e2553f")

var job: Job
var camera := Camera3D.new()
## The two floors. Everything inside is where it is in the real house, with the floor at zero.
var stories: Array[Node3D] = []
## Room name -> {"story", "at"}: the middle of the room in the model.
var rooms := {}
## Where the way in is, on its floor, and what is special there.
var entry := Vector3.ZERO
var entry_story := 0
var is_locked := false
## With a tree house: from the truck on the lower floor to the tree beside the upper one.
var tree_from := Vector3.INF
var tree_to := Vector3.INF
## The part of the picture that the model has to fit in, from 0 to 1.
var frame := Rect2(0.02, 0.1, 0.96, 0.86)

var _pops: Array[Node3D] = []
var _age := 0.0
var _apart := 0.0
var _turn := 0.0
var _middle := Vector3.ZERO
var _far := 40.0
## How much closer the camera looks, and where it is going.
var zoom := 1.0
var _zoom_to := 1.0
## The place in the picture that stays where it is while zooming, in pixels.
var _anchor := Vector2.ZERO
var _pan := Vector3.ZERO
var _tall := 0.2
var _offset := 0.0
var _all := Rect2()
var _corners: Array[Vector3] = []
var _paints := {}


func _init(the_job: Job) -> void:
	job = the_job
	own_world_3d = true
	transparent_bg = true
	msaa_3d = Viewport.MSAA_4X
	render_target_update_mode = SubViewport.UPDATE_DISABLED


func _ready() -> void:
	var world := WorldEnvironment.new()
	world.environment = Environment.new()
	world.environment.background_mode = Environment.BG_COLOR
	world.environment.background_color = Color(0, 0, 0, 0)
	world.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	world.environment.ambient_light_color = Color("fff0dc")
	world.environment.ambient_light_energy = 0.62
	add_child(world)
	var lamp := DirectionalLight3D.new()
	lamp.rotation = Vector3(-0.95, -0.6, 0)
	lamp.light_color = Color("fff3dd")
	lamp.light_energy = 0.95
	lamp.shadow_enabled = true
	lamp.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	lamp.directional_shadow_max_distance = 140.0
	add_child(lamp)
	# Only the shadow of the model shows on the table.
	var table := MeshInstance3D.new()
	table.mesh = PlaneMesh.new()
	table.mesh.size = Vector2(120, 120)
	table.position.y = -0.32
	var shade := StandardMaterial3D.new()
	shade.shadow_to_opacity = true
	shade.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	shade.albedo_color = Color(0.08, 0.02, 0.0, 0.7)
	table.material_override = shade
	add_child(table)
	camera.fov = 22.0
	camera.far = 200.0
	add_child(camera)
	for story in HousePlan.stories(job.house_id):
		stories.append(Node3D.new())
		add_child(stories[story])
	for room: Node3D in job.house.get_node("Rooms").get_children():
		_add_room(room)
	_add_ways_in()
	_frame_it()
	_place()


## Folds the model flat, to pop up again.
func restart() -> void:
	_age = 0.0
	_place()


## Everything stands where it belongs at once.
func finish() -> void:
	_age = 100.0
	_place()


func is_done() -> bool:
	return _age > _pops.size() * ROOM_SECONDS + POP_SECONDS + APART_SECONDS * (stories.size() - 1)


## "way" is where the mouse is, from -1 to 1.
func run(delta: float, way: float) -> void:
	_age += delta
	_run_zoom(delta)
	_turn = lerpf(_turn, clampf(way, -1.0, 1.0) * TURN, 1.0 - exp(-6.0 * delta))
	_place()


## Closer or further. "at" is the place in the picture that it zooms in on, from 0 to 1.
func zoom_by(factor: float, at: Vector2) -> void:
	_zoom_to = clampf(_zoom_to * factor, 1.0, MOST_ZOOM)
	_anchor = at * Vector2(size)


func is_zoomed() -> bool:
	return _zoom_to > 1.01


## Pulls the model along, from one place in the picture to another.
func drag(from: Vector2, to: Vector2) -> void:
	_pan += _on_table(from * Vector2(size)) - _on_table(to * Vector2(size))
	_place()


func zoom_out() -> void:
	zoom = 1.0
	_zoom_to = 1.0
	_pan = Vector3.ZERO


## The place on the table under a pixel.
func _on_table(pixel: Vector2) -> Vector3:
	var from := camera.project_ray_origin(pixel)
	var way := camera.project_ray_normal(pixel)
	return from - way * (from.y / minf(way.y, -0.05))


func _run_zoom(delta: float) -> void:
	if absf(zoom - _zoom_to) < 0.002:
		return
	var before := _on_table(_anchor)
	var was := zoom
	zoom = lerpf(zoom, _zoom_to, 1.0 - exp(-14.0 * delta))
	_place()
	if zoom > was:
		_pan += before - _on_table(_anchor)
	else: # back to the middle on the way out
		_pan *= (zoom - 1.0) / maxf(was - 1.0, 0.001)


## From a place in the real house to a place in the picture, from 0 to 1.
func spot(at: Vector3) -> Vector2:
	var story := mini(HousePlan.story_at(at.y), stories.size() - 1)
	return spot_on(story, at - Vector3(0, HousePlan.UPSTAIRS * story, 0))


func spot_on(story: int, at: Vector3) -> Vector2:
	return camera.unproject_position(stories[story].transform * at) / Vector2(size)


func _place() -> void:
	for i in _pops.size():
		var part := clampf((_age - i * ROOM_SECONDS) / POP_SECONDS, 0.0, 1.0)
		var up := 1.0 + 2.2 * pow(part - 1.0, 3.0) + 1.2 * pow(part - 1.0, 2.0)
		_pops[i].visible = part > 0.0
		_pops[i].scale.y = maxf(up, 0.02)
	if stories.size() > 1:
		var part := clampf((_age - _pops.size() * ROOM_SECONDS - POP_SECONDS * 0.6) / APART_SECONDS, 0.0, 1.0)
		var over := smoothstep(0.15, 1.0, part)
		stories[1].position = Vector3(_apart * over, lerpf(WALL_TOP + 0.12, 0.0, smoothstep(0.55, 1.0, part)) + sin(part * PI) * 2.2, 0)
	camera.basis = Basis(Vector3.UP, _turn) * Basis(Vector3.RIGHT, -PITCH)
	# Never so far that there is only table.
	_pan.x = clampf(_pan.x, -_all.size.x / 2.0, _all.size.x / 2.0)
	_pan.z = clampf(_pan.z, -_all.size.y / 2.0, _all.size.y / 2.0)
	_pan.y = 0.0
	if zoom <= 1.001:
		_pan = Vector3.ZERO
	camera.fov = rad_to_deg(atan(_tall / zoom)) * 2.0
	camera.v_offset = _offset / zoom
	camera.position = _middle + _pan + camera.basis.z * _far


## Finds the distance from which everything just fits, also when the model is turned.
func _frame_it() -> void:
	var house := HousePlan.bounds(job.house_id)
	var all := Rect2(house.position, house.size + Vector2(0, 4.9))
	if stories.size() > 1:
		var above := HousePlan.bounds(job.house_id, 1)
		_apart = house.end.x - above.position.x + (7.0 if job.yard.tree_house else 2.6)
		all = all.merge(Rect2(above.position + Vector2(_apart, 0), above.size))
	for x: float in [all.position.x, all.end.x]:
		for z: float in [all.position.y, all.end.y]:
			for y: float in [0.0, WALL_TOP]:
				_corners.append(Vector3(x, y, z))
	_middle = Vector3(all.get_center().x, 0, all.get_center().y)
	_far = 18.0
	var tall := tan(deg_to_rad(camera.fov) / 2.0)
	var wide := tall * size.x / size.y
	for try in 160:
		var is_in := true
		for turn: float in [-0.1, 0.0, 0.1]:
			var look := Basis(Vector3.UP, turn) * Basis(Vector3.RIGHT, -PITCH)
			for corner in _corners:
				var seen := (corner - _middle - look.z * _far) * look
				var at := Vector2(seen.x / (-seen.z * wide), -seen.y / (-seen.z * tall)) * 0.5
				is_in = is_in and absf(at.x) < frame.size.x / 2.0 and absf(at.y) < frame.size.y / 2.0
		if is_in:
			break
		_far *= 1.015
	# The words along the top take more room than the ones below.
	_offset = (frame.get_center().y - 0.5) * 2.0 * tall * _far
	_tall = tall
	_all = all


# --- building ---

func _add_room(room: Node3D) -> void:
	var story := HousePlan.story_at(room.global_position.y)
	var part := Node3D.new()
	stories[story].add_child(part)
	var plan: Array = HousePlan.of(job.house_id)["rooms"].get(String(room.name), [])
	if plan.is_empty():
		return
	var area: Rect2 = plan[0]
	part.position = Vector3(area.get_center().x, 0, area.get_center().y)
	var paint := FLOORS[rooms.size() % FLOORS.size()]
	rooms[String(room.name)] = {"story": story, "at": part.position}
	_pops.append(part)
	_box(part, Vector3(area.size.x + 0.2, 0.3, area.size.y + 0.2), Vector3(0, -0.16, 0), EDGE)
	_box(part, Vector3(area.size.x, 0.02, area.size.y), Vector3.ZERO, paint)
	var down := Vector3(0, HousePlan.UPSTAIRS * story, 0) + part.position
	for shell in room.find_children("*", "Node3D", true, false):
		if shell.get_script() == Shell:
			for wall in 4:
				_add_wall(part, shell, wall, down)
	var furniture := room.get_node_or_null("Furniture")
	if furniture:
		_copy(furniture, part, down, paint)
	for stairs: Dictionary in HousePlan.of(job.house_id)["stairs"]:
		var hole: Rect2 = stairs["rect"]
		if area.has_point(hole.get_center()):
			_add_stairs(part, stairs, story)


func _add_wall(part: Node3D, shell: Node3D, wall: int, down: Vector3) -> void:
	var reach: float = shell._length(wall) / 2.0 + (Shell.THICK if wall % 2 == 0 else 0.0)
	var openings: Array[Vector3] = [] # from, to, 1 for a window
	for door: Vector3 in shell.doorways:
		if int(door.x) == wall:
			openings.append(Vector3(door.y - door.z / 2.0, door.y + door.z / 2.0, 0))
	for window: Vector3 in shell.windows:
		if int(window.x) == wall:
			openings.append(Vector3(window.y - window.z / 2.0, window.y + window.z / 2.0, 1))
	openings.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.x < b.x)
	var from := -reach
	for hole in openings:
		_wall_piece(part, shell, wall, down, from, hole.x, 0.0, WALL_TOP, BOARD)
		if hole.z > 0.5:
			_wall_piece(part, shell, wall, down, hole.x, hole.y, 0.0, GLASS.x, BOARD)
			_wall_piece(part, shell, wall, down, hole.x, hole.y, GLASS.x, GLASS.y, WINDOW)
		from = maxf(from, hole.y)
	_wall_piece(part, shell, wall, down, from, reach, 0.0, WALL_TOP, BOARD)


func _wall_piece(part: Node3D, shell: Node3D, wall: int, down: Vector3, from: float, to: float, low: float, high: float, color: Color) -> void:
	if to - from < 0.02:
		return
	var long := to - from
	var sides := Vector3(long, high - low, Shell.THICK) if wall % 2 == 0 else Vector3(Shell.THICK, high - low, long)
	var at: Vector3 = shell.global_transform * shell._point(wall, (from + to) / 2.0, (low + high) / 2.0, -Shell.THICK / 2.0) - down
	_box(part, sides, at, color)
	if color == BOARD and high == WALL_TOP:
		# The cut edge of the cardboard.
		_box(part, Vector3(sides.x, 0.05, sides.z), at + Vector3(0, sides.y / 2.0, 0), Color("fbe6bf"))


## The real furniture, but made of paper in the color of the room.
func _copy(from: Node3D, part: Node3D, down: Vector3, paint: Color) -> void:
	var paper := _paint(paint.lerp(Color("fff6e2"), 0.62))
	for mesh: MeshInstance3D in from.find_children("*", "MeshInstance3D", true, false):
		if mesh.mesh == null or not mesh.is_visible_in_tree():
			continue
		var place := mesh.global_transform
		var room := place * mesh.mesh.get_aabb()
		# What hangs high on the wall or from the ceiling would float.
		if room.position.y - down.y > WALL_TOP - 0.2:
			continue
		var copy := MeshInstance3D.new()
		copy.mesh = mesh.mesh
		copy.material_override = paper
		part.add_child(copy)
		copy.transform = Transform3D(place.basis, place.origin - down)


func _add_stairs(part: Node3D, stairs: Dictionary, story: int) -> void:
	var foot: Vector3 = stairs["bottom"]
	var top: Vector3 = stairs["top"]
	var hole: Rect2 = stairs["rect"]
	var is_long_x := absf(top.x - foot.x) > absf(top.z - foot.z)
	var wide := hole.size.y if is_long_x else hole.size.x
	var steps := 9
	for i in steps:
		var t := (i + 0.5) / steps
		var at := foot.lerp(top, t)
		var long := foot.distance_to(Vector3(top.x, foot.y, top.z)) / steps
		var tall := lerpf(0.12, WALL_TOP, t) if story == 0 else 0.03
		var paint := Color("fff6e2") if i % 2 == 0 else Color("e8c48d")
		if story == 1:
			paint = paint.darkened(0.55 * (1.0 - t))
		_box(part, Vector3(long, tall, wide) if is_long_x else Vector3(wide, tall, long), Vector3(at.x, tall / 2.0 + 0.012, at.z) - part.position, paint)


## The front door, the truck, and a dashed line to where somebody gets in.
func _add_ways_in() -> void:
	var outside := Node3D.new()
	stories[0].add_child(outside)
	var front := HousePlan.DOOR.y
	var truck := Vector3(HousePlan.DOOR.x, 0, front + 4.1)
	_add_truck(outside, truck)
	is_locked = Houses.ALL[job.house_id].has("door")
	var door := Vector3(HousePlan.DOOR.x, 0, front)
	_box(outside, Vector3(1.0, WALL_TOP + 0.2, 0.26), door + Vector3(0, WALL_TOP / 2.0 + 0.1, 0.0), Color("6a5a78") if is_locked else DOOR)
	if is_locked:
		_box(outside, Vector3(0.6, 0.5, 0.2), door + Vector3(0, 0.65, 0.2), Color("ffc640"))
		for side: float in [-0.18, 0.18]:
			_box(outside, Vector3(0.1, 0.34, 0.1), door + Vector3(side, 1.05, 0.2), Color("e8edf5"))
		_box(outside, Vector3(0.46, 0.1, 0.1), door + Vector3(0, 1.24, 0.2), Color("e8edf5"))
		_box(outside, Vector3(0.12, 0.2, 0.04), door + Vector3(0, 0.65, 0.31), Color("2a2f5e"))
	else:
		_box(outside, Vector3(0.1, 0.1, 0.1), door + Vector3(0.34, 0.8, 0.17), Color("ffd34d"))
	var way: Array[Vector3] = [truck + Vector3(0, 0, -1.0)]
	if job.yard.tree_house:
		# The tree stands beside the upper floor, where its line leads.
		var window: Vector3 = job.yard.ZIP_WINDOW - Vector3(0, HousePlan.UPSTAIRS, 0)
		var tree := Vector3(window.x - 4.4, 0, window.z + 0.6)
		_add_tree(stories[1], tree, window)
		entry = Vector3(window.x, GLASS.y, window.z)
		entry_story = 1
		tree_from = way[0] + Vector3(1.6, 0, 0.6)
		tree_to = tree + Vector3(0, 0, 0.8)
		return
	if is_locked:
		way.append_array(_to_window(way[0]))
	else:
		way.append(door + Vector3(0, 0, 0.35))
	entry = way[-1] + Vector3(0, 0.6, 0)
	_dashes(outside, way)


## The way around the house to the nearest window downstairs.
func _to_window(from: Vector3) -> Array[Vector3]:
	var house := HousePlan.bounds(job.house_id).grow(1.0)
	var best: Array[Vector3] = [Vector3(HousePlan.DOOR.x, 0, house.end.y)]
	var shortest := INF
	for shell in job.house.get_node("Rooms").find_children("*", "Node3D", true, false):
		if shell.get_script() != Shell or HousePlan.story_at(shell.global_position.y) != 0:
			continue
		for window: Vector3 in shell.windows:
			var at: Vector3 = shell.global_transform * shell._point(int(window.x), window.y, 0.0, -0.1)
			var out: Vector3 = [Vector3.FORWARD, Vector3.RIGHT, Vector3.BACK, Vector3.LEFT][int(window.x)]
			if HousePlan.is_indoors(job.house_id, at + out * 0.7) or absf(at.x - HousePlan.DOOR.x) < 0.6 and int(window.x) == 2:
				continue
			var way: Array[Vector3] = []
			if int(window.x) != 2:
				var side := house.position.x if at.x < house.get_center().x else house.end.x
				way.append(Vector3(side, 0, house.end.y))
				way.append(Vector3(side, 0, at.z if int(window.x) != 0 else house.position.y))
			if int(window.x) == 0:
				way.append(Vector3(at.x, 0, house.position.y))
			way.append(at + out * 0.35)
			var long := 0.0
			var last := from
			for stop in way:
				long += last.distance_to(stop)
				last = stop
			if long < shortest:
				shortest = long
				best = way
	return best


func _dashes(part: Node3D, way: Array[Vector3]) -> void:
	for i in way.size() - 1:
		var long := way[i].distance_to(way[i + 1])
		var ahead := way[i].direction_to(way[i + 1])
		var count := maxi(1, roundi(long / 0.75))
		for k in count:
			var dash := _box(part, Vector3(0.2, 0.04, 0.42), way[i].lerp(way[i + 1], (k + 0.5) / count) + Vector3(0, -0.2, 0), DOOR)
			dash.rotation.y = atan2(ahead.x, ahead.z)


func _add_truck(part: Node3D, at: Vector3) -> void:
	var truck := Node3D.new()
	part.add_child(truck)
	truck.position = at + Vector3(0, -0.3, 0)
	_box(truck, Vector3(2.7, 1.25, 1.3), Vector3(-0.35, 0.95, 0), Color("fff2d2"))
	_box(truck, Vector3(2.72, 0.24, 1.32), Vector3(-0.35, 0.8, 0), Color("63dca4"))
	_box(truck, Vector3(0.9, 0.8, 1.2), Vector3(1.5, 0.7, 0), Color("63dca4"))
	_box(truck, Vector3(0.5, 0.34, 1.22), Vector3(1.62, 0.9, 0), WINDOW)
	for x: float in [-1.15, 1.35]:
		for z: float in [-0.6, 0.6]:
			var wheel := MeshInstance3D.new()
			wheel.mesh = CylinderMesh.new()
			wheel.mesh.top_radius = 0.3
			wheel.mesh.bottom_radius = 0.3
			wheel.mesh.height = 0.2
			wheel.material_override = _paint(Color("2a2f5e"))
			wheel.rotation.x = PI / 2.0
			wheel.position = Vector3(x, 0.3, z)
			truck.add_child(wheel)


func _add_tree(part: Node3D, at: Vector3, window: Vector3) -> void:
	_box(part, Vector3(0.4, 2.2, 0.4), at + Vector3(0, 0.9, 0), Color("8f6334"))
	for leaf: Array in [[Vector3(0, 3.5, -0.3), 1.0], [Vector3(-0.8, 3.0, 0.1), 0.75], [Vector3(0.6, 3.1, -0.7), 0.7]]:
		var ball := MeshInstance3D.new()
		ball.mesh = SphereMesh.new()
		ball.mesh.radius = leaf[1]
		ball.mesh.height = leaf[1] * 2.0
		ball.material_override = _paint(Color("5fae5a"))
		ball.position = at + leaf[0]
		part.add_child(ball)
	_box(part, Vector3(1.5, 0.12, 1.3), at + Vector3(0.1, 1.95, 0.1), Color("e8c48d"))
	_box(part, Vector3(0.1, 0.5, 1.3), at + Vector3(-0.6, 2.2, 0.1), Color("d9ab74"))
	var from := at + Vector3(0.7, 2.7, 0.0)
	var to := Vector3(window.x, 1.1, window.z)
	var line := _box(part, Vector3(0.09, 0.09, from.distance_to(to)), (from + to) / 2.0, DOOR)
	line.basis = Basis.looking_at(from.direction_to(to))


func _box(part: Node3D, sides: Vector3, at: Vector3, color: Color) -> MeshInstance3D:
	var box := MeshInstance3D.new()
	box.mesh = BoxMesh.new()
	box.mesh.size = sides
	box.material_override = _paint(color)
	box.position = at
	part.add_child(box)
	return box


func _paint(color: Color) -> StandardMaterial3D:
	if not _paints.has(color):
		var paint := StandardMaterial3D.new()
		paint.albedo_color = color
		paint.roughness = 1.0
		paint.metallic_specular = 0.1
		_paints[color] = paint
	return _paints[color]
