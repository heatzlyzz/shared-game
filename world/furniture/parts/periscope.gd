@tool
extends "res://world/lib/joke.gd"
## The periscope, from the floor to the ceiling, in the woolly sleeve that also sticks out on the roof.


func _build() -> void:
	kit.lathe("metal", PackedVector2Array([Vector2(0, 0), Vector2(0.24, 0), Vector2(0.25, 0.03), Vector2(0.2, 0.06), Vector2(0.13, 0.08), Vector2(0.11, 0.14)]), Vector3.ZERO, IRON.lightened(0.15), 32)
	for i in 8:
		var a := TAU * i / 8.0
		kit.ball("metal", 0.018, Vector3(cos(a) * 0.215, 0.05, sin(a) * 0.215), BRASS, Vector3(1, 0.7, 1), 8)
	kit.cylinder("metal", 0.085, 0.085, 2.72, Vector3(0, 0.08, 0), Color("a9b3ae"), 28)
	for y: float in [0.5, 0.98, 2.62]:
		kit.lathe("metal", PackedVector2Array([Vector2(0.085, 0), Vector2(0.115, 0.01), Vector2(0.115, 0.05), Vector2(0.085, 0.06)]), Vector3(0, y, 0), BRASS, 28)
	# the part to look into
	kit.box("paint", Vector3(0.32, 0.34, 0.3), Vector3(0, 1.38, 0.02), Color("5d7f63"), 0.06)
	kit.box("paint", Vector3(0.34, 0.04, 0.32), Vector3(0, 1.56, 0.02), Color("4a6850"), 0.015)
	kit.box("paint", Vector3(0.34, 0.04, 0.32), Vector3(0, 1.2, 0.02), Color("4a6850"), 0.015)
	# one wide slot in a rubber frame, with a fold-down chin rest
	for part: Array in [[Vector3(0.27, 0.03, 0.12), Vector3(0, 1.475, 0.22)], [Vector3(0.27, 0.03, 0.12), Vector3(0, 1.345, 0.22)], [Vector3(0.03, 0.16, 0.12), Vector3(-0.12, 1.41, 0.22)], [Vector3(0.03, 0.16, 0.12), Vector3(0.12, 1.41, 0.22)]]:
		kit.box("leather", part[0], part[1], IRON, 0.013)
	kit.box("glow", Vector3(0.2, 0.09, 0.01), Vector3(0, 1.41, 0.172), Color(0.32, 0.55, 0.5), 0.0)
	kit.box("metal", Vector3(0.18, 0.02, 0.08), Vector3(0, 1.24, 0.21), BRASS, 0.008)
	kit.box("cloth", Vector3(0.16, 0.025, 0.07), Vector3(0, 1.26, 0.21), RED, 0.011)
	# handles, one with a hot-water bottle on it
	for side: float in [-1.0, 1.0]:
		kit.ball("metal", 0.04, Vector3(side * 0.17, 1.27, 0.02), BRASS, Vector3.ONE, 12)
		kit.rod("metal", Vector3(side * 0.17, 1.27, 0.02), Vector3(side * 0.42, 1.24, 0.06), 0.016, BRASS, 10)
		kit.rod("leather", Vector3(side * 0.26, 1.259, 0.034), Vector3(side * 0.43, 1.239, 0.061), 0.027, Color("7a3f2c"), 12)
		kit.ball("metal", 0.03, Vector3(side * 0.435, 1.238, 0.062), BRASS, Vector3.ONE, 10)
	kit.box("cloth", Vector3(0.15, 0.21, 0.05), Vector3(0.34, 1.1, 0.06), RED, 0.024, Vector3(0, 0, 4))
	kit.box("cloth", Vector3(0.05, 0.07, 0.03), Vector3(0.335, 1.225, 0.06), RED.darkened(0.15), 0.012)
	# the sleeve: knitted rings, a little uneven
	for i in 14:
		var color: Color = [RED, CREAM, TEAL][i % 3]
		var wide := 0.112 + 0.006 * sin(i * 2.1)
		kit.lathe("cloth", PackedVector2Array([Vector2(wide - 0.02, 0), Vector2(wide, 0.012), Vector2(wide + 0.006, 0.032), Vector2(wide, 0.054), Vector2(wide - 0.02, 0.064)]), Vector3(0.004 * sin(i * 1.7), 1.68 + i * 0.062, 0), color, 26)
	for i in 3: # its buttons
		kit.ball("wood", 0.018, Vector3(0, 1.8 + i * 0.25, 0.122), OAK, Vector3(1, 1, 0.5), 10)
	sign_board("LAND IN SIGHT\nsince 1974", Vector3(0, 0.76, 0.12), Vector2(0.34, 0.15), 0.043, Vector3(0, 0, 4))
