@tool
extends "res://world/lib/joke.gd"
## Two square meters of land, for when the captain is homesick. With a fence, against pirates.


func _build() -> void:
	kit.box("wood", Vector3(1.2, 0.16, 0.86), Vector3(0, 0.08, 0), WALNUT, 0.02)
	kit.box("fabric", Vector3(1.12, 0.05, 0.78), Vector3(0, 0.165, 0), Color("6fa650"), 0.02)
	var rng := RandomNumberGenerator.new()
	rng.seed = 6
	for i in 90:
		var at := Vector3(rng.randf_range(-0.52, 0.52), 0.18, rng.randf_range(-0.35, 0.35))
		kit.leaf(rng.randf_range(0.05, 0.09), 0.016, 0.01, at, Color("7fb85a").lerp(Color("4c8a43"), rng.randf()), Vector3(-70, rng.randf() * 360.0, 0))
	for i in 7:
		var at := Vector3(rng.randf_range(-0.5, 0.5), 0.19, rng.randf_range(-0.05, 0.34))
		kit.rod("leaf", at, at + Vector3.UP * 0.05, 0.004, GREEN, 5)
		for k in 6:
			kit.ball("paint", 0.011, at + Vector3(cos(k * TAU / 6) * 0.014, 0.055, sin(k * TAU / 6) * 0.014), CREAM, Vector3(1, 0.5, 1), 6)
		kit.ball("paint", 0.01, at + Vector3(0, 0.06, 0), YELLOW, Vector3(1, 0.7, 1), 6)
	# a very small white fence
	for i in 11:
		var x := -0.55 + i * 0.11
		kit.box("paint", Vector3(0.055, 0.2, 0.016), Vector3(x, 0.27, 0.385), CREAM, 0.004, Vector3(0, 0, rng.randf_range(-3, 3)))
		kit.box("paint", Vector3(0.039, 0.039, 0.0156), Vector3(x, 0.372, 0.385), CREAM, 0.003, Vector3(0, 0, 45))
	kit.box("paint", Vector3(1.16, 0.028, 0.014), Vector3(0, 0.25, 0.371), CREAM, 0.004)
	# the flamingo keeps watch in a life vest
	group(Vector3(-0.3, 0.18, -0.12), Vector3(0, 28, 0), 1.0, func():
		kit.rod("metal", Vector3(0.03, 0, 0), Vector3(0.03, 0.42, 0), 0.01, IRON, 8)
		kit.rod("metal", Vector3(-0.03, 0, 0.02), Vector3(-0.03, 0.42, 0), 0.01, IRON, 8)
		kit.ball("gloss", 0.14, Vector3(0, 0.53, -0.02), PINK, Vector3(0.8, 0.85, 1.25), 20)
		kit.leaf(0.22, 0.2, 0.05, Vector3(0, 0.54, -0.13), PINK.darkened(0.1), Vector3(12, 180, 0))
		var last := Vector3(0, 0.58, 0.11)
		for k in 9:
			var a := k / 8.0
			var next := Vector3(0, 0.6 + 0.4 * a, 0.14 + 0.09 * sin(a * PI * 1.5))
			kit.rod("gloss", last, next, 0.032, PINK, 12)
			kit.ball("gloss", 0.032, next, PINK, Vector3.ONE, 12)
			last = next
		kit.ball("gloss", 0.062, last + Vector3(0, 0.02, 0.03), PINK, Vector3(0.9, 0.9, 1.15), 16)
		kit.rod("gloss", last + Vector3(0, 0.015, 0.08), last + Vector3(0, -0.055, 0.15), 0.028, CREAM, 10, 0.02)
		kit.rod("gloss", last + Vector3(0, -0.05, 0.145), last + Vector3(0, -0.085, 0.15), 0.02, IRON, 10, 0.008)
		eyes(last + Vector3(0, 0.045, 0.06), 0.036, 0.017)
		kit.lathe_at("cloth", PackedVector2Array([Vector2(0.115, -0.07), Vector2(0.135, -0.06), Vector2(0.135, 0.06), Vector2(0.115, 0.07)]), Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(0, 0.53, 0.02)), Color("ef7d2c"), 24)
		kit.lathe_at("metal", PackedVector2Array([Vector2(0.137, -0.012), Vector2(0.1385, 0.012)]), Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(0, 0.53, 0.02)), CREAM, 24))
	# a deck chair for one
	group(Vector3(0.28, 0.18, -0.08), Vector3(0, -22, 0), 1.0, func():
		for x: float in [-0.19, 0.19]:
			kit.rod("wood", Vector3(x, 0.0, 0.2), Vector3(x, 0.62, -0.24), 0.014, OAK, 8)
			kit.rod("wood", Vector3(x * 0.9, 0.0, -0.18), Vector3(x * 0.9, 0.34, 0.16), 0.014, OAK, 8)
		kit.rod("wood", Vector3(-0.19, 0.62, -0.24), Vector3(0.19, 0.62, -0.24), 0.015, OAK, 8)
		kit.rod("wood", Vector3(-0.19, 0.31, 0.15), Vector3(0.19, 0.31, 0.15), 0.015, OAK, 8)
		for band in 5:
			for face: float in [0.0, 1.0]:
				kit.sheet("cloth", 1, 10, func(u: float, v: float) -> Vector3:
					var across := (band + (u if face == 0.0 else 1.0 - u)) / 5.0 - 0.5
					return Vector3(across * 0.35, lerpf(0.31, 0.62, v) - 0.14 * sin(PI * v) - 0.004 * face, lerpf(0.15, -0.24, v)), RED if band % 2 == 0 else CREAM))
	sign_board("DRY LAND\nshoes off", Vector3(0.42, 0.5, 0.3), Vector2(0.27, 0.17), 0.05, Vector3(-6, -8, 3))
	kit.rod("wood", Vector3(0.42, 0.16, 0.285), Vector3(0.42, 0.46, 0.285), 0.012, OAK, 8)
