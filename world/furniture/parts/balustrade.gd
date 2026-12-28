@tool
extends StaticBody3D
## Railing around a stairwell. It runs along X, with the origin in the middle of its foot.

const MeshKit := preload("res://world/lib/mesh_kit.gd")

@export var length := 2.0
@export var wood := Color("7a4a2c")
@export var paint := Color("e6dcc6")


func _ready() -> void:
	var kit := MeshKit.new(32)
	var count := maxi(2, roundi(length / 0.17))
	for i in range(1, count):
		var x := -length / 2.0 + length * i / count
		kit.lathe("paint", PackedVector2Array([Vector2(0.018, 0.08), Vector2(0.018, 0.2), Vector2(0.03, 0.3), Vector2(0.014, 0.46), Vector2(0.024, 0.62), Vector2(0.014, 0.76), Vector2(0.02, 0.88)]), Vector3(x, 0, 0), paint, 10)
	kit.box("wood", Vector3(length, 0.05, 0.07), Vector3(0, 0.06, 0), wood, 0.012)
	kit.box("wood", Vector3(length, 0.05, 0.075), Vector3(0, 0.905, 0), wood, 0.02)
	for side: float in [-1.0, 1.0]:
		kit.box("wood", Vector3(0.09, 1.0, 0.09), Vector3(side * (length / 2.0 - 0.02), 0.5, 0), wood, 0.014)
		kit.ball("wood", 0.052, Vector3(side * (length / 2.0 - 0.02), 1.04, 0), wood)
	kit.commit(self)
	var node := CollisionShape3D.new()
	node.shape = BoxShape3D.new()
	node.shape.size = Vector3(length, 1.0, 0.06)
	node.position.y = 0.5
	add_child(node, false, Node.INTERNAL_MODE_BACK)
