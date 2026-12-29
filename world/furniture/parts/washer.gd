@tool
extends "res://world/lib/piece.gd"
## Washing machine, 0.62 wide. Top at y = 0.86. It has eaten a sock, and it is proud of it.


func _build() -> void:
	var c := Color("e4e3da")
	var trim := Color("4f8f95")
	kit.box("gloss", Vector3(0.6, 0.79, 0.54), Vector3(0, 0.445, 0.285), c, 0.03)
	kit.box("paint", Vector3(0.56, 0.05, 0.5), Vector3(0, 0.03, 0.28), Color("3d4448"), 0.006)
	kit.box("gloss", Vector3(0.62, 0.032, 0.58), Vector3(0, 0.844, 0.29), Color("d3cfc2"), 0.014)
	# The door: a fat ring, a dark drum behind glass, a hinge and a handle.
	var ring := PackedVector2Array([Vector2(0.158, 0), Vector2(0.222, 0), Vector2(0.224, 0.014), Vector2(0.212, 0.032), Vector2(0.186, 0.04), Vector2(0.166, 0.03), Vector2(0.158, 0.012)])
	kit.lathe("metal", ring, Vector3(0, 0.385, 0.552), Color("c3c8cc"), 40, Vector3(90, 0, 0))
	kit.lathe("gloss", PackedVector2Array([Vector2(0.164, 0.012), Vector2(0.12, 0.022), Vector2(0.06, 0.028), Vector2(0, 0.03)]), Vector3(0, 0.385, 0.552), Color("1b2f3a"), 32, Vector3(90, 0, 0))
	kit.box("metal", Vector3(0.03, 0.1, 0.03), Vector3(-0.226, 0.385, 0.565), Color("9ba1a6"), 0.008)
	kit.box("metal", Vector3(0.024, 0.085, 0.026), Vector3(0.204, 0.385, 0.59), Color("9ba1a6"), 0.01)
	# The sock looks out at the world, for the last time.
	for i in 5:
		kit.box("cloth", Vector3(0.05, 0.024, 0.008), Vector3(0.05 - i * 0.003, 0.478 - i * 0.0235, 0.579), [Color("c8423a"), CREAM][i % 2], 0.004, Vector3(0, 0, -8))
	kit.box("cloth", Vector3(0.092, 0.036, 0.008), Vector3(0.016, 0.361, 0.58), Color("c8423a"), 0.004, Vector3(0, 0, -14))
	for i in 7:
		var a := i * 2.4
		kit.ball("gloss", 0.012 + 0.004 * (i % 3), Vector3(cos(a) * 0.095 - 0.01, 0.345 + sin(a) * 0.06, 0.574), Color("dcebf0"), Vector3(1, 1, 0.4), 10)
	# Panel, soap drawer, dial with marks, buttons.
	kit.box("paint", Vector3(0.57, 0.125, 0.014), Vector3(0, 0.742, 0.558), trim, 0.006)
	kit.box("gloss", Vector3(0.15, 0.085, 0.016), Vector3(-0.19, 0.742, 0.563), c, 0.007)
	kit.box("paint", Vector3(0.07, 0.012, 0.008), Vector3(-0.19, 0.722, 0.573), Color("8f938f"), 0.003)
	for i in 9:
		var a := deg_to_rad(-120 + i * 30)
		kit.box("paper", Vector3(0.004, 0.011, 0.002), Vector3(0.03 + sin(a) * 0.052, 0.742 + cos(a) * 0.052, 0.566), CREAM, 0.0, Vector3(0, 0, -rad_to_deg(a)))
	kit.cylinder("metal", 0.041, 0.036, 0.024, Vector3(0.03, 0.742, 0.565), Color("d5d8da"), 24, Vector3(90, 0, 0))
	kit.box("paint", Vector3(0.006, 0.032, 0.005), Vector3(0.041, 0.752, 0.59), Color("c8423a"), 0.001, Vector3(0, 0, -45))
	for i in 3:
		kit.cylinder("gloss", 0.013, 0.011, 0.012, Vector3(0.135 + i * 0.038, 0.735, 0.565), [Color("e0b13c"), CREAM, Color("c8423a")][i], 14, Vector3(90, 0, 0))
	kit.ball("glow", 0.005, Vector3(0.2, 0.774, 0.567), Color(0.2, 0.9, 1.0), Vector3.ONE, 8)
	for s: float in [-1.0, 1.0]:
		kit.cylinder("metal", 0.009, 0.007, 0.004, Vector3(s * 0.262, 0.095, 0.553), Color("8f9498"), 8, Vector3(90, 0, 0))
