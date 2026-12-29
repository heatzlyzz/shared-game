@tool
extends "res://world/lib/joke.gd"
## Everything Waffles ever stole, in a crate with his name on it. 0.95 high.


func _build() -> void:
	for z: float in [-0.33, 0.33]:
		for i in 3:
			kit.box("wood", Vector3(1.0, 0.13, 0.028), Vector3(0, 0.1 + i * 0.15, z), OAK if i % 2 else Color("b98a55"), 0.008, Vector3(0, 0, [1.2, -0.8, 0.5][i]))
	for x: float in [-0.49, 0.49]:
		for i in 3:
			kit.box("wood", Vector3(0.028, 0.13, 0.66), Vector3(x, 0.1 + i * 0.15, 0), OAK, 0.008)
		for z: float in [-0.3, 0.3]:
			kit.box("wood", Vector3(0.06, 0.52, 0.06), Vector3(x * 0.93, 0.26, z), WALNUT, 0.01)
	kit.box("fabric", Vector3(0.94, 0.3, 0.6), Vector3(0, 0.22, 0), Color("8a5a7a"), 0.05)
	var colors: Array[Color] = [YELLOW, PINK, Color("7fc4cf"), Color("a9d86a"), YELLOW, Color("f2a24a"), YELLOW]
	for i in 7:
		var a := i * 2.4
		group(Vector3(cos(a) * 0.3, 0.36 + (0.1 if i % 2 else 0.0), sin(a) * 0.16), Vector3([0, 24, -20, 8, 150, -14, 0][i], i * 70.0, [0, 14, 22, -30, 0, 18, -12][i]), 1.0, duck.bind(colors[i]))
	group(Vector3(0.02, 0.56, 0), Vector3(0, 12, -6), 1.35, duck)
	for bone: Array in [[Vector3(-0.32, 0.6, 0.1), 40.0, CREAM], [Vector3(0.34, 0.58, -0.02), -55.0, PINK]]:
		group(bone[0], Vector3(0, 20, bone[1]), 1.0, func():
			kit.box("gloss", Vector3(0.26, 0.055, 0.055), Vector3.ZERO, bone[2], 0.024)
			for x: float in [-0.14, 0.14]:
				for y: float in [-0.034, 0.034]:
					kit.ball("gloss", 0.046, Vector3(x, y, 0), bone[2], Vector3.ONE, 12))
	# a slipper that is not his
	group(Vector3(0.62, 0, 0.2), Vector3(0, -50, 0), 1.0, func():
		kit.box("fabric", Vector3(0.13, 0.035, 0.3), Vector3(0, 0.018, 0), Color("7a4a3a"), 0.015)
		kit.pillow(Vector2(0.15, 0.17), 0.12, Vector3(0, 0.07, 0.07), RED, Vector3(-68, 0, 0)))
	sign_board("WAFFLES' BANK", Vector3(0, 0.27, 0.36), Vector2(0.62, 0.17), 0.075, Vector3(-3, 0, -3))
