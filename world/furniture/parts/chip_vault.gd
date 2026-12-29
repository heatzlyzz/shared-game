@tool
extends "res://world/lib/joke.gd"
## The safe is open. The last potato chip is not for sale. 1.5 high.


func _build() -> void:
	kit.box("metal", Vector3(0.8, 0.95, 0.62), Vector3(0, 0.53, 0), Color("4b4a5e"), 0.03)
	for x: float in [-0.32, 0.32]:
		for z: float in [-0.23, 0.23]:
			kit.box("metal", Vector3(0.12, 0.07, 0.12), Vector3(x, 0.035, z), GOLD, 0.015)
	kit.box("paint", Vector3(0.64, 0.78, 0.02), Vector3(0, 0.53, 0.305), Color("1d1b26"), 0.004)
	# bags of money that nobody bothers to lock up
	for i in 3:
		kit.lathe("cloth", PackedVector2Array([Vector2(0, 0), Vector2(0.1, 0), Vector2(0.125, 0.06), Vector2(0.1, 0.15), Vector2(0.035, 0.2), Vector2(0.06, 0.25), Vector2(0, 0.24)]), Vector3([-0.3, -0.06, 0.52][i], 0, [0.46, 0.5, 0.34][i]), Color("c9a870"), 16)
		words("$", Vector3([-0.3, -0.06, 0.52][i], 0.085, [0.588, 0.628, 0.468][i]), 0.1, GREEN.darkened(0.3))
	# door
	group(Vector3(0.4, 0.53, 0.31), Vector3(0, 112, 0), 1.0, func():
		kit.box("metal", Vector3(0.7, 0.86, 0.08), Vector3(-0.35, 0, 0.04), Color("5d5c72"), 0.02)
		kit.box("metal", Vector3(0.56, 0.7, 0.012), Vector3(-0.35, 0, 0.084), GOLD, 0.006)
		kit.box("metal", Vector3(0.52, 0.66, 0.012), Vector3(-0.35, 0, 0.09), Color("4b4a5e"), 0.006)
		for y: float in [-0.27, 0.0, 0.27]: # bolts on the inside
			kit.rod("metal", Vector3(-0.66, y, -0.02), Vector3(-0.42, y, -0.02), 0.022, GOLD, 10)
			kit.box("metal", Vector3(0.09, 0.08, 0.04), Vector3(-0.5, y, -0.015), IRON, 0.01)
		kit.cylinder("metal", 0.09, 0.08, 0.05, Vector3(-0.42, 0.12, 0.09), GOLD, 20, Vector3(90, 0, 0))
		for i in 5:
			var a := i * TAU / 5.0
			kit.rod("metal", Vector3(-0.35, -0.13, 0.13), Vector3(-0.35 + cos(a) * 0.13, -0.13 + sin(a) * 0.13, 0.13), 0.013, GOLD, 8)
			kit.ball("metal", 0.022, Vector3(-0.35 + cos(a) * 0.13, -0.13 + sin(a) * 0.13, 0.13), GOLD, Vector3.ONE, 8))
	# on top, under glass, on a cushion: the chip
	kit.box("metal", Vector3(0.44, 0.035, 0.44), Vector3(-0.08, 1.02, 0), GOLD, 0.012)
	kit.pillow(Vector2(0.34, 0.34), 0.13, Vector3(-0.08, 1.08, 0), Color("7a3aa8"), Vector3(-90, 0, 0))
	for x: float in [-0.17, 0.17]:
		for z: float in [-0.17, 0.17]:
			kit.ball("metal", 0.02, Vector3(-0.08 + x, 1.08, z), GOLD, Vector3.ONE, 8)
	kit.sheet("gloss", 8, 8, func(u: float, v: float) -> Vector3:
		var a := (u * 2.0 - 1.0)
		var b := (v * 2.0 - 1.0) * sqrt(maxf(0.0, 1.0 - a * a * 0.98))
		return Vector3(a * 0.13, (a * a - b * b) * 0.045, b * 0.1), Color("f2c04a"), Transform3D(Basis.from_euler(Vector3(0.5, 0.4, 0)), Vector3(-0.08, 1.24, 0)))
	kit.sheet("gloss", 8, 8, func(u: float, v: float) -> Vector3:
		var a := (1.0 - u * 2.0)
		var b := (v * 2.0 - 1.0) * sqrt(maxf(0.0, 1.0 - a * a * 0.98))
		return Vector3(a * 0.13, (a * a - b * b) * 0.045, b * 0.1), Color("dba038"), Transform3D(Basis.from_euler(Vector3(0.5, 0.4, 0)), Vector3(-0.08, 1.24, 0)))
	kit.box("glass", Vector3(0.38, 0.4, 0.38), Vector3(-0.08, 1.24, 0), Color(0.75, 0.9, 1.0, 0.18), 0.0)
	for x: float in [-0.19, 0.19]:
		for z: float in [-0.19, 0.19]:
			kit.box("metal", Vector3(0.018, 0.41, 0.018), Vector3(-0.08 + x, 1.24, z), GOLD, 0.004)
	kit.box("metal", Vector3(0.42, 0.025, 0.42), Vector3(-0.08, 1.455, 0), GOLD, 0.01)
	sign_board("THE LAST CHIP", Vector3(-0.08, 0.95, 0.33), Vector2(0.5, 0.11), 0.065, Vector3(-4, 0, 2))
