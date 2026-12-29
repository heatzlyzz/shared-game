@tool
extends "res://world/lib/joke.gd"
## In an igloo the fridge has to heat things up. 1.65 high.


func _build() -> void:
	kit.box("paint", Vector3(0.72, 1.5, 0.6), Vector3(0, 0.82, 0), Color("d8574a"), 0.05)
	for x: float in [-0.28, 0.28]:
		for z: float in [-0.22, 0.22]:
			kit.box("metal", Vector3(0.08, 0.08, 0.08), Vector3(x, 0.04, z), IRON, 0.02)
	kit.box("glow", Vector3(0.56, 0.78, 0.01), Vector3(0, 0.96, 0.299), Color(1.0, 0.62, 0.26), 0.0)
	for i in 4:
		kit.box("metal", Vector3(0.6, 0.02, 0.03), Vector3(0, 0.6 + i * 0.25, 0.312), Color("b9bec4"), 0.004)
	for x: float in [-0.3, 0.3]:
		kit.box("paint", Vector3(0.06, 0.86, 0.05), Vector3(x, 0.96, 0.31), Color("f2e2c0"), 0.015)
	for y: float in [0.55, 1.37]:
		kit.box("paint", Vector3(0.66, 0.06, 0.05), Vector3(0, y, 0.31), Color("f2e2c0"), 0.015)
	for i in 3: # socks and soup
		kit.lathe("gloss", PackedVector2Array([Vector2(0, 0), Vector2(0.055, 0), Vector2(0.085, 0.07), Vector2(0.08, 0.075), Vector2(0, 0.06)]), Vector3(-0.17 + (i % 2) * 0.33, 0.61 + (0.25 if i == 2 else 0.0), 0.33), [TEAL, YELLOW, CREAM][i], 14)
	for i in 3:
		group(Vector3(-0.05 + i * 0.12, 1.01, 0.345), Vector3(0, 0, [6, -5, 9][i]), 1.0, func():
			kit.box("fabric", Vector3(0.06, 0.15, 0.03), Vector3(0, 0, 0), [RED, BLUE, GREEN][i], 0.013)
			kit.box("fabric", Vector3(0.1, 0.055, 0.032), Vector3(0.02, -0.085, 0), [RED, BLUE, GREEN][i], 0.014)
			kit.box("fabric", Vector3(0.064, 0.03, 0.034), Vector3(0, 0.055, 0), CREAM, 0.012))
	kit.box("metal", Vector3(0.03, 0.3, 0.04), Vector3(0.33, 0.96, 0.36), Color("b9bec4"), 0.014)
	sign_board("KEEP WARM", Vector3(0, 0.33, 0.31), Vector2(0.5, 0.17), 0.09, Vector3(0, 0, -2))
	kit.box("metal", Vector3(0.2, 0.2, 0.03), Vector3(0.17, 1.485, 0.295), CREAM, 0.05)
	kit.rod("paint", Vector3(0.17, 1.485, 0.315), Vector3(0.225, 1.53, 0.315), 0.007, RED, 6)
	# haddock sleeps on top, the best place in the house
	kit.box("wood", Vector3(0.5, 0.05, 0.4), Vector3(-0.05, 1.595, 0), OAK, 0.014)
	kit.pillow(Vector2(0.44, 0.34), 0.12, Vector3(-0.05, 1.65, 0), Color("7fb8c4"), Vector3(-90, 0, 0))
