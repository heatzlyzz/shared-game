@tool
extends "res://world/lib/joke.gd"
## Dinner leaves from platform one. The rails are 1.7 wide.


func _build() -> void:
	var track := func(i: int, r: float) -> Vector3:
		var a := i * TAU / 32.0
		return Vector3(cos(a) * r, 0.022, sin(a) * r * 0.72)
	for i in 32:
		var a := (i + 0.5) * TAU / 32.0
		kit.box("wood", Vector3(0.2, 0.014, 0.045), Vector3(cos(a) * 0.74, 0.008, sin(a) * 0.74 * 0.72), WALNUT, 0.004, Vector3(0, -rad_to_deg(atan2(sin(a) * 0.72, cos(a))), 0))
		for r: float in [0.69, 0.79]:
			kit.rod("metal", track.call(i, r), track.call(i + 1, r), 0.009, Color("a9afb4"), 5)
	var wheels := func(long: float):
		for x: float in [-1.0, 1.0]:
			for z: float in [-0.32, 0.32]:
				kit.cylinder("paint", 0.036, 0.036, 0.018, Vector3(x * 0.062 + (0.0 if x > 0 else -0.018), 0.04, z * long), IRON, 12, Vector3(0, 0, -90))
				kit.ball("metal", 0.013, Vector3(x * 0.082, 0.04, z * long), GOLD, Vector3(0.6, 1, 1), 8)
	for i in 4:
		var a := 1.35 + i * 0.52
		var yaw := -rad_to_deg(atan2(0.72 * cos(a), -sin(a))) + 90.0
		group(Vector3(cos(a) * 0.74, 0.02, sin(a) * 0.74 * 0.72), Vector3(0, yaw, 0), 1.25, func():
			wheels.call(0.2)
			kit.box("paint", Vector3(0.115, 0.03, 0.22), Vector3(0, 0.065, 0), [RED, YELLOW, TEAL, BLUE][i], 0.008)
			if i == 3:
				kit.box("paint", Vector3(0.1, 0.1, 0.15), Vector3(0, 0.125, 0.03), RED, 0.045)
				kit.box("paint", Vector3(0.12, 0.17, 0.08), Vector3(0, 0.16, -0.08), RED.darkened(0.1), 0.01)
				kit.box("paint", Vector3(0.14, 0.018, 0.11), Vector3(0, 0.252, -0.08), IRON, 0.006)
				kit.lathe("metal", PackedVector2Array([Vector2(0.016, 0), Vector2(0.018, 0.05), Vector2(0.034, 0.085), Vector2(0, 0.085)]), Vector3(0, 0.17, 0.065), GOLD, 12)
				kit.cylinder("metal", 0.026, 0.024, 0.012, Vector3(0, 0.145, 0.103), GOLD, 16, Vector3(90, 0, 0))
				kit.cylinder("glow", 0.018, 0.018, 0.004, Vector3(0, 0.145, 0.115), CREAM, 16, Vector3(90, 0, 0))
			else:
				# one slice in every wagon
				kit.box("paint", Vector3(0.125, 0.04, 0.23), Vector3(0, 0.085, 0), [RED, YELLOW, TEAL, BLUE][i], 0.008)
				group(Vector3(0, 0.118, 0), Vector3([-7, 5, 9][i], [5, -8, 14][i], 0), 1.0, func():
					for k in 5:
						kit.box("plaster", Vector3(0.15 - k * 0.029, 0.018, 0.04), Vector3(0, 0, -0.075 + k * 0.039), Color("f2c04a"), 0.005)
					kit.box("plaster", Vector3(0.17, 0.034, 0.036), Vector3(0, 0.004, -0.105), Color("b9743a"), 0.015)
					for dot: Vector2 in [Vector2(-0.035, -0.05), Vector2(0.032, -0.02), Vector2(0.0, 0.04)]:
						kit.cylinder("gloss", 0.02, 0.02, 0.008, Vector3(dot.x, 0.008, dot.y), RED, 10)))
	for i in 3:
		kit.box("plaster", Vector3(0.05 + i * 0.02, 0.045 + i * 0.015, 0.05 + i * 0.02), Vector3(-0.74 + i * 0.03, 0.42 + i * 0.085, -0.16 + i * 0.03), Color("e6e2ea"), 0.022 + i * 0.008, Vector3(10, i * 30.0, 8))
	# station
	kit.box("wood", Vector3(0.44, 0.06, 0.26), Vector3(0.05, 0.03, 0.0), OAK, 0.01)
	for x: float in [-0.14, 0.24]:
		kit.rod("wood", Vector3(x, 0.06, -0.06), Vector3(x, 0.3, -0.06), 0.013, WALNUT, 8)
	kit.box("paint", Vector3(0.5, 0.025, 0.24), Vector3(0.05, 0.31, -0.02), GREEN, 0.008, Vector3(10, 0, 0))
	sign_board("DINNER", Vector3(0.05, 0.385, 0.03), Vector2(0.28, 0.1), 0.062)
