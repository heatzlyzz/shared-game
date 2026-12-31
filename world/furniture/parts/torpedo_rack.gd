@tool
extends "res://world/lib/joke.gd"
## Two torpedoes on a rack. They have been painted as gherkins, because that is what is in them.


func _build() -> void:
	for x: float in [-0.85, 0.0, 0.85]:
		kit.box("wood", Vector3(0.12, 0.1, 0.78), Vector3(x, 0.05, 0), WALNUT, 0.02)
		kit.box("wood", Vector3(0.1, 0.18, 0.7), Vector3(x, 0.16, 0), OAK, 0.02)
		for z: float in [-0.33, 0.0, 0.33]:
			kit.box("wood", Vector3(0.1, 0.16, 0.08), Vector3(x, 0.28, z), OAK, 0.02)
	_gherkin(Vector3(0, 0.42, -0.18), 0.17, Color("6d9a4c"), 1)
	_gherkin(Vector3(0.04, 0.42, 0.18), 0.17, Color("7ba856"), 2)
	_gherkin(Vector3(-0.05, 0.71, 0.0), 0.165, Color("5f8c46"), 3)
	for x: float in [-0.62, 0.62]: # straps
		for k in 14:
			var a := PI * 1.12 * k / 14.0 - 0.18
			var b := PI * 1.12 * (k + 1) / 14.0 - 0.18
			kit.rod("leather", Vector3(x, 0.5 + sin(a) * 0.4, cos(a) * 0.37), Vector3(x, 0.5 + sin(b) * 0.4, cos(b) * 0.37), 0.014, Color("7a3f2c"), 6)
		kit.box("metal", Vector3(0.06, 0.05, 0.02), Vector3(x, 0.42, 0.385), BRASS, 0.008)
	sign_board("CONTENTS: PICKLED\nTHIS WAY UP", Vector3(0, 0.2, 0.385), Vector2(0.5, 0.17), 0.05, Vector3(0, 0, 2))


func _gherkin(at: Vector3, wide: float, green: Color, seed_number: int) -> void:
	var along := Transform3D(Basis(Vector3.FORWARD, PI / 2), at) # its +Y becomes +X
	kit.lathe_at("gloss", PackedVector2Array([Vector2(0, -1.08), Vector2(wide * 0.45, -1.05), Vector2(wide * 0.8, -0.94), Vector2(wide, -0.72), Vector2(wide * 1.02, 0), Vector2(wide, 0.72), Vector2(wide * 0.78, 0.96), Vector2(wide * 0.4, 1.08), Vector2(0, 1.11)]), along, green, 30)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_number
	for i in 46: # warts
		var a := rng.randf() * TAU
		var x := rng.randf_range(-0.86, 0.86)
		kit.ball("gloss", rng.randf_range(0.012, 0.024), at + Vector3(x, sin(a) * wide, cos(a) * wide), green.lightened(rng.randf_range(0.05, 0.2)), Vector3.ONE, 8)
	for x: float in [-0.5, 0.52]:
		kit.lathe_at("metal", PackedVector2Array([Vector2(wide, x - 0.02), Vector2(wide + 0.014, x - 0.015), Vector2(wide + 0.014, x + 0.015), Vector2(wide, x + 0.02)]), along, BRASS, 30)
	for i in 4: # fins and a screw at the back
		var a := TAU * i / 4.0 + PI / 4.0
		kit.box("paint", Vector3(0.2, 0.012, 0.13), at + Vector3(-0.93, sin(a) * wide * 0.86, cos(a) * wide * 0.86), RED, 0.005, Vector3(-rad_to_deg(a) + 90.0, 0, 0) + Vector3(0, 0, 0))
	kit.ball("metal", 0.035, at + Vector3(-1.1, 0, 0), BRASS, Vector3(1.4, 1, 1), 12)
	for i in 3:
		var a := TAU * i / 3.0
		kit.ball("metal", 0.05, at + Vector3(-1.13, sin(a) * 0.065, cos(a) * 0.065), BRASS, Vector3(0.2, 1.1, 0.8), 12)
