class_name Yard
extends Node3D
## The front garden, with the un-burglars' box truck. Lines up with the front door of house.tscn.

const MeshKit := preload("res://world/lib/mesh_kit.gd")
const DOOR_X := 3.95
const WALL_Z := 4.1
const TRUCK_AT := Vector3(DOOR_X, 0, 12.6)
const CARGO_FLOOR := 0.5
const SHELF_TOP := 1.052
const WALL_COLORS := {"cottage": Color("d9c9a5"), "townhouse": Color("c9808c"), "manor": Color("8fbf9f"), "lighthouse": Color("d5d8d6"), "mansion": Color("7f6bb0")}

var house_id := "cottage"
## Front of the computer screen, for showing the camera picture on.
var screen: MeshInstance3D

var _solid := StaticBody3D.new()


func _ready() -> void:
	add_child(_solid)
	_add_front()
	_add_truck()
	_add_garden()


## Where the stolen items wait, on the shelves in the truck.
func item_spot(index: int) -> Transform3D:
	var side := -1.0 if index % 2 == 0 else 1.0
	var at := TRUCK_AT + Vector3(side * 0.93, SHELF_TOP, 0.25 - 0.8 * floorf(index / 2.0))
	return Transform3D(Basis(Vector3.UP, -side * PI / 2.0), at)


func spawn_point(index: int) -> Vector3:
	return TRUCK_AT + Vector3([0.0, 0.0, -0.3, 0.3][index % 4], CARGO_FLOOR + 0.05, [-0.6, -1.7, -2.5, 0.3][index % 4])


## Beside the driver's door.
func exit_point() -> Vector3:
	return TRUCK_AT + Vector3(-1.75, 0, 2.4)


func computer_point() -> Vector3:
	return TRUCK_AT + Vector3(0, CARGO_FLOOR, 0.85)


func _add_front() -> void:
	var kit := MeshKit.new(5)
	var color: Color = WALL_COLORS.get(house_id, Color.WHITE)
	var trim := Color("e8dfcc")
	var left := -5.2
	var right := 11.0
	var gap := 0.52
	for part in [[left, DOOR_X - gap, 0.0, 3.0], [DOOR_X + gap, right, 0.0, 3.0], [DOOR_X - gap, DOOR_X + gap, 2.12, 3.0]]:
		var size := Vector3(part[1] - part[0], part[3] - part[2], 0.16)
		var at := Vector3((part[0] + part[1]) / 2.0, (part[2] + part[3]) / 2.0, WALL_Z + 0.08)
		kit.box("paint", size, at, color, 0.0)
		_box(at, size)
		var rows := int(size.y / 0.2)
		for i in rows: # overlapping boards
			kit.box("paint", Vector3(size.x, 0.18, 0.03), Vector3(at.x, part[2] + 0.1 + i * 0.2, WALL_Z + 0.17), color.darkened(0.04 * (i % 2)), 0.008, Vector3(-5, 0, 0))
	for side: float in [-1.0, 1.0]:
		kit.box("paint", Vector3(0.14, 2.2, 0.12), Vector3(DOOR_X + side * (gap + 0.07), 1.1, WALL_Z + 0.22), trim, 0.02)
		kit.ball("glow", 0.08, Vector3(DOOR_X + side * 0.95, 1.85, WALL_Z + 0.3), Color(1, 0.8, 0.5), Vector3(1, 1.35, 1))
		kit.box("metal", Vector3(0.07, 0.07, 0.14), Vector3(DOOR_X + side * 0.95, 1.7, WALL_Z + 0.22), Color("2b2a2c"), 0.01)
	kit.box("paint", Vector3(1.5, 0.16, 0.16), Vector3(DOOR_X, 2.26, WALL_Z + 0.22), trim, 0.02)
	for x: float in [-3.4, -0.4, 6.7, 9.3]:
		kit.box("paint", Vector3(1.6, 1.5, 0.1), Vector3(x, 1.65, WALL_Z + 0.2), trim, 0.02)
		kit.box("glow", Vector3(1.36, 1.26, 0.04), Vector3(x, 1.65, WALL_Z + 0.245), Color(0.62, 0.4, 0.2), 0.0)
		kit.box("paint", Vector3(0.06, 1.26, 0.04), Vector3(x, 1.65, WALL_Z + 0.27), trim, 0.005)
		kit.box("paint", Vector3(1.36, 0.05, 0.04), Vector3(x, 1.75, WALL_Z + 0.27), trim, 0.005)
		kit.box("wood", Vector3(1.6, 0.22, 0.28), Vector3(x, 0.82, WALL_Z + 0.36), Color("6b4128"), 0.02)
		for i in 7:
			kit.ball("leaf", 0.11, Vector3(x - 0.66 + i * 0.22, 0.98, WALL_Z + 0.38), Color("4d8a4a") if i % 2 else Color("d0525c"), Vector3.ONE, 10)
	# eaves and the lower edge of the roof
	kit.box("paint", Vector3(right - left + 0.6, 0.06, 0.8), Vector3((left + right) / 2.0, 3.02, WALL_Z + 0.36), trim.darkened(0.15), 0.0)
	kit.box("paint", Vector3(right - left + 0.6, 0.2, 0.1), Vector3((left + right) / 2.0, 3.02, WALL_Z + 0.72), trim, 0.02)
	for i in 9:
		kit.box("wood", Vector3(right - left + 0.6, 0.07, 0.42), Vector3((left + right) / 2.0, 3.12 + i * 0.24, WALL_Z + 0.62 - i * 0.34), Color("5a2a22").darkened(0.08 * (i % 2)), 0.02, Vector3(40, 0, 0))
	kit.box("stone", Vector3(1.7, 0.02, 0.9), Vector3(DOOR_X, 0.005, WALL_Z + 0.65), Color("77757a"), 0.004)
	kit.commit(self)
	_lamp(Vector3(DOOR_X, 2.1, WALL_Z + 0.9), Color(1, 0.75, 0.42), 1.6, 5.0)


