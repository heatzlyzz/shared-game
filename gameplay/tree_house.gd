class_name TreeHouse
extends Node3D
## A lookout in the big tree of the front garden, with a zipline straight into a bedroom window.
## The yard puts it up; HouseTools adds what E does there: the Ladder and the Line.

const AT := Vector3(-6.6, 0, 11.8)
const FLOOR := 4.6
const HALF := Vector2(1.25, 1.15)
const CABLE_START := 7.05
const CABLE_END := 5.95
## From the hands on the wheel down to the feet.
const HANG := 1.95

## Faces the window: +Z is where the zipline goes.
var turn := 0.0
var window_at := Vector3.ZERO
var crew: Crew

var _handles := {}


## The window it leads to is the one upstairs on the left, closest to the front.
func aim(at: Vector3) -> void:
	window_at = at
	position = AT
	var way := line_end() - AT
	turn = atan2(way.x, way.z)
	rotation.y = turn


func line_start() -> Vector3:
	return AT + Basis(Vector3.UP, turn) * Vector3(0, CABLE_START, HALF.y + 0.05)


func line_end() -> Vector3:
	return Vector3(window_at.x - 0.75, CABLE_END, window_at.z)


func ladder_foot() -> Vector3:
	return AT + Basis(Vector3.UP, turn) * Vector3(-HALF.x - 0.62, 0.02, 0.1)


func deck(aside := 0.0, ahead := 0.0) -> Vector3:
	return AT + Basis(Vector3.UP, turn) * Vector3(aside, FLOOR + 0.03, ahead)


func build(yard: Yard) -> void:
	var model: Node3D = load("res://world/street/models/tree_lookout.glb").instantiate()
	Textures.dress(model, true)
	add_child(model)
	var solid := func(at: Vector3, size: Vector3) -> void:
		var shape := BoxShape3D.new()
		shape.size = size
		yard._shape(shape, AT + Basis(Vector3.UP, turn) * at, Vector3(0, turn, 0))
	solid.call(Vector3(0, 2.3, -0.5), Vector3(0.75, 4.6, 0.75))
	solid.call(Vector3(0, FLOOR - 0.08, 0), Vector3(HALF.x * 2.0, 0.16, HALF.y * 2.0))
	# Nobody falls off, or over the fence and out of the world.
	for side: float in [-1.0, 1.0]:
		solid.call(Vector3(side * (HALF.x + 0.05), FLOOR + 1.2, 0), Vector3(0.1, 2.4, HALF.y * 2.0))
		solid.call(Vector3(0, FLOOR + 1.2, side * (HALF.y + 0.05)), Vector3(HALF.x * 2.0, 2.4, 0.1))
	_add_cable()
	yard.lamp(deck(0.75, -0.75) + Vector3.UP * 1.75, Color(1.0, 0.76, 0.42), 1.8, 6.0)


func _add_cable() -> void:
	var kit := preload("res://world/lib/mesh_kit.gd").new(5)
	var from := line_start()
	var to := line_end()
	var here := global_transform.affine_inverse()
	var before := from
	for i in 16:
		var next := cable(float(i + 1) / 16.0)
		kit.rod("metal", here * before, here * next, 0.018, Color("d9dce8"))
		before = next
	# the arm that holds the far end, and little flags all along
	var wall := Vector3(window_at.x - 0.1, CABLE_END, window_at.z)
	kit.rod("wood", here * wall, here * (to + Vector3(-0.08, 0.06, 0)), 0.045, Color("a8703f"))
	kit.rod("wood", here * (wall + Vector3.DOWN * 0.45), here * to, 0.035, Color("a8703f"))
	kit.commit(self)
	var colors := [Color("ff6f61"), Color("ffd257"), Color("5fc9c0"), Color("fff0d6")]
	for i in 14:
		var flag := MeshInstance3D.new()
		var shape := PrismMesh.new()
		shape.size = Vector3(0.2, 0.24, 0.012)
		var material := StandardMaterial3D.new()
		material.albedo_color = colors[i % colors.size()]
		shape.material = material
		flag.mesh = shape
		add_child(flag)
		flag.global_position = cable((i + 1.0) / 15.0) + Vector3.DOWN * 0.13
		flag.global_rotation = Vector3(PI, turn + PI / 2.0, 0)


