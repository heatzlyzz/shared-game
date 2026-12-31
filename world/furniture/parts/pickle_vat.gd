@tool
extends "res://world/lib/joke.gd"
## A jar of gherkins, as high as a grandpa's chin. Breakfast, lunch and dinner since 1987.


func _build() -> void:
	kit.lathe("wood", PackedVector2Array([Vector2(0, 0), Vector2(0.45, 0), Vector2(0.46, 0.04), Vector2(0.45, 0.09), Vector2(0, 0.09)]), Vector3.ZERO, WALNUT, 32)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(String(get_parent().name)) if get_parent() else 3
	# the brine, darker at the bottom, and what swims in it
	kit.lathe("gloss", PackedVector2Array([Vector2(0.0, 0.1), Vector2(0.25, 0.1), Vector2(0.27, 0.16), Vector2(0.27, 1.0), Vector2(0, 1.0)]), Vector3.ZERO, Color("dfe08a"), 32)
	for ring in 3:
		for i in 7:
			var a := TAU * (i + 0.5 * (ring % 2)) / 7.0 + rng.randf_range(-0.1, 0.1)
			var green := Color("4f7f3a").lerp(Color("7fa548"), rng.randf())
			var lean := rng.randf_range(-20.0, 20.0)
			var at := Vector3(sin(a) * 0.29, 0.27 + ring * 0.285 + rng.randf_range(-0.02, 0.02), cos(a) * 0.29)
			group(at, Vector3(0, rad_to_deg(a), lean), 1.0, func():
				kit.lathe("gloss", PackedVector2Array([Vector2(0, -0.145), Vector2(0.03, -0.135), Vector2(0.056, -0.08), Vector2(0.064, 0), Vector2(0.056, 0.08), Vector2(0.03, 0.135), Vector2(0, 0.145)]), Vector3.ZERO, green, 14)
				for k in 4:
					kit.ball("gloss", 0.011, Vector3(0.036 * sin(k * 2.4), -0.08 + k * 0.05, 0.055), green.lightened(0.2), Vector3.ONE, 6))
	for i in 9: # bubbles, and mustard seeds at the bottom
		var a := TAU * i / 9.0 + 0.2
		kit.ball("gloss", 0.014, Vector3(sin(a) * 0.36, 0.13, cos(a) * 0.36), Color("d8a83c"), Vector3.ONE, 8)
		kit.ball("gloss", 0.008 + 0.005 * (i % 3), Vector3(sin(a * 2.0) * 0.35, 0.3 + i * 0.075, cos(a * 2.0) * 0.35), Color("f4f8dc"), Vector3.ONE, 8)
	for i in 5: # dill on top
		var a := TAU * i / 5.0
		for k in 5:
			kit.rod("leaf", Vector3(sin(a) * 0.12, 1.03, cos(a) * 0.12), Vector3(sin(a + k * 0.3 - 0.6) * 0.28, 1.05 + 0.02 * k, cos(a + k * 0.3 - 0.6) * 0.28), 0.006, Color("4f8a3c"), 5)
	kit.lathe("glass", PackedVector2Array([Vector2(0.39, 0.09), Vector2(0.42, 0.14), Vector2(0.42, 1.06), Vector2(0.36, 1.16), Vector2(0.36, 1.2)]), Vector3.ZERO, Color(0.8, 0.95, 0.8), 40)
	for a: float in [0.75, 0.86, -2.2]: # light that slides down the glass
		kit.rod("gloss", Vector3(sin(a) * 0.42, 0.24, cos(a) * 0.42), Vector3(sin(a) * 0.42, 0.98, cos(a) * 0.42), 0.007, Color("f7fff0"), 6)
	for y: float in [0.13, 1.05]:
		kit.lathe("gloss", PackedVector2Array([Vector2(0.415, 0), Vector2(0.432, 0.012), Vector2(0.415, 0.024)]), Vector3(0, y, 0), Color("cfe6cf"), 40)
	# a cloth lid with a string, like on jam, only larger
	kit.lathe("cloth", PackedVector2Array([Vector2(0.44, 1.08), Vector2(0.42, 1.12), Vector2(0.375, 1.17), Vector2(0.375, 1.22), Vector2(0.33, 1.26), Vector2(0, 1.275)]), Vector3.ZERO, RED, 36)
	for i in 18:
		var a := TAU * i / 18.0
		kit.ball("cloth", 0.03, Vector3(sin(a) * 0.435, 1.085, cos(a) * 0.435), CREAM if i % 2 else RED, Vector3(1.4, 1.0, 1.0), 8)
	kit.lathe("fabric", PackedVector2Array([Vector2(0.378, 0), Vector2(0.392, 0.012), Vector2(0.378, 0.024)]), Vector3(0, 1.17, 0), OAK.lightened(0.3), 32)
	for i in 8: # polka dots on the lid
		var a := TAU * i / 8.0
		kit.ball("cloth", 0.03, Vector3(sin(a) * 0.22, 1.262, cos(a) * 0.22), CREAM, Vector3(1, 0.25, 1), 8)
	kit.box("paper", Vector3(0.42, 0.26, 0.012), Vector3(0, 0.62, 0.425), CREAM, 0.004, Vector3(0, 0, -3))
	words("GHERKINS\n1987\na good year", Vector3(0, 0.625, 0.434), 0.062, Color("4a6a34"), Vector3(0, 0, -3))
	# the fork
	kit.rod("metal", Vector3(0.44, 0.0, 0.2), Vector3(0.36, 1.18, 0.3), 0.012, Color("c8ccd0"), 8)
	for k in 3:
		kit.rod("metal", Vector3(0.36 + (k - 1) * 0.03, 1.2, 0.3), Vector3(0.352 + (k - 1) * 0.03, 1.34, 0.31), 0.007, Color("c8ccd0"), 6)
	kit.box("metal", Vector3(0.08, 0.025, 0.014), Vector3(0.36, 1.19, 0.3), Color("c8ccd0"), 0.005)
