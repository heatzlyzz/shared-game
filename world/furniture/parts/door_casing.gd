@tool
extends "res://world/lib/piece.gd"
## Moulding around the front door, plus the doormat. Origin on the floor in the middle.

@export var width := 0.97
@export var height := 2.12
## Dark panel behind a door that never opens.
@export var backing := true


func _build() -> void:
	var trim := Color("e2d7c2")
	for side: float in [-1.0, 1.0]:
		kit.box("paint", Vector3(0.09, height, 0.07), Vector3((width / 2 + 0.045) * side, height / 2, 0.035), trim, 0.012)
	kit.box("paint", Vector3(width + 0.22, 0.13, 0.08), Vector3(0, height + 0.055, 0.04), trim, 0.014)
	if backing:
		kit.box("paint", Vector3(width, height, 0.01), Vector3(0, height / 2, 0.005), IRON, 0.0)
	kit.box("fabric", Vector3(0.8, 0.022, 0.48), Vector3(0, 0.011, 0.42), Color("6e5433"), 0.004)
	kit.box("fabric", Vector3(0.7, 0.026, 0.38), Vector3(0, 0.013, 0.42), Color("8f7147"), 0.004)
