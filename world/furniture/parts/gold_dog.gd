@tool
extends "res://world/lib/joke.gd"
## Sir Woofs, life size, in case anybody forgets who is in charge. 1.55 high.


func _build() -> void:
	kit.box("stone", Vector3(0.8, 0.1, 0.8), Vector3(0, 0.05, 0), Color("cfc6d8"), 0.015)
	kit.box("stone", Vector3(0.64, 0.42, 0.64), Vector3(0, 0.3, 0), Color("e2dbe8"), 0.012)
	kit.box("stone", Vector3(0.74, 0.07, 0.74), Vector3(0, 0.54, 0), Color("cfc6d8"), 0.015)
	kit.box("metal", Vector3(0.5, 0.2, 0.02), Vector3(0, 0.31, 0.325), GOLD, 0.008)
	words("SIR WOOFS\nBEST BOY 9 YEARS\nIN A ROW", Vector3(0, 0.31, 0.3365), 0.043, DARK_WOOD)
	group(Vector3(0, 0.575, 0), Vector3(0, 8, 0), 1.0, func():
		kit.lathe("metal", PackedVector2Array([Vector2(0, 0), Vector2(0.2, 0.02), Vector2(0.22, 0.14), Vector2(0.17, 0.32), Vector2(0.12, 0.44), Vector2(0, 0.47)]), Vector3(0, 0, -0.06), GOLD, 20, Vector3(6, 0, 0))
		for x: float in [-1.0, 1.0]:
			kit.rod("metal", Vector3(x * 0.1, 0.33, 0.06), Vector3(x * 0.115, 0.04, 0.17), 0.052, GOLD, 12)
			kit.box("metal", Vector3(0.11, 0.06, 0.15), Vector3(x * 0.115, 0.03, 0.2), GOLD, 0.025)
			kit.box("metal", Vector3(0.12, 0.08, 0.26), Vector3(x * 0.2, 0.04, 0.05), GOLD, 0.035, Vector3(0, x * 14.0, 0))
			kit.box("metal", Vector3(0.05, 0.24, 0.13), Vector3(x * 0.175, 0.58, 0.02), GOLD.darkened(0.15), 0.024, Vector3(0, 0, x * 13.0))
		kit.box("metal", Vector3(0.29, 0.27, 0.27), Vector3(0, 0.6, 0.02), GOLD, 0.1)
		kit.box("metal", Vector3(0.17, 0.12, 0.17), Vector3(0, 0.545, 0.17), GOLD.lightened(0.12), 0.05)
		kit.box("gloss", Vector3(0.08, 0.05, 0.05), Vector3(0, 0.6, 0.255), IRON, 0.02)
		kit.box("gloss", Vector3(0.06, 0.07, 0.015), Vector3(0.02, 0.475, 0.215), PINK, 0.007, Vector3(-16, 0, 6))
		eyes(Vector3(0, 0.655, 0.15), 0.065, 0.032)
		kit.lathe("fabric", PackedVector2Array([Vector2(0.145, 0), Vector2(0.16, 0.02), Vector2(0.145, 0.05)]), Vector3(0, 0.42, -0.02), Color("7a3aa8"), 20)
		kit.ball("gloss", 0.035, Vector3(0, 0.405, 0.15), RED, Vector3(1, 1.2, 0.6), 10)
		for i in 5:
			var a := -0.7 + i * 0.35
			kit.box("gloss", Vector3(0.03, 0.09, 0.012), Vector3(sin(a) * 0.09, 0.78, -0.02 + cos(a) * 0.09), Color("fff0b0"), 0.005, Vector3(0, rad_to_deg(a), 0)))
	# visitors leave presents
	kit.box("gloss", Vector3(0.18, 0.045, 0.045), Vector3(-0.42, 0.13, 0.25), CREAM, 0.018, Vector3(0, 35, 0))
	group(Vector3(0.36, 0.1, 0.33), Vector3(0, -20, 0), 0.8, duck)
