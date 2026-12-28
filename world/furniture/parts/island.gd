@tool
extends "res://world/lib/piece.gd"
## Kitchen island, 1.5 x 0.75, butcher-block top at y = 0.92. Good crouching cover.

@export var color := Color("33505a")


func _build() -> void:
	kit.box("paint", Vector3(1.36, 0.78, 0.6), Vector3(0, 0.49, 0), color, 0.006)
	kit.box("paint", Vector3(1.28, 0.1, 0.52), Vector3(0, 0.05, 0), IRON, 0.0)
	kit.box("wood", Vector3(1.5, 0.05, 0.75), Vector3(0, 0.895, 0), OAK, 0.014)
	for side: float in [-1.0, 1.0]:
		for i in 3:
			var x := (i - 1) * 0.45
			kit.box("paint", Vector3(0.42, 0.68, 0.02), Vector3(x, 0.49, 0.3 * side), color, 0.006)
			kit.box("paint", Vector3(0.32, 0.58, 0.01), Vector3(x, 0.49, 0.31 * side), color.darkened(0.15), 0.004)
			kit.ball("metal", 0.014, Vector3(x + 0.18, 0.7, 0.32 * side), BRASS)
		kit.rod("metal", Vector3(0.72 * side, 0.78, -0.22), Vector3(0.72 * side, 0.78, 0.22), 0.009, BRASS)
	kit.box("fabric", Vector3(0.012, 0.34, 0.24), Vector3(0.735, 0.62, 0.04), Color("d9c6a0"), 0.004)
	kit.box("fabric", Vector3(0.014, 0.03, 0.24), Vector3(0.735, 0.5, 0.04), Color("b5402f"), 0.002)
