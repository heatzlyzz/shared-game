@tool
extends "res://world/lib/joke.gd"
## It goes off every night at nine. Gunther never learns. 1.7 high.


func _build() -> void:
	for i in 4:
		group(Vector3(0, 0.32, 0), Vector3(0, i * 90, 0), 1.0, func():
			kit.box("paint", Vector3(0.6, 0.58, 0.03), Vector3(0, 0, 0.29), [RED, YELLOW, TEAL, BLUE][i], 0.01)
			for x: float in [-0.29, 0.29]:
				kit.box("wood", Vector3(0.05, 0.64, 0.05), Vector3(x, 0, 0.29), Color("c99f67"), 0.012)
			for k in 8:
				var a := k * TAU / 8.0
				kit.box("paint", Vector3(0.09, 0.2, 0.012), Vector3(sin(a) * 0.09, cos(a) * 0.09, 0.309 + 0.003 * (k % 2)), CREAM if k % 2 else YELLOW, 0.004, Vector3(0, 0, -rad_to_deg(a)))
			kit.box("paint", Vector3(0.1, 0.1, 0.02), Vector3(0, 0, 0.316), RED, 0.03))
	kit.box("paint", Vector3(0.56, 0.02, 0.56), Vector3(0, 0.55, 0), Color("2b2430"), 0.0)
	group(Vector3(0, 0.64, -0.3), Vector3(-65, 0, 0), 1.0, func():
		kit.box("paint", Vector3(0.62, 0.035, 0.62), Vector3(0, 0, 0.31), GREEN, 0.01)
		kit.box("metal", Vector3(0.1, 0.05, 0.03), Vector3(0, 0, 0.63), BRASS, 0.01))
	kit.rod("metal", Vector3(0.31, 0.3, 0), Vector3(0.42, 0.3, 0), 0.016, BRASS, 8)
	kit.rod("metal", Vector3(0.42, 0.3, 0), Vector3(0.42, 0.43, 0.06), 0.014, BRASS, 8)
	kit.rod("wood", Vector3(0.42, 0.43, 0.06), Vector3(0.52, 0.43, 0.06), 0.026, RED, 10)
	# spring
	var last := Vector3(0.14, 0.56, 0)
	for i in range(1, 73):
		var a := i * TAU / 12.0
		var high := 0.56 + i * 0.0083
		var next := Vector3(cos(a) * 0.14 + sin((high - 0.56) * 3.0) * 0.1, high, sin(a) * 0.14)
		kit.rod("metal", last, next, 0.014, Color("b9bec4"), 6)
		last = next
	# a boxing glove, laced up
	group(Vector3(0.1, 1.16, 0), Vector3(0, 0, -7), 1.0, func():
		kit.cylinder("fabric", 0.115, 0.125, 0.13, Vector3(0, -0.02, 0), CREAM, 18)
		kit.box("fabric", Vector3(0.02, 0.09, 0.02), Vector3(0, 0.045, 0.125), RED, 0.006)
		kit.box("gloss", Vector3(0.36, 0.36, 0.3), Vector3(0, 0.29, 0), RED, 0.13)
		kit.box("gloss", Vector3(0.32, 0.17, 0.16), Vector3(0, 0.41, 0.1), RED.lightened(0.06), 0.075)
		kit.box("gloss", Vector3(0.13, 0.25, 0.15), Vector3(-0.2, 0.24, 0.05), RED.darkened(0.1), 0.06, Vector3(0, 0, 14))
		kit.box("fabric", Vector3(0.17, 0.1, 0.016), Vector3(0.03, 0.18, 0.146), CREAM, 0.006)
		for i in 3:
			for s: float in [-1.0, 1.0]:
				kit.rod("fabric", Vector3(0.03 - 0.05 * s, 0.15 + i * 0.025, 0.157), Vector3(0.03 + 0.05 * s, 0.17 + i * 0.025, 0.157), 0.0065, IRON, 6)
		kit.box("gloss", Vector3(0.3, 0.012, 0.012), Vector3(0, 0.33, 0.155), RED.darkened(0.3), 0.005))
	sign_board("CAREFUL: TESTED\nON GUNTHER", Vector3(-0.02, 0.1, 0.345), Vector2(0.44, 0.15), 0.053, Vector3(-5, 0, -2))
