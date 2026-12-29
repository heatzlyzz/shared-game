@tool
extends "res://world/lib/joke.gd"
## The ship's engine. It has not run since 1987, but it is warm, so it does the socks, the tea and the toast.


func _build() -> void:
	var green := Color("3f7d62")
	kit.box("wood", Vector3(1.68, 0.12, 0.74), Vector3(0, 0.06, 0), WALNUT, 0.02)
	kit.box("paint", Vector3(1.3, 0.46, 0.5), Vector3(-0.08, 0.35, 0), green, 0.05)
	kit.box("paint", Vector3(1.36, 0.05, 0.56), Vector3(-0.08, 0.2, 0), green.darkened(0.25), 0.015)
	for k in 7:
		kit.ball("metal", 0.014, Vector3(-0.68 + k * 0.2, 0.2, 0.285), BRASS, Vector3(1, 1, 0.6), 8)
	# three cylinders with cooling fins and a rocker on each
	for i in 3:
		var x := -0.5 + i * 0.42
		kit.lathe("metal", PackedVector2Array([Vector2(0.15, 0), Vector2(0.15, 0.03), Vector2(0.13, 0.04)]), Vector3(x, 0.575, 0), IRON, 24)
		for k in 6:
			kit.lathe("metal", PackedVector2Array([Vector2(0.105, 0), Vector2(0.148, 0.006), Vector2(0.148, 0.016), Vector2(0.105, 0.022)]), Vector3(x, 0.62 + k * 0.034, 0), Color("8e8a86"), 24)
		kit.lathe("paint", PackedVector2Array([Vector2(0.13, 0), Vector2(0.14, 0.03), Vector2(0.12, 0.09), Vector2(0.05, 0.11), Vector2(0, 0.11)]), Vector3(x, 0.825, 0), RED, 24)
		kit.rod("metal", Vector3(x, 0.9, 0.05), Vector3(x + 0.02, 0.99, 0.02), 0.012, BRASS, 8)
		kit.ball("metal", 0.024, Vector3(x + 0.02, 0.995, 0.02), BRASS, Vector3.ONE, 10)
		# pipe from the cylinder to the exhaust behind
		kit.rod("metal", Vector3(x, 0.72, -0.14), Vector3(x, 0.78, -0.29), 0.035, Color("b0703c"), 12)
	kit.rod("metal", Vector3(-0.6, 0.79, -0.3), Vector3(0.62, 0.79, -0.3), 0.055, Color("b0703c"), 16)
	kit.rod("metal", Vector3(0.62, 0.79, -0.3), Vector3(0.62, 1.95, -0.3), 0.055, Color("b0703c"), 16)
	for y: float in [0.95, 1.4, 1.85]:
		kit.lathe("metal", PackedVector2Array([Vector2(0.056, 0), Vector2(0.07, 0.008), Vector2(0.07, 0.034), Vector2(0.056, 0.042)]), Vector3(0.62, y, -0.3), BRASS, 18)
	# the flywheel
	var wheel := Transform3D(Basis(Vector3.FORWARD, PI / 2), Vector3(0.68, 0.45, 0))
	kit.lathe_at("paint", PackedVector2Array([Vector2(0.24, -0.05), Vector2(0.31, -0.05), Vector2(0.32, 0), Vector2(0.31, 0.05), Vector2(0.24, 0.05), Vector2(0.24, -0.05)]), wheel, RED, 32)
	kit.lathe_at("metal", PackedVector2Array([Vector2(0.0, -0.07), Vector2(0.06, -0.07), Vector2(0.06, 0.07), Vector2(0, 0.08)]), wheel, BRASS, 18)
	for i in 5:
		var a := TAU * i / 5.0
		kit.rod("paint", Vector3(0.68, 0.45, 0), Vector3(0.68, 0.45 + cos(a) * 0.26, sin(a) * 0.26), 0.022, RED, 8)
	# gauges: tea is ready
	for i in 2:
		var at := Vector3(-0.42 + i * 0.3, 0.4, 0.255)
		kit.lathe_at("metal", PackedVector2Array([Vector2(0.085, 0), Vector2(0.09, 0.02), Vector2(0.075, 0.03), Vector2(0.07, 0.022)]), Transform3D(Basis(Vector3.RIGHT, PI / 2), at), BRASS, 22)
		kit.lathe_at("paint", PackedVector2Array([Vector2(0.075, 0.015), Vector2(0, 0.0155)]), Transform3D(Basis(Vector3.RIGHT, PI / 2), at), Color("fff6df"), 22)
		kit.box("paint", Vector3(0.008, 0.06, 0.004), at + Vector3(0.018 - 0.036 * i, 0.015, 0.019), RED, 0.0, Vector3(0, 0, -40 + 80 * i))
		words(["TEA", "TOAST"][i], at + Vector3(0, -0.035, 0.019), 0.028, IRON)
	# the kettle on the first cylinder
	group(Vector3(-0.5, 1.0, 0), Vector3(0, 28, 0), 1.0, func():
		kit.lathe("gloss", PackedVector2Array([Vector2(0, 0), Vector2(0.1, 0), Vector2(0.115, 0.04), Vector2(0.09, 0.12), Vector2(0.04, 0.145), Vector2(0, 0.148)]), Vector3.ZERO, BLUE, 22)
		kit.ball("metal", 0.016, Vector3(0, 0.158, 0), BRASS, Vector3.ONE, 10)
		kit.rod("gloss", Vector3(0.08, 0.05, 0), Vector3(0.175, 0.12, 0), 0.02, BLUE, 10, 0.012)
		for k in 6:
			var a := PI * k / 6.0
			var b := PI * (k + 1) / 6.0
			kit.rod("metal", Vector3(cos(a) * 0.09, 0.11 + sin(a) * 0.1, 0), Vector3(cos(b) * 0.09, 0.11 + sin(b) * 0.1, 0), 0.007, IRON, 6))
	# toast jumping out of the last one
	for k in 2:
		kit.box("cloth", Vector3(0.1, 0.11, 0.022), Vector3(0.34, 1.0 + 0.03 * k, 0.03 - 0.05 * k), Color("c98a45"), 0.01, Vector3(8 - 14 * k, 0, 6 - 9 * k))
		kit.box("cloth", Vector3(0.075, 0.085, 0.024), Vector3(0.34, 1.0 + 0.03 * k, 0.03 - 0.05 * k), Color("edcf94"), 0.008, Vector3(8 - 14 * k, 0, 6 - 9 * k))
	# socks drying on the exhaust pipe
	for i in 4:
		var x := -0.44 + i * 0.27
		var paint: Color = [RED, YELLOW, TEAL, PINK][i]
		for band in 4:
			kit.box("cloth", Vector3(0.09, 0.055, 0.05), Vector3(x, 0.8 - band * 0.052, -0.355), paint if band % 2 == 0 else CREAM, 0.012)
		kit.box("cloth", Vector3(0.15, 0.065, 0.052), Vector3(x + 0.032, 0.605, -0.355), paint, 0.024)
	sign_board("DO NOT START\nTEA IS ON", Vector3(0.24, 0.42, 0.275), Vector2(0.36, 0.2), 0.05, Vector3(0, 0, 3))
	# an oil can and a drip
	kit.lathe("metal", PackedVector2Array([Vector2(0, 0), Vector2(0.06, 0), Vector2(0.05, 0.06), Vector2(0.012, 0.09), Vector2(0.006, 0.2), Vector2(0, 0.2)]), Vector3(-0.77, 0.12, 0.25), BRASS, 16)
