@tool
extends "res://world/lib/joke.gd"
## Forty alarm clocks tried to wake Gus. 0.95 high.


func _build() -> void:
	kit.box("cloth", Vector3(0.78, 0.34, 0.56), Vector3(0, 0.18, 0), Color("c99a62"), 0.008)
	kit.box("paint", Vector3(0.72, 0.02, 0.5), Vector3(0, 0.35, 0), DARK_WOOD, 0.0)
	for x: float in [-1.0, 1.0]:
		kit.box("cloth", Vector3(0.2, 0.012, 0.56), Vector3(x * 0.47, 0.3, 0), Color("b98a55"), 0.003, Vector3(0, 0, x * -38.0))
	var paints: Array[Color] = [RED, TEAL, YELLOW, PINK, BLUE, GREEN, CREAM]
	for i in 7:
		var a := i * 2.4
		group(Vector3(cos(a) * 0.22, 0.42 + 0.07 * (i % 3), sin(a) * 0.12 + 0.04), Vector3([10, -20, 5, 25, -12, 0, 30][i], [20, -35, 5, 50, -10, 170, 0][i], [30, -50, 12, 80, -25, 60, -8][i]), 1.0, func():
			kit.cylinder("gloss", 0.11, 0.11, 0.09, Vector3(0, 0, -0.045), paints[i], 20, Vector3(90, 0, 0))
			kit.cylinder("paint", 0.092, 0.092, 0.006, Vector3(0, 0, 0.044), Color("f6f0e0"), 20, Vector3(90, 0, 0))
			for k in 12:
				var b := k * TAU / 12.0
				kit.box("paint", Vector3(0.006, 0.016, 0.003), Vector3(cos(b) * 0.078, sin(b) * 0.078, 0.0515), IRON, 0.0, Vector3(0, 0, rad_to_deg(b) - 90.0))
			kit.box("paint", Vector3(0.009, 0.06, 0.004), Vector3(0.018, 0.02, 0.053), IRON, 0.0, Vector3(0, 0, -40))
			kit.box("paint", Vector3(0.008, 0.075, 0.004), Vector3(-0.02, 0.026, 0.055), RED, 0.0, Vector3(0, 0, 38))
			for x: float in [-1.0, 1.0]:
				kit.ball("metal", 0.05, Vector3(x * 0.07, 0.115, 0), BRASS, Vector3(1, 0.75, 1), 12)
				kit.rod("metal", Vector3(x * 0.06, -0.09, 0), Vector3(x * 0.085, -0.14, 0), 0.012, BRASS, 8)
			if i % 2: # what is left of the spring
				for k in 14:
					var c := k * TAU / 7.0
					kit.rod("metal", Vector3(0.1 + k * 0.011, cos(c) * 0.026, sin(c) * 0.026), Vector3(0.111 + k * 0.011, cos(c + 0.9) * 0.026, sin(c + 0.9) * 0.026), 0.0045, Color("b9bec4"), 4))
	# the mallet
	group(Vector3(0.42, 0.02, 0.32), Vector3(0, 30, 16), 1.0, func():
		kit.rod("wood", Vector3(0, 0, 0), Vector3(0, 0.62, 0), 0.02, OAK, 10)
		kit.box("wood", Vector3(0.15, 0.17, 0.27), Vector3(0, 0.66, 0), Color("c99f67"), 0.03)
		for z: float in [-0.11, 0.11]:
			kit.box("metal", Vector3(0.156, 0.176, 0.025), Vector3(0, 0.66, z), BRASS, 0.03))
	sign_board("SNOOZED", Vector3(-0.06, 0.19, 0.29), Vector2(0.42, 0.15), 0.09, Vector3(0, 0, -4))
