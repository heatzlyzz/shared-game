@tool
extends "res://world/lib/piece.gd"
## Coat of arms with two crossed swords.

@export var field := Color("7d2f4a")


func _build() -> void:
	for s: float in [-1.0, 1.0]:
		var way := Vector3(s * 0.6, 0.8, 0).normalized()
		kit.box("metal", Vector3(0.036, 0.62, 0.01), Vector3(s * 0.04, 0.06, 0.02), Color("c4ced6"), 0.004, Vector3(0, 0, -s * 37))
		kit.rod("metal", way * -0.28 + Vector3(-s * 0.08, 0, 0.02) + Vector3(-0.05, -s * 0.0, 0), way * -0.28 + Vector3(-s * 0.08, 0, 0.02) + Vector3(0.05, 0, 0), 0.012, BRASS, 8)
		kit.ball("metal", 0.02, way * -0.38 + Vector3(-s * 0.02, 0, 0.02), BRASS)
	var shape := func(grow: float, z: float, bulge: float) -> Callable:
		return func(u: float, v: float) -> Vector3:
			var w := (0.21 + grow) * (1.0 if v < 0.5 else sqrt(maxf(0.0, 1.0 - pow((v - 0.5) * 2.0, 2.2))))
			return Vector3((u - 0.5) * 2.0 * w, 0.24 + grow - v * (0.52 + 2.0 * grow), z + bulge * (1.0 - pow((u - 0.5) * 2.0, 2.0)))
	kit.sheet("metal", 16, 20, shape.call(0.02, 0.03, 0.04), BRASS)
	kit.sheet("paint", 16, 20, shape.call(0.0, 0.036, 0.045), field)
	kit.box("metal", Vector3(0.05, 0.4, 0.01), Vector3(0, 0.02, 0.085), BRASS, 0.004)
	kit.box("metal", Vector3(0.36, 0.05, 0.01), Vector3(0, 0.08, 0.066), BRASS, 0.004)
