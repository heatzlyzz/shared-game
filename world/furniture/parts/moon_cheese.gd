@tool
extends "res://world/lib/joke.gd"
## Science has an answer. The mouse already knew. 1.35 high.


func _build() -> void:
	kit.cylinder("wood", 0.36, 0.32, 0.05, Vector3.ZERO, WALNUT, 24)
	kit.lathe("metal", PackedVector2Array([Vector2(0.06, 0), Vector2(0.04, 0.05), Vector2(0.05, 0.22), Vector2(0.1, 0.27), Vector2(0, 0.27)]), Vector3(0, 0.05, 0), BRASS, 16)
	var cheese := Color("f2c550")
	var middle := Vector3(0, 0.75, 0)
	# the moon, minus one slice
	kit.sheet("plaster", 40, 18, func(u: float, v: float) -> Vector3:
		var a := 1.1 + u * (TAU - 0.75)
		var b := (v - 0.5) * PI
		var r := 0.44
		for i in 9:
			var hole := Vector3(cos(i * 2.4) * sqrt(1.0 - pow(-0.75 + i * 0.19, 2.0)), -0.75 + i * 0.19, sin(i * 2.4) * sqrt(1.0 - pow(-0.75 + i * 0.19, 2.0)))
			var far := hole.distance_to(Vector3(cos(b) * cos(a), sin(b), cos(b) * sin(a)))
			r -= 0.08 * smoothstep(0.34, 0.16, far)
		return middle + Vector3(cos(b) * cos(a), sin(b), cos(b) * sin(a)) * r, cheese)
	for a: float in [1.1, 1.1 + TAU - 0.75]:
		kit.sheet("plaster", 14, 2, func(u: float, v: float) -> Vector3:
			var b := (u - 0.5) * PI
			return middle + Vector3(cos(b) * cos(a) * v, sin(b) * (v if absf(sin(b)) > 2.0 else 1.0), cos(b) * sin(a) * v) * 0.435, Color("f8dc84"))
		kit.sheet("plaster", 14, 2, func(u: float, v: float) -> Vector3:
			var b := (0.5 - u) * PI
			return middle + Vector3(cos(b) * cos(a) * v, sin(b), cos(b) * sin(a) * v) * 0.435, Color("f8dc84"))
	for i in 9: # the bottom of every hole
		var high := -0.75 + i * 0.19
		var hole := Vector3(cos(i * 2.4) * sqrt(1.0 - high * high), high, sin(i * 2.4) * sqrt(1.0 - high * high))
		var turn := fposmod(i * 2.4 - 1.1, TAU)
		if turn < TAU - 0.95 and turn > 0.2:
			kit.ball("plaster", 0.085, middle + hole * 0.292, cheese.darkened(0.22), Vector3.ONE, 14)
	# the mouse has planted a flag
	group(Vector3(-0.08, 1.165, 0.02), Vector3(0, 20, 0), 1.0, func():
		kit.lathe("fabric", PackedVector2Array([Vector2(0, 0), Vector2(0.055, 0.005), Vector2(0.055, 0.05), Vector2(0.03, 0.09), Vector2(0, 0.095)]), Vector3.ZERO, Color("9a95a4"), 14)
		kit.box("fabric", Vector3(0.085, 0.075, 0.09), Vector3(0, 0.115, 0.015), Color("9a95a4"), 0.034)
		kit.ball("gloss", 0.011, Vector3(0, 0.11, 0.065), PINK, Vector3.ONE, 8)
		for x: float in [-1.0, 1.0]:
			kit.cylinder("fabric", 0.034, 0.034, 0.012, Vector3(x * 0.045, 0.16, 0), Color("c9a4ae"), 14, Vector3(90, 0, 0))
		eyes(Vector3(0, 0.13, 0.058), 0.022, 0.012)
		kit.rod("wood", Vector3(0.09, -0.03, 0.02), Vector3(0.09, 0.3, 0.02), 0.007, OAK, 6)
		kit.box("fabric", Vector3(0.15, 0.09, 0.006), Vector3(0.17, 0.25, 0.02), RED, 0.002)
		words("MINE", Vector3(0.17, 0.25, 0.0245), 0.05, CREAM))
	# the missing slice, half eaten
	group(Vector3(0.3, 0.05, 0.27), Vector3(0, -30, 0), 1.0, func():
		for k in 4:
			kit.box("plaster", Vector3(0.05 + k * 0.035, 0.07, 0.045), Vector3(0, 0.035, -0.08 + k * 0.044), cheese, 0.008))
	sign_board("EXHIBIT A", Vector3(0, 0.2, 0.3), Vector2(0.34, 0.11), 0.068, Vector3(-14, 0, -2))
