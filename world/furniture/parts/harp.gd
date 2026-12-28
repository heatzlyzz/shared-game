@tool
extends "res://world/lib/piece.gd"
## A golden harp, 1.6 high.


func _build() -> void:
	kit.box("metal", Vector3(0.34, 0.08, 0.5), Vector3(0, 0.04, 0.02), BRASS, 0.03)
	kit.rod("metal", Vector3(0, 0.08, 0.24), Vector3(0, 1.52, 0.38), 0.035, BRASS, 16)
	kit.rod("wood", Vector3(0, 0.1, 0.12), Vector3(0, 1.3, -0.42), 0.06, WALNUT, 16)
	var last := Vector3(0, 1.3, -0.42)
	for i in range(1, 13):
		var t := i / 12.0
		var at := Vector3(0, lerpf(1.3, 1.52, t) - 0.11 * sin(t * PI) + 0.05 * sin(t * TAU), lerpf(-0.42, 0.38, t))
		kit.rod("metal", last, at, 0.032, BRASS, 12)
		last = at
	kit.ball("metal", 0.06, Vector3(0, 1.54, 0.39), BRASS)
	for i in 12:
		var t := (i + 1) / 13.0
		var low := Vector3(0, lerpf(1.24, 0.22, t), lerpf(-0.38, 0.08, t))
		kit.rod("metal", low, Vector3(0, lerpf(1.3, 1.5, t) - 0.11 * sin(t * PI) + 0.05 * sin(t * TAU), lerpf(-0.4, 0.36, t)), 0.0035, [CREAM, CREAM, Color("d8453e")][i % 3], 5)
