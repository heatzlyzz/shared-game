@tool
extends "res://world/lib/joke.gd"
## Lost and found, and staying the weekend. 1.0 high.


func _build() -> void:
	kit.box("leather", Vector3(0.9, 0.28, 0.6), Vector3(0, 0.16, 0), Color("a8643a"), 0.03)
	kit.box("fabric", Vector3(0.8, 0.02, 0.5), Vector3(0, 0.302, 0), Color("e2c98a"), 0.0)
	for x: float in [-0.42, 0.42]:
		for z: float in [-0.27, 0.27]:
			kit.box("metal", Vector3(0.09, 0.09, 0.09), Vector3(x, 0.07, z), BRASS, 0.02)
	for x: float in [-0.27, 0.27]:
		kit.box("leather", Vector3(0.06, 0.29, 0.615), Vector3(x, 0.16, 0), WALNUT, 0.008)
	group(Vector3(0, 0.3, -0.3), Vector3(-100, 0, 0), 1.0, func():
		kit.box("leather", Vector3(0.9, 0.12, 0.6), Vector3(0, 0.03, 0.3), Color("a8643a"), 0.03)
		kit.box("fabric", Vector3(0.8, 0.012, 0.5), Vector3(0, 0.09 - 0.12, 0.3), Color("e2c98a"), 0.0))
	for i in 4: # stickers
		kit.box("paper", Vector3(0.13, 0.09, 0.006), Vector3([-0.16, 0.02, 0.16, -0.38][i], [0.2, 0.12, 0.2, 0.19][i], 0.303), [YELLOW, Color("8ac4e8"), PINK, GREEN][i], 0.0, Vector3(0, 0, [8, -12, 5, -6][i]))
	words("MARS", Vector3(-0.16, 0.2, 0.3075), 0.035, IRON, Vector3(0, 0, 8))
	words("OSLO", Vector3(0.02, 0.12, 0.3075), 0.035, IRON, Vector3(0, 0, -12))
	words("MOON", Vector3(0.16, 0.2, 0.3075), 0.035, IRON, Vector3(0, 0, 5))
	var skin := Color("8fcf5a")
	group(Vector3(0.02, 0.3, -0.02), Vector3(0, 6, 0), 1.0, func():
		kit.lathe("gloss", PackedVector2Array([Vector2(0, 0), Vector2(0.16, 0.01), Vector2(0.17, 0.08), Vector2(0.11, 0.2), Vector2(0, 0.24)]), Vector3.ZERO, skin, 18)
		kit.box("fabric", Vector3(0.36, 0.08, 0.34), Vector3(0, 0.05, 0), Color("e8604f"), 0.036)
		for k in 5:
			kit.box("fabric", Vector3(0.04, 0.083, 0.343), Vector3(-0.14 + k * 0.07, 0.05, 0), Color("f6d8a0"), 0.036)
		kit.box("gloss", Vector3(0.38, 0.27, 0.28), Vector3(0, 0.34, 0), skin, 0.12)
		eyes(Vector3(0, 0.38, 0.135), 0.0001, 0.075)
		kit.box("paint", Vector3(0.13, 0.02, 0.02), Vector3(0, 0.27, 0.136), Color("2f5a2a"), 0.008)
		kit.box("gloss", Vector3(0.022, 0.026, 0.012), Vector3(0.03, 0.262, 0.146), CREAM, 0.003)
		for x: float in [-1.0, 1.0]:
			kit.rod("gloss", Vector3(x * 0.09, 0.45, 0), Vector3(x * 0.15, 0.58, 0), 0.012, skin, 8)
			kit.ball("glow", 0.028, Vector3(x * 0.15, 0.59, 0), Color(1.0, 0.85, 0.4), Vector3.ONE, 10)
		# one arm waves, the other holds a toothbrush
		kit.rod("gloss", Vector3(-0.13, 0.17, 0.02), Vector3(-0.33, 0.33, 0.05), 0.026, skin, 10)
		for k in 3:
			kit.rod("gloss", Vector3(-0.33, 0.33, 0.05), Vector3(-0.4 + k * 0.045, 0.41, 0.05), 0.014, skin, 8)
		kit.rod("gloss", Vector3(0.13, 0.17, 0.02), Vector3(0.28, 0.2, 0.14), 0.026, skin, 10)
		kit.rod("gloss", Vector3(0.28, 0.1, 0.15), Vector3(0.3, 0.36, 0.15), 0.01, PINK, 8)
		kit.box("plaster", Vector3(0.03, 0.06, 0.03), Vector3(0.285, 0.34, 0.165), Color("f6f6f0"), 0.005))
	sign_board("DAY 3. STILL\nNO ROOM SERVICE", Vector3(0.0, 0.03, 0.42), Vector2(0.46, 0.15), 0.05, Vector3(-62, 0, -4))
