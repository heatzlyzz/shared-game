@tool
extends "res://world/lib/joke.gd"
## The cuckoo is off duty until the hour strikes. 1.25 high.


func _build() -> void:
	# beach under the parasol
	kit.box("fabric", Vector3(0.95, 0.012, 0.6), Vector3(0, 0.008, 0.02), YELLOW, 0.004)
	for i in 4:
		kit.box("fabric", Vector3(0.08, 0.016, 0.605), Vector3(-0.36 + i * 0.24, 0.008, 0.02), CREAM, 0.004)
	kit.rod("wood", Vector3(-0.3, 0, -0.18), Vector3(-0.22, 1.18, -0.18), 0.016, OAK, 10)
	for i in 8:
		var a := i * TAU / 8.0
		kit.sheet("cloth", 3, 3, func(u: float, v: float) -> Vector3:
			var b := a + (v - 0.5) * TAU / 8.0
			return Vector3(-0.22 + cos(b) * u * 0.46, 1.2 - u * u * 0.2 - 0.02 * sin(v * PI) * u, -0.18 + sin(b) * u * 0.46), RED if i % 2 else CREAM)
		kit.sheet("cloth", 3, 3, func(u: float, v: float) -> Vector3:
			var b := a + (0.5 - v) * TAU / 8.0
			return Vector3(-0.22 + cos(b) * u * 0.46, 1.195 - u * u * 0.2 - 0.02 * sin(v * PI) * u, -0.18 + sin(b) * u * 0.46), Color("a8483a") if i % 2 else Color("c9bfa8"))
	kit.ball("wood", 0.03, Vector3(-0.22, 1.21, -0.18), YELLOW, Vector3.ONE, 10)
	# deck chair with the bird
	group(Vector3(0.05, 0, 0.0), Vector3(0, 18, 0), 1.0, func():
		for x: float in [-0.2, 0.2]:
			kit.rod("wood", Vector3(x, 0.01, 0.3), Vector3(x, 0.62, -0.26), 0.016, OAK, 8)
			kit.rod("wood", Vector3(x, 0.01, -0.22), Vector3(x, 0.3, 0.22), 0.016, OAK, 8)
		kit.sheet("cloth", 8, 2, func(u: float, v: float) -> Vector3: return Vector3((v - 0.5) * 0.38, 0.3 + u * 0.31 - sin(u * PI) * 0.12, 0.22 - u * 0.47), TEAL)
		kit.sheet("cloth", 8, 2, func(u: float, v: float) -> Vector3: return Vector3((0.5 - v) * 0.38, 0.295 + u * 0.31 - sin(u * PI) * 0.12, 0.22 - u * 0.47), TEAL.darkened(0.2))
		group(Vector3(0, 0.33, 0.02), Vector3(-28, 0, 0), 1.0, func():
			kit.lathe("fabric", PackedVector2Array([Vector2(0, 0), Vector2(0.1, 0.01), Vector2(0.13, 0.09), Vector2(0.09, 0.2), Vector2(0, 0.23)]), Vector3.ZERO, BLUE, 18)
			kit.ball("fabric", 0.09, Vector3(0, 0.09, 0.055), CREAM, Vector3(0.95, 1.1, 0.9))
			kit.box("fabric", Vector3(0.19, 0.17, 0.18), Vector3(0, 0.28, 0.01), BLUE, 0.075)
			kit.box("gloss", Vector3(0.05, 0.04, 0.12), Vector3(0, 0.265, 0.13), Color("f0a03a"), 0.016)
			for x: float in [-0.05, 0.05]: # sunglasses, at night
				kit.box("gloss", Vector3(0.085, 0.055, 0.02), Vector3(x, 0.305, 0.103), IRON, 0.014)
			for k in 3:
				kit.leaf(0.11, 0.04, 0.02, Vector3(0, 0.35, -0.01), BLUE.lightened(0.15), Vector3(-60 - k * 22, 180, 0))
			for x: float in [-1.0, 1.0]:
				kit.box("fabric", Vector3(0.04, 0.16, 0.1), Vector3(x * 0.13, 0.12, 0.02), BLUE.darkened(0.15), 0.017, Vector3(-30, 0, x * 20.0))
				kit.rod("paint", Vector3(x * 0.05, 0.02, 0.08), Vector3(x * 0.055, 0.02, 0.26), 0.012, Color("f0a03a"), 6)
				kit.box("paint", Vector3(0.06, 0.06, 0.016), Vector3(x * 0.055, 0.04, 0.265), Color("f0a03a"), 0.007)))
	# his drink, on a pine cone table
	kit.cylinder("wood", 0.12, 0.13, 0.22, Vector3(0.4, 0, 0.12), WALNUT, 14)
	kit.cylinder("gloss", 0.035, 0.045, 0.11, Vector3(0.4, 0.22, 0.12), Color("f2a24a"), 14)
	kit.rod("paint", Vector3(0.4, 0.25, 0.12), Vector3(0.43, 0.4, 0.12), 0.006, PINK, 6)
	sign_board("BACK AT 12", Vector3(0.33, 0.07, 0.36), Vector2(0.32, 0.12), 0.065, Vector3(-16, 10, 2))
