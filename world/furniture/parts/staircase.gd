@tool
extends StaticBody3D
## A straight flight up to the next floor. The foot is at the origin, and it climbs toward -Z.
## It looks like steps, but feet walk on a smooth ramp.

const MeshKit := preload("res://world/lib/mesh_kit.gd")
const RISE := 3.0
const RAIL := 0.92

@export var run := 4.2
@export var width := 1.15
## Sides without a wall get a railing. Left and right are seen while walking up.
@export var open_left := false
@export var open_right := true
@export var carpet := Color("8a3030")
@export var wood := Color("7a4a2c")
@export var paint := Color("e6dcc6")


func _ready() -> void:
	var kit := MeshKit.new(31)
	var count := roundi(RISE / 0.1875)
	var deep := run / count
	for i in count:
		var top := RISE * (i + 1) / count
		var z := -(i + 0.5) * deep
		# the last one ends a little before the edge of the floor above
		var short := 0.006 if i == count - 1 else 0.0
		kit.box("paint", Vector3(width - 0.01, top - 0.04, deep - short), Vector3(0, (top - 0.04) / 2.0, z + short / 2.0), paint, 0.0)
		if i < count - 1:
			kit.box("wood", Vector3(width, 0.04, deep + 0.03), Vector3(0, top - 0.02, z + 0.015), wood, 0.01)
			kit.box("fabric", Vector3(width * 0.62, 0.012, deep + 0.034), Vector3(0, top + 0.004, z + 0.017), carpet, 0.004)
			kit.box("fabric", Vector3(width * 0.62, RISE / count - 0.04, 0.012), Vector3(0, top - RISE / count / 2.0, z + deep / 2.0 + 0.006), carpet, 0.003)
			kit.rod("metal", Vector3(-width * 0.33, top - RISE / count + 0.02, z + deep / 2.0 + 0.016), Vector3(width * 0.33, top - RISE / count + 0.02, z + deep / 2.0 + 0.016), 0.007, Color("c99a4b"), 6)
	_solid([Vector3(-width / 2, 0, 0), Vector3(width / 2, 0, 0), Vector3(-width / 2, RISE, -run), Vector3(width / 2, RISE, -run), Vector3(-width / 2, 0, -run), Vector3(width / 2, 0, -run)])
	for side: float in [-1.0, 1.0]:
		if open_left if side < 0.0 else open_right:
			_railing(kit, side * (width / 2.0 - 0.035), count, deep)
	kit.commit(self)


func _railing(kit: MeshKit, x: float, count: int, deep: float) -> void:
	# the side: a wooden string along the steps, upright boards below it and a skirting board
	var face := x + signf(x) * 0.037
	var slope := atan2(RISE, run)
	kit.box("wood", Vector3(0.024, 0.2, Vector2(run, RISE).length() - 0.3), Vector3(face, RISE / 2.0 - 0.02, -run / 2.0 - 0.03), wood, 0.008, Vector3(rad_to_deg(slope), 0, 0))
	kit.box("wood", Vector3(0.022, 0.13, run - 0.32), Vector3(face, 0.065, -run / 2.0 - 0.16), wood, 0.008)
	for i in range(2, count):
		var high := RISE * i / count - 0.12
		kit.box("paint", Vector3(0.012, high - 0.13, deep * 0.86), Vector3(face, 0.13 + (high - 0.13) / 2.0, -(i + 0.5) * deep), paint.darkened(0.05 if i % 2 else 0.12), 0.005)
	for i in range(1, count, 1):
		var top := RISE * (i + 1) / count
		var z := -(i + 0.5) * deep
		kit.lathe("paint", PackedVector2Array([Vector2(0.018, 0), Vector2(0.018, 0.12), Vector2(0.028, 0.2), Vector2(0.014, 0.34), Vector2(0.022, 0.5), Vector2(0.014, 0.62), Vector2(0.018, 0.74)]), Vector3(x, top, z), paint, 10)
	var from := Vector3(x, RAIL + 0.05, -deep)
	var to := Vector3(x, RISE + RAIL - 0.02, -run + 0.05)
	kit.rod("wood", from, to, 0.034, wood, 12)
	for post: Array in [[Vector3(x, 0, -deep * 0.5), 1.12], [Vector3(x, RISE - 0.1, -run + 0.06), 1.12]]:
		kit.box("wood", Vector3(0.1, post[1], 0.1), post[0] + Vector3.UP * post[1] / 2.0, wood, 0.016)
		kit.box("wood", Vector3(0.14, 0.035, 0.14), post[0] + Vector3.UP * (post[1] + 0.01), wood, 0.01)
		kit.ball("wood", 0.06, post[0] + Vector3.UP * (post[1] + 0.075), wood)
	var points := []
	for along: Array in [[0.0, 0.0], [run, RISE]]:
		for wide: float in [-0.03, 0.03]:
			for high: float in [0.0, RAIL + 0.1]:
				points.append(Vector3(x + wide, along[1] + high, -along[0]))
	_solid(points)


func _solid(points: Array) -> void:
	var shape := ConvexPolygonShape3D.new()
	shape.points = PackedVector3Array(points)
	var node := CollisionShape3D.new()
	node.shape = shape
	add_child(node, false, Node.INTERNAL_MODE_BACK)
