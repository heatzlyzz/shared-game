@tool
extends "res://world/lib/piece.gd"
## Upright piano with an open keyboard and candle arms, 1.22 m tall.


func _build() -> void:
	var w := 1.42
	kit.box("wood", Vector3(w - 0.01, 1.18, 0.3), Vector3(0, 0.61, 0.15), DARK_WOOD, 0.01)
	kit.box("wood", Vector3(w + 0.05, 0.035, 0.36), Vector3(0, 1.2025, 0.17), DARK_WOOD, 0.012)
	for side: float in [-1.0, 1.0]:
		kit.box("wood", Vector3(0.05, 0.72, 0.36), Vector3((w / 2 - 0.025) * side, 0.36, 0.4), DARK_WOOD, 0.015)
		kit.box("wood", Vector3(0.058, 0.16, 0.32), Vector3((w / 2 - 0.025) * side, 0.74, 0.42), DARK_WOOD, 0.03)
		kit.box("wood", Vector3(0.52, 0.32, 0.012), Vector3(0.34 * side, 0.96, 0.302), WALNUT, 0.005)
		kit.rod("metal", Vector3(0.6 * side, 0.98, 0.3), Vector3(0.6 * side, 0.98, 0.4), 0.007, BRASS)
		candle(Vector3(0.6 * side, 0.985, 0.4), 0.09)
	kit.box("wood", Vector3(w - 0.08, 0.5, 0.012), Vector3(0, 0.33, 0.302), WALNUT, 0.005)
	kit.box("wood", Vector3(w - 0.08, 0.06, 0.28), Vector3(0, 0.66, 0.42), DARK_WOOD, 0.01)
	kit.box("fabric", Vector3(w - 0.12, 0.004, 0.02), Vector3(0, 0.71, 0.34), Color("7d2e2a"), 0.0)
	var keys := 42
	var step := (w - 0.12) / keys
	for i in keys:
		var x := -(w - 0.12) / 2 + step * (i + 0.5)
		kit.box("paint", Vector3(step - 0.002, 0.018, 0.15), Vector3(x, 0.7, 0.44), Color("ece2cc"), 0.003)
		if i % 7 in [0, 1, 3, 4, 5]:
			kit.box("gloss", Vector3(step * 0.5, 0.014, 0.09), Vector3(x + step / 2, 0.715, 0.4), Color("121114"), 0.003)
	kit.box("wood", Vector3(0.5, 0.02, 0.03), Vector3(0, 0.82, 0.32), OAK, 0.005)
	for x: float in [-0.11, 0.11]:
		kit.box("paper", Vector3(0.21, 0.27, 0.004), Vector3(x, 0.965, 0.322), Color("e8dfca"), 0.0)
		for i in 5:
			kit.box("paint", Vector3(0.17, 0.008, 0.002), Vector3(x, 0.87 + 0.045 * i, 0.3245), Color("6b6256"), 0.0)
	for x: float in [-0.07, 0.07]:
		kit.box("metal", Vector3(0.05, 0.012, 0.09), Vector3(x, 0.06, 0.34), BRASS, 0.005)
