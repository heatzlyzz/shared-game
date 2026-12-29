@tool
extends "res://world/lib/joke.gd"
## A fish with his own ship, on dry land. 1.45 high.


func _build() -> void:
	for x: float in [-0.42, 0.42]:
		for z: float in [-0.19, 0.19]:
			kit.box("wood", Vector3(0.07, 0.6, 0.07), Vector3(x, 0.3, z), WALNUT, 0.012)
	kit.box("wood", Vector3(1.02, 0.07, 0.54), Vector3(0, 0.62, 0), OAK, 0.016)
	kit.box("wood", Vector3(0.86, 0.04, 0.38), Vector3(0, 0.16, 0), WALNUT, 0.01)
	kit.box("cloth", Vector3(0.2, 0.2, 0.2), Vector3(-0.22, 0.28, 0), Color("d9a24a"), 0.02, Vector3(0, 12, 0))
	words("FLAKES", Vector3(-0.2, 0.29, 0.103), 0.045, IRON, Vector3(0, 12, 0))
	book_stack(Vector3(0.18, 0.18, 0), 4, 5)
	# tank
	kit.box("paint", Vector3(0.92, 0.05, 0.44), Vector3(0, 0.68, 0), IRON, 0.012)
	kit.box("glass", Vector3(0.88, 0.5, 0.4), Vector3(0, 0.95, 0), Color(0.45, 0.78, 0.86, 0.3), 0.0)
	kit.box("paint", Vector3(0.92, 0.03, 0.44), Vector3(0, 1.21, 0), IRON, 0.01)
	kit.box("plaster", Vector3(0.86, 0.05, 0.38), Vector3(0, 0.725, 0), Color("d9b878"), 0.02)
	for i in 5:
		kit.leaf(0.26 + 0.05 * (i % 2), 0.05, 0.05, Vector3(-0.36 + (i % 3) * 0.05, 0.74, -0.1 + i * 0.03), GREEN, Vector3(-80, i * 70.0, 0))
	# his bridge: wheel, and the fish at it
	kit.rod("wood", Vector3(0.18, 0.74, 0), Vector3(0.18, 0.87, 0), 0.018, WALNUT, 8)
	for i in 8:
		var a := i * TAU / 8.0
		var b := (i + 1) * TAU / 8.0
		kit.rod("wood", Vector3(0.18, 0.9 + sin(a) * 0.075, 0.0) + Vector3(0, 0, cos(a) * 0.075), Vector3(0.18, 0.9 + sin(b) * 0.075, cos(b) * 0.075), 0.01, OAK, 6)
		kit.rod("wood", Vector3(0.18, 0.9, 0), Vector3(0.18, 0.9 + sin(a) * 0.11, cos(a) * 0.11), 0.006, WALNUT, 5)
	group(Vector3(-0.04, 0.97, 0), Vector3(0, 90, 0), 1.0, func():
		kit.ball("gloss", 0.1, Vector3.ZERO, Color("f08a3a"), Vector3(0.65, 0.9, 1.35), 18)
		for k in 3:
			kit.box("gloss", Vector3(0.132 - absi(k - 1) * 0.02, 0.17 - absi(k - 1) * 0.03, 0.018), Vector3(0, 0, -0.05 + k * 0.045), Color("f6ead0"), 0.03)
		kit.box("gloss", Vector3(0.02, 0.15, 0.09), Vector3(0, 0.0, -0.16), Color("e8742c"), 0.009, Vector3(0, 0, 0))
		eyes(Vector3(0, 0.025, 0.098), 0.045, 0.028)
		kit.lathe("fabric", PackedVector2Array([Vector2(0, 0), Vector2(0.06, 0), Vector2(0.065, 0.02), Vector2(0.078, 0.045), Vector2(0, 0.055)]), Vector3(0, 0.083, 0.02), Color("2c4a6e"), 14)
		kit.box("gloss", Vector3(0.08, 0.008, 0.045), Vector3(0, 0.088, 0.095), IRON, 0.003))
	for i in 4:
		kit.ball("gloss", 0.012 + i * 0.003, Vector3(0.1, 1.02 + i * 0.035, 0.03 * sin(i * 2.0)), Color("dff2f6"), Vector3.ONE, 8)
	sign_board("CAPTAIN FINLEY\nDO NOT TAP", Vector3(0.0, 0.5, 0.25), Vector2(0.52, 0.17), 0.062, Vector3(-4, 0, -2))
