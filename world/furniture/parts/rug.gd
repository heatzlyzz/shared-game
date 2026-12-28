@tool
extends "res://world/lib/piece.gd"
## Patterned rug with a fringe on the short ends, 0.012 m thick. No collision, so nobody trips.

@export var size := Vector2(3.4, 2.8)
@export var medallion := true
@export var border := Color("1f2b45")
@export var field := Color("78211f")
@export var accent := Color("b85c33")


func _build() -> void:
	var flat := func(u: float, v: float) -> Vector3:
		return Vector3((u - 0.5) * size.x, (v - 0.5) * size.y, 0)
	kit.sheet("rug", 2, 2, flat, Color.WHITE, MeshKit.turn(Vector3(0, 0.012, 0), Vector3(-90, 0, 0)))
	kit.box("fabric", Vector3(size.x, 0.011, size.y), Vector3(0, 0.0055, 0), field.darkened(0.2), 0.004)
	for side: float in [-1.0, 1.0]:
		var count := int(size.y * 40)
		for i in count:
			var z := (float(i) / (count - 1) - 0.5) * (size.y - 0.03)
			kit.box("fabric", Vector3(0.075, 0.004, 0.011), Vector3((size.x / 2 + 0.034) * side, 0.004, z), CREAM, 0.0,
					Vector3(0, sin(i * 7.3) * 9.0, 0))


func _finish(mesh: MeshInstance3D) -> void:
	mesh.set_instance_shader_parameter(&"rug_size", size)
	mesh.set_instance_shader_parameter(&"medallion", 1.0 if medallion else 0.0)
	mesh.set_instance_shader_parameter(&"field", field)
	mesh.set_instance_shader_parameter(&"navy", border)
	mesh.set_instance_shader_parameter(&"rust", accent)
