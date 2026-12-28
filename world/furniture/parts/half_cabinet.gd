@tool
extends "res://world/lib/piece.gd"
## Waist-high cupboard, 0.95 m tall. Works against a wall or as a divider to hide behind.

@export var width := 1.3
@export var color := Color("dcd6cb")
@export var top := Color("a06a3c")


func _build() -> void:
	kit.box("paint", Vector3(width, 0.92, 0.312), Vector3(0, 0.46, 0), color, 0.008)
	kit.box("wood", Vector3(width + 0.04, 0.035, 0.37), Vector3(0, 0.9325, 0), top, 0.012)
	kit.box("paint", Vector3(width + 0.02, 0.1, 0.34), Vector3(0, 0.05, 0), color, 0.008)
	var n := maxi(2, roundi(width / 0.45))
	for face: float in [-1.0, 1.0]:
		for i in n:
			var x := (i - (n - 1) * 0.5) * width / n
			_door(Vector3(x, 0.51, 0.156 * face), Vector2(width / n - 0.03, 0.74), face, 1.0 if i % 2 == 0 else -1.0)
	kit.box("paint", Vector3(width + 0.012, 0.022, 0.332), Vector3(0, 0.904, 0), color.darkened(0.08), 0.006)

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
