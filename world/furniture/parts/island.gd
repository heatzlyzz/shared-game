@tool
extends "res://world/lib/piece.gd"
## Kitchen island, 1.5 x 0.75, butcher-block top at y = 0.92. Good crouching cover.

@export var color := Color("33505a")


func _build() -> void:
	kit.box("paint", Vector3(1.36, 0.78, 0.6), Vector3(0, 0.49, 0), color, 0.006)
	kit.box("paint", Vector3(1.28, 0.1, 0.52), Vector3(0, 0.05, 0), IRON, 0.0)
	# A butcher block of five glued boards.
	for i in 5:
		kit.box("wood", Vector3(1.5, 0.05, 0.1505), Vector3(0, 0.895, (i - 2) * 0.1498), OAK.lightened([0.0, 0.08, 0.02, 0.1, 0.04][i]), 0.004)
	for side: float in [-1.0, 1.0]:
		for i in 3:
			var x := (i - 1) * 0.45
			_door(Vector3(x, 0.49, 0.3 * side), Vector2(0.42, 0.68), side, side if i < 2 else -side)
		kit.rod("metal", Vector3(0.72 * side, 0.78, -0.22), Vector3(0.72 * side, 0.78, 0.22), 0.009, BRASS)
	kit.box("fabric", Vector3(0.012, 0.34, 0.24), Vector3(0.735, 0.62, 0.04), Color("d9c6a0"), 0.004)
	kit.box("fabric", Vector3(0.014, 0.03, 0.24), Vector3(0.735, 0.5, 0.04), Color("b5402f"), 0.002)

## A door made of a frame round a sunken panel, with two hinges and a knob. face is 1 or -1; knob is the side it is on.
func _door(at: Vector3, size: Vector2, face: float, knob: float) -> void:
	kit.box("paint", Vector3(size.x + 0.014, size.y + 0.014, 0.004), at, color.darkened(0.55), 0.0)
	kit.box("paint", Vector3(size.x - 0.1, size.y - 0.1, 0.008), at + Vector3(0, 0, 0.004 * face), color.darkened(0.1), 0.002)
	for s: float in [-1.0, 1.0]:
		kit.box("paint", Vector3(0.056, size.y, 0.018), at + Vector3(s * (size.x * 0.5 - 0.028), 0, 0.009 * face), color, 0.005)
		kit.box("paint", Vector3(size.x - 0.112, 0.056, 0.0165), at + Vector3(0, s * (size.y * 0.5 - 0.028), 0.00825 * face), color.lightened(0.03), 0.005)
		kit.cylinder("metal", 0.0055, 0.0055, 0.055, at + Vector3(-knob * (size.x * 0.5 + 0.002), s * size.y * 0.34 - 0.0275, 0.017 * face), BRASS, 8)
	kit.box("paint", Vector3(size.x - 0.17, size.y - 0.17, 0.006), at + Vector3(0, 0, 0.009 * face), color.lightened(0.04), 0.003)
	kit.cylinder("metal", 0.017, 0.015, 0.003, at + Vector3(knob * (size.x * 0.5 - 0.028), size.y * 0.16, 0.0178 * face), BRASS, 14, Vector3(90 * face, 0, 0))
	kit.ball("metal", 0.0125, at + Vector3(knob * (size.x * 0.5 - 0.028), size.y * 0.16, 0.0265 * face), BRASS, Vector3(1, 1, 0.75))
