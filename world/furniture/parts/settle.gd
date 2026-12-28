@tool
extends "res://world/lib/piece.gd"
## Hall settle with a cushioned seat, 1.7 wide. Cushion top at y = 0.46.

@export var cushion := Color("a8503a")


func _build() -> void:
	var w := 1.7
	kit.box("wood", Vector3(w, 0.34, 0.4), Vector3(0, 0.21, 0.22), WALNUT, 0.01)
	kit.box("wood", Vector3(w, 0.62, 0.035), Vector3(0, 0.72, 0.03), WALNUT, 0.008)
	kit.box("wood", Vector3(w + 0.04, 0.05, 0.07), Vector3(0, 1.035, 0.035), OAK, 0.016)
	for i in 4:
		var x := (i - 1.5) * 0.405
		kit.box("wood", Vector3(0.34, 0.42, 0.014), Vector3(x, 0.75, 0.05), OAK, 0.006)
		kit.box("wood", Vector3(0.36, 0.23, 0.016), Vector3(x, 0.21, 0.42), OAK, 0.006)
	for side: float in [-1.0, 1.0]:
		kit.box("wood", Vector3(0.05, 0.66, 0.42), Vector3((w / 2 - 0.01) * side, 0.33, 0.22), WALNUT, 0.014)
		kit.box("wood", Vector3(0.075, 0.035, 0.45), Vector3((w / 2 - 0.01) * side, 0.67, 0.225), OAK, 0.014)
	kit.box("fabric", Vector3(w - 0.1, 0.09, 0.38), Vector3(0, 0.415, 0.235), cushion, 0.032)
