@tool
extends "res://world/lib/piece.gd"
## Shelves full of toys for sale. Room for more on the middle and the upper shelf.


func _build() -> void:
	var red := Color("c9483c")
	for x: float in [-0.78, 0.78]:
		kit.box("paint", Vector3(0.05, 1.75, 0.4), Vector3(x, 0.875, 0), red, 0.012)
	kit.box("paint", Vector3(1.56, 1.7, 0.02), Vector3(0, 0.85, -0.185), Color("f0dcae"), 0.0)
	for y: float in [0.1, 0.52, 0.98, 1.44]:
		kit.box("paint", Vector3(1.52, 0.035, 0.39), Vector3(0, y - 0.017, 0), red, 0.008)
	for i in 7: # a striped awning
		kit.box("fabric", Vector3(0.232, 0.02, 0.3), Vector3(-0.696 + i * 0.232, 1.8, 0.09), [Color("f3e6c8"), red][i % 2], 0.004, Vector3(24, 0, 0))
	var paints: Array[Color] = [Color("e8b23a"), Color("3f78c8"), Color("58a35a"), Color("d8453e"), Color("8a5bb0"), Color("ef8a4a")]
	for i in 6: # blocks, balls and boats at the bottom
		var x := -0.62 + i * 0.25
		if i % 2 == 0:
			kit.ball("gloss", 0.1, Vector3(x, 0.2, 0.02), paints[i])
			kit.lathe("gloss", PackedVector2Array([Vector2(0.1, -0.016), Vector2(0.102, 0), Vector2(0.1, 0.016)]), Vector3(x, 0.2, 0.02), CREAM, 24, Vector3(20, 0, 14))
		else:
			for k in 3:
				kit.box("paint", Vector3.ONE * 0.1, Vector3(x + [-0.055, 0.055, 0.0][k], 0.15 + 0.1 * (k / 2), 0.03), paints[(i + k) % 6], 0.008, Vector3(0, k * 9 - 8, 0))
	for i in 4: # a little train in the middle, at the back
		var x := -0.42 + i * 0.17
		kit.box("gloss", Vector3(0.14, 0.07 if i else 0.09, 0.08), Vector3(x, 0.585, -0.1), paints[i], 0.012)
		for w: float in [-0.04, 0.04]:
			kit.cylinder("gloss", 0.022, 0.022, 0.01, Vector3(x + w, 0.542, -0.055), IRON, 12)
	kit.cylinder("gloss", 0.016, 0.024, 0.06, Vector3(-0.45, 0.62, -0.1), BRASS, 12)
	for i in 3: # spinning tops and a small bear up high
		kit.lathe("gloss", PackedVector2Array([Vector2(0, 0), Vector2(0.07, 0.07), Vector2(0.06, 0.09), Vector2(0.012, 0.11), Vector2(0.012, 0.16)]), Vector3(-0.6 + i * 0.6, 0.98, -0.11), paints[i + 1], 20, Vector3(0, 0, 14 - i * 12))
	kit.ball("fabric", 0.075, Vector3(0.3, 1.52, 0), Color("b98249"))
	kit.ball("fabric", 0.055, Vector3(0.3, 1.63, 0.01), Color("b98249"))
	for x: float in [-0.04, 0.04]:
		kit.ball("fabric", 0.02, Vector3(0.3 + x, 1.68, 0), Color("9a6636"))
	kit.ball("fabric", 0.026, Vector3(0.3, 1.615, 0.055), Color("e2c08c"), Vector3(1, 0.8, 0.8), 14)
	for x: float in [-1.0, 1.0]:
		kit.ball("gloss", 0.007, Vector3(0.3 + x * 0.02, 1.645, 0.06), IRON, Vector3.ONE, 8)
		kit.ball("fabric", 0.03, Vector3(0.3 + x * 0.045, 1.475, 0.06), Color("b98249"), Vector3(0.9, 0.9, 1.5), 12)
		kit.ball("fabric", 0.024, Vector3(0.3 + x * 0.075, 1.53, 0.02), Color("b98249"), Vector3(0.9, 1.7, 0.9), 12)
	# presents, a drum and a rocket at the back, where nothing else has to stand
	for i in 3:
		var at := Vector3([-0.62, -0.45, 0.62][i], 1.44, -0.08)
		var size := Vector3([0.15, 0.12, 0.17][i], [0.13, 0.19, 0.14][i], 0.13)
		kit.box("paper", size, at + Vector3.UP * size.y * 0.5, paints[(i * 2 + 1) % 6], 0.006)
		kit.box("fabric", Vector3(0.024, size.y + 0.004, size.z + 0.004), at + Vector3.UP * size.y * 0.5, CREAM, 0.002)
		kit.box("fabric", Vector3(size.x + 0.004, size.y + 0.003, 0.024), at + Vector3.UP * size.y * 0.5, CREAM, 0.002)
		for s: float in [-1.0, 1.0]:
			kit.ball("fabric", 0.024, at + Vector3(s * 0.024, size.y + 0.012, 0), CREAM, Vector3(1.2, 0.6, 0.6), 10)
	kit.cylinder("gloss", 0.075, 0.075, 0.1, Vector3(-0.02, 1.44, -0.08), paints[3], 24)
	for y: float in [1.44, 1.532]:
		kit.cylinder("gloss", 0.08, 0.08, 0.014, Vector3(-0.02, y, -0.08), paints[0], 24)
	kit.cylinder("paper", 0.07, 0.07, 0.004, Vector3(-0.02, 1.545, -0.08), CREAM, 24)
	for i in 8:
		var a := TAU * i / 8.0
		var b := TAU * (i + 0.5) / 8.0
		kit.rod("fabric", Vector3(-0.02 + cos(a) * 0.077, 1.454, -0.08 + sin(a) * 0.077), Vector3(-0.02 + cos(b) * 0.077, 1.532, -0.08 + sin(b) * 0.077), 0.003, CREAM, 5)
	for at: Vector3 in [Vector3(-0.32, 0.98, -0.12), Vector3(0.3, 0.98, -0.12)]:
		kit.lathe("gloss", PackedVector2Array([Vector2(0, 0.03), Vector2(0.036, 0.03), Vector2(0.05, 0.1), Vector2(0.046, 0.2), Vector2(0.024, 0.27), Vector2(0, 0.31)]), at, CREAM, 20)
		kit.lathe("gloss", PackedVector2Array([Vector2(0.047, 0.2), Vector2(0.025, 0.271), Vector2(0, 0.312)]), at, paints[3], 20)
		kit.cylinder("glass", 0.018, 0.018, 0.006, at + Vector3(0, 0.15, 0.047), paints[1], 16, Vector3(90, 0, 0))
		for k in 3:
			var a := TAU * k / 3.0 + 0.5
			kit.rod("gloss", at + Vector3(cos(a) * 0.035, 0.1, sin(a) * 0.035), at + Vector3(cos(a) * 0.07, 0.0, sin(a) * 0.07), 0.013, paints[3], 8, 0.009)