func _add_truck() -> void:
	var truck := Truck.new()
	truck.position = TRUCK_AT
	add_child(truck)
	_box(TRUCK_AT + Vector3(0, 0.25, -0.5), Vector3(2.5, 0.5, 5.1))
	_box(TRUCK_AT + Vector3(0, 2.86, -0.55), Vector3(2.5, 0.12, 5.0))
	_box(TRUCK_AT + Vector3(0, 1.65, 1.95), Vector3(2.5, 2.4, 0.12))
	_box(TRUCK_AT + Vector3(0, 1.0, 2.75), Vector3(2.1, 2.0, 1.5))
	_box(TRUCK_AT + Vector3(0, 0.875, 1.62), Vector3(1.5, 0.75, 0.54))
	_box(TRUCK_AT + Vector3(0, 1.5, 1.74), Vector3(0.8, 0.6, 0.12))
	for side: float in [-1.0, 1.0]:
		_box(TRUCK_AT + Vector3(side * 1.2, 1.65, -0.55), Vector3(0.12, 2.4, 5.0))
		_box(TRUCK_AT + Vector3(side * 0.93, 0.775, -1.0), Vector3(0.46, 0.55, 3.3))
	var ramp := BoxShape3D.new()
	ramp.size = Vector3(1.4, 0.1, 2.0)
	_shape(ramp, TRUCK_AT + Vector3(0, 0.205, -3.93), Vector3(deg_to_rad(-15.0), 0, 0))
	_lamp(TRUCK_AT + Vector3(0, 2.55, -0.6), Color(1, 0.88, 0.68), 1.5, 4.5)
	screen = MeshInstance3D.new()
	var glass := QuadMesh.new()
	glass.size = Vector2(0.72, 0.42)
	screen.mesh = glass
	screen.position = TRUCK_AT + Vector3(0, 1.57, 1.698)
	screen.rotation.y = PI
	add_child(screen)


func _add_garden() -> void:
	var lawn := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(90, 60)
	lawn.mesh = plane
	lawn.position = Vector3(DOOR_X, 0, 34.1)
	lawn.material_override = ShaderMaterial.new()
	lawn.material_override.shader = preload("res://world/yard/yard.gdshader")
	add_child(lawn)
	_box(Vector3(DOOR_X, -0.25, 34.1), Vector3(90, 0.5, 60))
	for edge in [[Vector3(-4.6, 2, 11), Vector3(0.3, 4, 15)], [Vector3(11.2, 2, 11), Vector3(0.3, 4, 15)], [Vector3(3.3, 2, 17.6), Vector3(17, 4, 0.3)]]:
		_box(edge[0], edge[1])
	for i in 6:
		for x: float in [-4.6, 11.2]:
			_piece("hedge", Vector3(x, 0, 5.6 + i * 1.95), PI / 2.0)
	for x: float in [-3.4, -1.3, 7.2, 9.4]:
		_piece("hedge", Vector3(x, 0, 16.6), 0.0)
	_piece("tree", Vector3(-1.9, 0, 9.8), 0.4)
	_box(Vector3(-1.9, 1.5, 9.8), Vector3(0.5, 3, 0.5))
	_piece("tree", Vector3(9.0, 0, 12.0), 2.0, 1.15)
	_box(Vector3(9.0, 1.5, 12.0), Vector3(0.5, 3, 0.5))
	_piece("mailbox", Vector3(1.3, 0, 15.9), PI)
	for x: float in [0.4, 7.6]:
		_piece("lamp_post", Vector3(x, 0, 8.2), 0.0)
		_box(Vector3(x, 1.5, 8.2), Vector3(0.3, 3, 0.3))
		_lamp(Vector3(x, 3.2, 8.2), Color(1, 0.8, 0.5), 1.8, 7.5)
	# neighbours over the road
	var others := Houses.ALL.keys().filter(func(id): return id != house_id)
	for i in 3:
		_piece(others[i], Vector3(-13.0 + i * 16.0, 0, 30.5), PI)
	for i in 16:
		_piece("pine", Vector3(-28.0 + i * 4.2, 0, 38.0 + 3.0 * sin(i * 2.3)), i, 1.3 + 0.4 * sin(i * 1.7))


func _lamp(at: Vector3, color: Color, energy: float, reach: float) -> void:
	var light := OmniLight3D.new()
	light.position = at
	light.light_color = color
	light.light_energy = energy
	light.omni_range = reach
	add_child(light)


func _piece(model: String, at: Vector3, yaw: float, size := 1.0) -> void:
	var piece: Node3D = load(StreetSet.MODELS % model).instantiate()
	piece.position = at
	piece.rotation.y = yaw
	piece.scale = Vector3.ONE * size
	add_child(piece)


func _box(at: Vector3, size: Vector3) -> void:
	var shape := BoxShape3D.new()
	shape.size = size
	_shape(shape, at, Vector3.ZERO)


func _shape(shape: Shape3D, at: Vector3, turn: Vector3) -> void:
	var node := CollisionShape3D.new()
	node.shape = shape
	node.position = at
	node.rotation = turn
	_solid.add_child(node)
