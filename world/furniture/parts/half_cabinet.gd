@tool
extends "res://world/lib/piece.gd"
## Waist-high cupboard, 0.95 m tall. Works against a wall or as a divider to hide behind.

@export var width := 1.3
@export var color := Color("dcd6cb")
@export var top := Color("a06a3c")


func _build() -> void:
	kit.box("paint", Vector3(width, 0.92, 0.32), Vector3(0, 0.46, 0), color, 0.008)
	kit.box("wood", Vector3(width + 0.04, 0.035, 0.37), Vector3(0, 0.9325, 0), top, 0.012)
	kit.box("paint", Vector3(width + 0.02, 0.1, 0.34), Vector3(0, 0.05, 0), color, 0.008)
	var n := maxi(2, roundi(width / 0.45))
	for face: float in [-1.0, 1.0]:
		for i in n:
			var x := (i - (n - 1) * 0.5) * width / n
			kit.box("paint", Vector3(width / n - 0.03, 0.74, 0.016), Vector3(x, 0.51, 0.16 * face), color, 0.006)
			kit.box("paint", Vector3(width / n - 0.13, 0.63, 0.012), Vector3(x, 0.51, 0.168 * face), color.darkened(0.12), 0.004)
			if face > 0.0:
				kit.ball("metal", 0.013, Vector3(x + (width / n / 2 - 0.045) * (1 if i % 2 == 0 else -1), 0.62, 0.18), BRASS)
