@tool
extends "res://world/lib/piece.gd"
## Banded trunk, 1.1 wide. Lid top at y = 0.45.

@export var color := Color("4f6d6a")


func _build() -> void:
	var w := 1.1
	kit.box("paint", Vector3(w, 0.32, 0.42), Vector3(0, 0.19, 0), color, 0.012)
	kit.box("wood", Vector3(w + 0.03, 0.09, 0.45), Vector3(0, 0.405, 0), OAK, 0.02)
	kit.box("wood", Vector3(w + 0.02, 0.05, 0.44), Vector3(0, 0.03, 0), OAK, 0.008)
	for x: float in [-w * 0.32, w * 0.32]:
		kit.box("metal", Vector3(0.045, 0.456, 0.456), Vector3(x, 0.228, 0), BRASS.darkened(0.25), 0.003)
	kit.box("metal", Vector3(0.09, 0.1, 0.012), Vector3(0, 0.35, 0.224), BRASS, 0.004)
