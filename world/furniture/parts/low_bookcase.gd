@tool
extends "res://world/lib/piece.gd"
## Waist-high bookcase, 1.1 wide and 0.95 tall. Good crouching cover.


func _build() -> void:
	var w := 1.1
	var d := 0.36
	kit.box("wood", Vector3(w - 0.04, 0.88, 0.02), Vector3(0, 0.47, -d / 2 + 0.013), DARK_WOOD, 0.0)
	for i in 3:
		kit.box("wood", Vector3(0.3, 0.74, 0.012), Vector3((i - 1) * 0.35, 0.48, -d / 2 - 0.002), OAK, 0.005)
	for side: float in [-1.0, 1.0]:
		kit.box("wood", Vector3(0.04, 0.92, d), Vector3((w / 2 - 0.02) * side, 0.46, 0), WALNUT, 0.006)
	kit.box("wood", Vector3(w + 0.04, 0.035, d + 0.03), Vector3(0, 0.9325, 0), OAK, 0.012)
	kit.box("wood", Vector3(w - 0.012, 0.08, d - 0.02), Vector3(0, 0.04, 0), WALNUT, 0.006)
	kit.box("wood", Vector3(w - 0.06, 0.025, d - 0.01), Vector3(0, 0.485, 0), WALNUT, 0.004)
	books(-0.5, 0.3, 0.08, 0.15, 0.35, 21)
	books(-0.5, 0.5, 0.4975, 0.15, 0.36, 25)
