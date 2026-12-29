@tool
extends "res://world/lib/joke.gd"
## Whoever sits here is always right. 1.75 high.


func _build() -> void:
	kit.box("wood", Vector3(1.05, 0.1, 0.95), Vector3(0, 0.05, 0.05), WALNUT, 0.02)
	kit.box("fabric", Vector3(0.95, 0.03, 0.85), Vector3(0, 0.115, 0.07), Color("7a2338"), 0.01)
	for x: float in [-0.33, 0.33]:
		for z: float in [-0.27, 0.27]:
			kit.lathe("metal", PackedVector2Array([Vector2(0.03, 0), Vector2(0.055, 0.03), Vector2(0.03, 0.08), Vector2(0.045, 0.22), Vector2(0.05, 0.3)]), Vector3(x, 0.12, z), GOLD, 12)
		kit.box("metal", Vector3(0.09, 0.07, 0.62), Vector3(x * 1.12, 0.72, 0.02), GOLD, 0.025)
		kit.rod("metal", Vector3(x * 1.12, 0.45, 0.24), Vector3(x * 1.12, 0.7, 0.28), 0.03, GOLD, 10)
		kit.rod("metal", Vector3(x * 1.12, 0.45, -0.26), Vector3(x * 1.18, 1.35, -0.33), 0.042, GOLD, 12)
		kit.ball("gloss", 0.055, Vector3(x * 1.12, 0.77, 0.33), Color("f0dfb8"), Vector3(0.9, 1.25, 0.9))
		kit.ball("metal", 0.065, Vector3(x * 1.18, 1.4, -0.33), GOLD, Vector3(0.85, 1.25, 0.85))
	kit.box("metal", Vector3(0.78, 0.08, 0.68), Vector3(0, 0.44, 0), GOLD, 0.02)
	kit.box("wood", Vector3(0.7, 0.86, 0.05), Vector3(0, 0.9, -0.31), WALNUT, 0.03, Vector3(-4, 0, 0))
	kit.pillow(Vector2(0.62, 0.78), 0.13, Vector3(0, 0.93, -0.27), Color("2f6e58"), Vector3(-4, 0, 0))
	for i in 9:
		kit.ball("metal", 0.016, Vector3((i % 3 - 1) * 0.17, 0.72 + (i / 3) * 0.2, -0.212), GOLD, Vector3(1, 1, 0.6), 8)
	kit.pillow(Vector2(0.72, 0.62), 0.17, Vector3(0, 0.55, 0.02), Color("2f6e58"), Vector3(-90, 0, 0))
	for i in 5: # crown on the back
		var x := (i - 2) * 0.15
		kit.box("metal", Vector3(0.11, 0.2 + 0.06 * (2 - absi(i - 2)), 0.04), Vector3(x, 1.4, -0.34), GOLD, 0.012, Vector3(0, 0, -x * 40.0))
		kit.ball("gloss", 0.03, Vector3(x * 1.12, 1.53 + 0.04 * (2 - absi(i - 2)), -0.34), RED if i % 2 else TEAL)
	# the king is out, his crown and cape are not
	kit.box("fabric", Vector3(0.5, 0.05, 0.4), Vector3(0.02, 0.66, 0.05), Color("8a2438"), 0.02, Vector3(0, 14, 0))
	kit.box("fabric", Vector3(0.5, 0.42, 0.04), Vector3(0.05, 0.45, 0.36), Color("8a2438"), 0.018, Vector3(-6, 14, 0))
	kit.box("fabric", Vector3(0.54, 0.09, 0.075), Vector3(0.06, 0.24, 0.385), Color("f2ead6"), 0.035, Vector3(-6, 14, 0))
	for i in 5:
		kit.box("fabric", Vector3(0.02, 0.045, 0.012), Vector3(-0.14 + i * 0.1, 0.245, 0.43 - (i - 2) * 0.024), IRON, 0.005, Vector3(0, 14, 0))
	group(Vector3(-0.02, 0.69, 0.05), Vector3(0, 0, 9), 1.0, func():
		kit.lathe("metal", PackedVector2Array([Vector2(0.095, 0), Vector2(0.115, 0.005), Vector2(0.115, 0.05), Vector2(0.095, 0.055)]), Vector3.ZERO, GOLD, 18)
		for i in 6:
			var a := i * TAU / 6.0
			kit.box("metal", Vector3(0.06, 0.1, 0.014), Vector3(cos(a) * 0.108, 0.085, sin(a) * 0.108), GOLD, 0.006, Vector3(0, 90.0 - rad_to_deg(a), 0))
			kit.ball("gloss", 0.016, Vector3(cos(a) * 0.112, 0.145, sin(a) * 0.112), RED, Vector3.ONE, 8))