## Whoever rides hangs from a wheel with two straps.
func _process(_delta: float) -> void:
	if crew == null:
		return
	for rider in crew.everyone():
		var is_riding: bool = rider.emote == "zip"
		if is_riding and not _handles.has(rider):
			_handles[rider] = _make_handle()
			rider.tree_exiting.connect(_drop_handle.bind(rider))
		if _handles.has(rider):
			_handles[rider].visible = is_riding
			_handles[rider].global_transform = Transform3D(Basis(Vector3.UP, turn), rider.global_position)


func _drop_handle(rider: Node3D) -> void:
	if _handles.has(rider):
		_handles[rider].queue_free()
		_handles.erase(rider)


func _make_handle() -> Node3D:
	var handle := Node3D.new()
	add_child(handle)
	var kit := preload("res://world/lib/mesh_kit.gd").new(2)
	kit.cylinder("metal", 0.075, 0.075, 0.05, Vector3(0, HANG + 0.02, 0), Color("e0b04a"))
	for side: float in [-1.0, 1.0]:
		kit.rod("fabric", Vector3(side * 0.03, HANG, 0), Vector3(side * 0.4, 1.28, 0.14), 0.017, Color("d8453e"))
		kit.rod("wood", Vector3(side * 0.33, 1.27, 0.14), Vector3(side * 0.47, 1.27, 0.14), 0.026, Color("e3c28a"))
	kit.commit(handle)
	return handle


## A point on the cable, which hangs through a little.
func cable(part: float) -> Vector3:
	return line_start().lerp(line_end(), part) + Vector3.DOWN * 0.35 * sin(part * PI)


## Up and down the tree.
class Ladder extends Usable:
	const SECONDS := 1.7
	var tree: TreeHouse

	func _ready() -> void:
		global_position = tree.ladder_foot() + Vector3.UP * 1.2

	func _is_up(player: Node3D) -> bool:
		return player.global_position.y > FLOOR - 1.0

	func prompt(player: Player) -> String:
		return "[E] climb down" if _is_up(player) else "[E] climb up to the tree house"

	func distance_to(somebody: Node3D) -> float:
		var at := tree.deck(-HALF.x + 0.3, 0.1) if _is_up(somebody) else tree.ladder_foot()
		return somebody.global_position.distance_to(at) if absf(somebody.global_position.y - at.y) < 1.0 else INF

	func sound() -> String:
		return "rustle"

	func noise(_is_sneaking: bool) -> float:
		return 0.0

	func used_by(player: Player) -> void:
		var foot := tree.ladder_foot()
		var points := PackedVector3Array([foot, foot + Vector3.UP * 0.5, foot + Vector3.UP * (FLOOR + 0.15), tree.deck(-0.6, 0.1) + Vector3.UP * 0.12, tree.deck(-0.45, 0.1)])
		if _is_up(player):
			points.reverse()
		points[0] = player.global_position
		player.climb(points, SECONDS)


## The zipline. Whoever arrives takes the window with them, so it stays open.
class Line extends Usable:
	const SPEED := 4.6
	var tree: TreeHouse
	var window: ClimbWindow

	func _ready() -> void:
		global_position = tree.deck(0.0, HALF.y - 0.1) + Vector3.UP * 1.4

	func prompt(player: Player) -> String:
		return "[E] ride the zipline into the house" if player.global_position.y > FLOOR - 1.0 else ""

	func distance_to(somebody: Node3D) -> float:
		var at := tree.deck(0.0, HALF.y - 0.45)
		return somebody.global_position.distance_to(at) if absf(somebody.global_position.y - at.y) < 1.0 else INF

	func wanted_state(_player_id: int) -> int:
		return state + 1

	func sound() -> String:
		return "whoosh"

	func noise(is_sneaking: bool) -> float:
		return 3.0 if is_sneaking else 9.0

	func set_state(value: int) -> void:
		super(value)
		if not window.is_open():
			window.set_state(window.state | ClimbWindow.OPEN)

	func used_by(player: Player) -> void:
		Settings.win_trophy("window")
		var points := PackedVector3Array([player.global_position])
		for i in 9:
			points.append(tree.cable(i / 8.0) + Vector3.DOWN * HANG)
		var sill := Vector3(window.global_position.x, window.floor_y + ClimbWindow.SILL - 0.06, window.global_position.z)
		points[points.size() - 1] = sill - window.inward * 0.75 + Vector3.UP * 0.04
		points.append_array([sill, sill + (window.inside - sill).slide(Vector3.UP).limit_length(0.45), window.inside])
		player.zip(points, tree.line_start().distance_to(tree.line_end()) / SPEED + 0.7)
