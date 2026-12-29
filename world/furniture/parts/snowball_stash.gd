@tool
extends "res://world/lib/joke.gd"
## Gudrun says she is only collecting them. 0.95 high.


func _build() -> void:
	for z: float in [-0.3, 0.3]:
		for i in 2:
			kit.box("wood", Vector3(0.9, 0.15, 0.03), Vector3(0, 0.12 + i * 0.17, z), Color("a88a68"), 0.008)
	for x: float in [-0.44, 0.44]:
		for i in 2:
			kit.box("wood", Vector3(0.03, 0.15, 0.6), Vector3(x, 0.12 + i * 0.17, 0), Color("97795a"), 0.008)
		for z: float in [-0.27, 0.27]:
			kit.box("wood", Vector3(0.06, 0.4, 0.06), Vector3(x * 0.94, 0.2, z), WALNUT, 0.01)
	kit.box("fabric", Vector3(0.84, 0.26, 0.54), Vector3(0, 0.2, 0), Color("c9dbe8"), 0.02)
	var snow := Color("eaf4fa")
	for level in 3:
		for i in 4 - level:
			for k in 3 - level:
				var at := Vector3((i - (3 - level) / 2.0) * 0.2, 0.39 + level * 0.145, (k - (2 - level) / 2.0) * 0.185)
				kit.box("plaster", Vector3(0.185, 0.18, 0.185), at, snow.darkened(0.03 * ((i + k) % 3)), 0.078, Vector3(i * 31.0, k * 47.0, level * 20.0))
	# the top one has seen things
	group(Vector3(0.1, 0.79, 0), Vector3(0, 12, 0), 1.0, func():
		kit.box("plaster", Vector3(0.2, 0.19, 0.2), Vector3.ZERO, snow, 0.085)
		eyes(Vector3(0, 0.02, 0.096), 0.036, 0.022)
		kit.lathe("metal", PackedVector2Array([Vector2(0.13, 0), Vector2(0.135, 0.01), Vector2(0.11, 0.07), Vector2(0, 0.1)]), Vector3(0, 0.05, 0), Color("5f7a4a"), 16))
	# catapult made of a wooden spoon
	kit.box("wood", Vector3(0.2, 0.06, 0.34), Vector3(0.68, 0.03, 0.02), OAK, 0.012)
	kit.rod("wood", Vector3(0.58, 0.1, 0.08), Vector3(0.78, 0.1, 0.08), 0.02, WALNUT, 8)
	for x: float in [0.59, 0.77]:
		kit.box("wood", Vector3(0.025, 0.12, 0.06), Vector3(x, 0.09, 0.08), OAK, 0.008)
	kit.rod("wood", Vector3(0.68, 0.09, 0.13), Vector3(0.68, 0.42, -0.12), 0.014, Color("d9b070"), 8)
	kit.ball("wood", 0.075, Vector3(0.68, 0.46, -0.15), Color("d9b070"), Vector3(0.9, 1.1, 0.55), 12)
	kit.box("plaster", Vector3(0.12, 0.12, 0.12), Vector3(0.68, 0.48, -0.09), snow, 0.052)
	sign_board("NOT A WEAPON", Vector3(0, 0.21, 0.33), Vector2(0.6, 0.15), 0.08, Vector3(-3, 0, 2))
