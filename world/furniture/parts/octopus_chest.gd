@tool
extends "res://world/lib/joke.gd"
## The treasure has a tenant, and he likes cocoa. 1.05 high.


func _build() -> void:
	kit.box("wood", Vector3(0.9, 0.4, 0.55), Vector3(0, 0.22, 0), Color("8a5230"), 0.02)
	for y: float in [0.06, 0.2, 0.34]:
		kit.box("wood", Vector3(0.88, 0.012, 0.562), Vector3(0, y, 0), DARK_WOOD, 0.0)
	for x: float in [-0.38, 0.0, 0.38]:
		kit.box("metal", Vector3(0.07, 0.43, 0.575), Vector3(x, 0.216, 0), BRASS, 0.008)
		for y: float in [0.08, 0.34]:
			kit.ball("metal", 0.015, Vector3(x, y, 0.29), GOLD, Vector3(1, 1, 0.6), 8)
	kit.box("metal", Vector3(0.14, 0.14, 0.03), Vector3(0, 0.33, 0.29), GOLD, 0.02)
	kit.box("paint", Vector3(0.02, 0.05, 0.01), Vector3(0, 0.32, 0.306), IRON, 0.004)
	# open lid
	group(Vector3(0, 0.43, -0.27), Vector3(-105, 0, 0), 1.0, func():
		for i in 5:
			var a := PI * (i + 0.5) / 5.0
			kit.box("wood", Vector3(0.9, 0.035, 0.18), Vector3(0, sin(a) * 0.17, 0.275 - cos(a) * 0.26), Color("8a5230"), 0.008, Vector3(rad_to_deg(PI / 2.0 - a) * -0.75, 0, 0))
		for x: float in [-0.44, 0.44]:
			kit.box("wood", Vector3(0.03, 0.13, 0.5), Vector3(x, 0.07, 0.27), Color("8a5230"), 0.01))
	for i in 34: # gold
		var a := i * 2.4
		kit.cylinder("metal", 0.035, 0.035, 0.01, Vector3(cos(a) * 0.36 * sqrt(i / 34.0) * 1.1, 0.42 + 0.03 * sin(i * 1.3), sin(a) * 0.2 * sqrt(i / 34.0) * 1.1), GOLD, 10, Vector3(sin(i * 3.0) * 40.0, 0, cos(i * 2.0) * 40.0))
	var skin := Color("d9685a")
	kit.lathe("gloss", PackedVector2Array([Vector2(0.2, 0), Vector2(0.17, 0.08), Vector2(0.15, 0.14), Vector2(0.2, 0.26), Vector2(0.2, 0.38), Vector2(0.13, 0.48), Vector2(0, 0.51)]), Vector3(0, 0.42, -0.02), skin, 20)
	eyes(Vector3(0, 0.62, 0.13), 0.075, 0.05)
	kit.box("paint", Vector3(0.09, 0.016, 0.02), Vector3(0.01, 0.53, 0.152), Color("7a2a26"), 0.006, Vector3(0, 0, 7))
	kit.lathe("fabric", PackedVector2Array([Vector2(0, 0), Vector2(0.15, 0), Vector2(0.17, 0.03), Vector2(0.15, 0.06), Vector2(0.18, 0.09), Vector2(0.17, 0.12), Vector2(0, 0.14)]), Vector3(0.03, 0.88, -0.02), Color("2c4a6e"), 18, Vector3(0, 0, -9))
	kit.box("gloss", Vector3(0.2, 0.012, 0.09), Vector3(0.02, 0.885, 0.14), IRON, 0.005, Vector3(8, 0, -9))
	kit.ball("metal", 0.025, Vector3(0.03, 0.95, 0.15), GOLD, Vector3(1, 1, 0.5), 10)
	var arms := [[Vector3(-0.12, 0.46, 0.12), Vector3(-0.34, 0.5, 0.26), Vector3(-0.38, 0.22, 0.36), Vector3(-0.28, 0.05, 0.42)], [Vector3(0.15, 0.48, 0.1), Vector3(0.36, 0.52, 0.2), Vector3(0.52, 0.62, 0.22), Vector3(0.5, 0.78, 0.22)], [Vector3(-0.16, 0.47, 0), Vector3(-0.42, 0.52, 0.02), Vector3(-0.56, 0.3, 0.05), Vector3(-0.58, 0.05, 0.16)], [Vector3(0.05, 0.46, 0.15), Vector3(0.14, 0.48, 0.32), Vector3(0.17, 0.25, 0.36), Vector3(0.28, 0.12, 0.38)]]
	for arm: Array in arms:
		var last: Vector3 = arm[0]
		for i in range(1, 13):
			var t := i / 12.0
			var next: Vector3 = arm[0].bezier_interpolate(arm[1], arm[2], arm[3], t)
			kit.rod("gloss", last, next, 0.05 * (1.08 - t * 0.7), skin, 9, 0.05 * (1.0 - t * 0.7))
			if i % 2:
				kit.ball("gloss", 0.017, next + Vector3(0, -0.02, 0.03 * (1.1 - t * 0.7)), Color("f2b8a4"), Vector3(1, 1, 0.6), 8)
			last = next
	kit.lathe("gloss", PackedVector2Array([Vector2(0, 0), Vector2(0.05, 0), Vector2(0.058, 0.01), Vector2(0.058, 0.12), Vector2(0.05, 0.12), Vector2(0.048, 0.1), Vector2(0, 0.1)]), Vector3(0.5, 0.79, 0.22), CREAM, 16)
	kit.ball("paint", 0.045, Vector3(0.5, 0.885, 0.22), Color("4a2a1c"), Vector3(1, 0.2, 1), 12)
	for i in 3:
		kit.box("fabric", Vector3(0.025, 0.02, 0.025), Vector3(0.485 + i * 0.016, 0.9, 0.205 + (i % 2) * 0.03), Color("f6f0e2"), 0.008, Vector3(0, i * 40.0, 10))
