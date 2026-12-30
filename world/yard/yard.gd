class_name Yard
extends Node3D
## The front garden, with the un-burglars' box truck. Lines up with the front door of house.tscn.

const DOOR_X := HousePlan.DOOR.x
const WALL_Z := HousePlan.DOOR.y
const TRUCK_AT := Vector3(DOOR_X, 0, 12.6)
const CARGO_FLOOR := 0.5
## The bedroom window upstairs where the zipline of the townhouse ends.
const ZIP_WINDOW := Vector3(-2.05, 4.65, 0.4)
const SHELF_TOP := 1.052
## Render layer of the outside of the house. The moonlight that falls into the rooms skips it.
const OUTSIDE_LAYER := 128

var house: Node3D

var house_id := "cottage"
var is_snowy := false
## Front of the computer screen, for showing the camera picture on.
var screen: MeshInstance3D
## Everything that leaves when the truck drives off.
var truck_parts: Array[Node3D] = []

var truck := Truck.new()
var outside := HouseOutside.new()
## Only at the house with the zipline, or null.
var tree_house: TreeHouse

var _solid := StaticBody3D.new()


func _ready() -> void:
	is_snowy = Towns.ALL[Towns.of(house_id)]["is_snowy"]
	add_child(_solid)
	_add_front()
	_add_truck()
	_add_garden()


## Where the stolen items wait, on the shelves in the truck.
func item_spot(index: int) -> Transform3D:
	var side := -1.0 if index % 2 == 0 else 1.0
	var at := TRUCK_AT + Vector3(side * 0.93, SHELF_TOP, 0.25 - 0.8 * floorf(index / 2.0))
	return Transform3D(Basis(Vector3.UP, -side * PI / 2.0), at)


## Too big for the shelves: beside the ramp.
func big_spot(number: int) -> Transform3D:
	var side := -1.0 if number % 2 == 0 else 1.0
	return Transform3D(Basis(Vector3.UP, side * PI / 2.0), Vector3(DOOR_X + side * 1.42, 0.02, 8.75))


func spawn_point(index: int) -> Vector3:
	return TRUCK_AT + Vector3([0.0, 0.0, -0.3, 0.3][index % 4], CARGO_FLOOR + 0.05, [-0.6, -1.7, -2.5, 0.3][index % 4])


## Beside the driver's door.
func exit_point() -> Vector3:
	return TRUCK_AT + Vector3(-1.75, 0, 2.4)


func computer_point() -> Vector3:
	return TRUCK_AT + Vector3(0, CARGO_FLOOR, 0.85)


func _add_front() -> void:
	outside.house_id = house_id
	outside.read_windows(house)
	add_child(outside)
	for mesh: VisualInstance3D in outside.find_children("*", "VisualInstance3D", true, false):
		mesh.layers = OUTSIDE_LAYER
	for light: Light3D in house.find_children("*", "Light3D", true, false):
		if light.name.begins_with("Moonlight"):
			light.light_cull_mask &= ~OUTSIDE_LAYER
		else: # the rooms have walls of their own, and these shadows are drawn again whenever somebody moves
			light.shadow_caster_mask &= ~OUTSIDE_LAYER
	lamp(Vector3(DOOR_X, 2.1, WALL_Z + 1.0), Color(1, 0.75, 0.42), 1.6, 5.0)


func _add_truck() -> void:
	truck.position = TRUCK_AT
	add_child(truck)
	truck_parts.append(truck)
	box(TRUCK_AT + Vector3(0, 0.25, -0.5), Vector3(2.5, 0.5, 5.1))
	box(TRUCK_AT + Vector3(0, 2.86, -0.55), Vector3(2.5, 0.12, 5.0))
	box(TRUCK_AT + Vector3(0, 1.65, 1.95), Vector3(2.5, 2.4, 0.12))
	box(TRUCK_AT + Vector3(0, 1.0, 3.0), Vector3(2.1, 2.0, 2.0))
	box(TRUCK_AT + Vector3(0, 0.875, 1.62), Vector3(1.5, 0.75, 0.54))
	box(TRUCK_AT + Vector3(0, 1.5, 1.74), Vector3(0.8, 0.6, 0.12))
	for side: float in [-1.0, 1.0]:
		box(TRUCK_AT + Vector3(side * 1.2, 1.65, -0.55), Vector3(0.12, 2.4, 5.0))
		box(TRUCK_AT + Vector3(side * 0.93, 0.775, -1.0), Vector3(0.46, 0.55, 3.3))
	var ramp := BoxShape3D.new()
	ramp.size = Vector3(1.4, 0.1, 2.0)
	_shape(ramp, TRUCK_AT + Vector3(0, 0.205, -3.93), Vector3(deg_to_rad(-15.0), 0, 0))
	truck_parts.append(lamp(TRUCK_AT + Vector3(0, 2.55, -0.6), Color(1, 0.88, 0.68), 1.5, 4.5))
	screen = MeshInstance3D.new()
	var glass := QuadMesh.new()
	glass.size = Vector2(0.72, 0.42)
	screen.mesh = glass
	screen.position = TRUCK_AT + Vector3(0, 1.57, 1.692)
	screen.rotation.y = PI
	add_child(screen)
	truck_parts.append(screen)


func _add_garden() -> void:
	if Houses.ALL[house_id].get("door", "") == "tree_house":
		tree_house = TreeHouse.new()
		add_child(tree_house)
		tree_house.aim(ZIP_WINDOW)
		tree_house.build(self)
	add_child(Garden.new(self))
	box(Vector3(DOOR_X, -0.25, 34.1), Vector3(90, 0.5, 60))
	box(Vector3(DOOR_X, -0.26, -26.0), Vector3(90, 0.5, 60.2))
	# around the whole garden, and the houses across the road
	for edge in [[Vector3(-9.0, 2, 1.6), Vector3(0.3, 4, 33)], [Vector3(15.6, 2, 1.6), Vector3(0.3, 4, 33)], [Vector3(3.3, 2, 17.9), Vector3(25, 4, 0.3)], [Vector3(3.3, 2, -15.0), Vector3(25, 4, 0.3)]]:
		box(edge[0], edge[1])
	var others := Towns.houses(Towns.of(house_id)).filter(func(id): return id != house_id)
	for i in mini(3, others.size()):
		piece(others[i], Vector3(-13.0 + i * 16.0, 0, 33.0), PI, 1.0, false)


func lamp(at: Vector3, color: Color, energy: float, reach: float) -> OmniLight3D:
	var light := OmniLight3D.new()
	light.position = at
	light.light_color = color
	light.light_energy = energy
	light.omni_range = reach
	add_child(light)
	return light


func piece(model: String, at: Vector3, yaw: float, size := 1.0, has_shadow := true) -> void:
	var model_node: Node3D = load(StreetSet.MODELS % model).instantiate()
	Textures.dress(model_node, true)
	if StreetSet.FOOTPRINTS.has(model):
		StreetSet.bring_to_life(model_node, 0.003)
	model_node.position = at
	model_node.rotation.y = yaw
	model_node.scale = Vector3.ONE * size
	if not has_shadow:
		StreetSet.keep_cheap(model_node)
	add_child(model_node)


func box(at: Vector3, size: Vector3) -> void:
	var shape := BoxShape3D.new()
	shape.size = size
	_shape(shape, at, Vector3.ZERO)


func _shape(shape: Shape3D, at: Vector3, turn: Vector3) -> void:
	var node := CollisionShape3D.new()
	node.shape = shape
	node.position = at
	node.rotation = turn
	_solid.add_child(node)
