@tool
extends "res://world/lib/joke.gd"
## The scarf Gordon began in 1974. It has not ended yet. 0.85 high.


func _build() -> void:
	kit.lathe("cloth", PackedVector2Array([Vector2(0, 0), Vector2(0.3, 0), Vector2(0.35, 0.05), Vector2(0.38, 0.36), Vector2(0.41, 0.38), Vector2(0.4, 0.42), Vector2(0.36, 0.41), Vector2(0.34, 0.34), Vector2(0, 0.3)]), Vector3(-0.35, 0, -0.1), Color("b98a55"), 22)
	for ring in 5:
		for i in 22:
			var a := (i + (ring % 2) * 0.5) * TAU / 22.0
			kit.box("cloth", Vector3(0.075, 0.055, 0.02), Vector3(-0.35 + cos(a) * (0.352 + ring * 0.007), 0.07 + ring * 0.066, -0.1 + sin(a) * (0.352 + ring * 0.007)), Color("a5743f") if i % 2 else Color("c99f67"), 0.008, Vector3(0, 90.0 - rad_to_deg(a), 0))
	for ball: Array in [[Vector3(-0.5, 0.44, 0.0), 0.17, PINK], [Vector3(-0.2, 0.43, -0.2), 0.16, TEAL], [Vector3(-0.27, 0.46, 0.08), 0.14, YELLOW], [Vector3(0.55, 0.13, -0.28), 0.13, RED]]:
		kit.ball("fabric", ball[1], ball[0], ball[2], Vector3.ONE, 16)
		for i in 9: # the thread around it
			var side := Vector3(cos(i * 1.3), sin(i * 2.1) * 0.7, sin(i * 1.3)).normalized()
			var other := side.cross(Vector3(0.3, 1, 0.2)).normalized()
			for k in 10:
				var b := k * TAU / 10.0
				var c := (k + 1) * TAU / 10.0
				kit.rod("fabric", ball[0] + (side * cos(b) + other * sin(b)) * ball[1] * 1.01, ball[0] + (side * cos(c) + other * sin(c)) * ball[1] * 1.01, 0.007, ball[2].lightened(0.16), 4)
	# needles as long as arms
	for x: float in [-1.0, 1.0]:
		kit.rod("wood", Vector3(-0.35 - x * 0.12, 0.4, 0.0), Vector3(-0.35 + x * 0.3, 0.86, 0.05), 0.014, Color("d9b070"), 8, 0.008)
		kit.ball("gloss", 0.036, Vector3(-0.35 + x * 0.3, 0.86, 0.05), RED)
	# the scarf climbs out and goes for a walk
	var shape := func(u: float, v: float) -> Vector3:
		var s := u * 6.0
		var x := -0.35 + clampf(s - 0.4, 0, 6) * 0.26 + sin(s * 1.5) * 0.06
		var y := 0.03 + maxf(0.0, 0.44 - pow(s - 0.5, 2.0) * 0.34) + 0.022 * absf(sin(s * 4.0))
		return Vector3(x, y, 0.22 + sin(s * 1.05) * 0.14 + (0.5 - v) * 0.24)
	for i in 12:
		var from := i / 12.0
		kit.sheet("fabric", 4, 3, func(u: float, v: float) -> Vector3: return shape.call(from + u / 12.0, v), [PINK, CREAM, TEAL, YELLOW][i % 4])
	for i in 8:
		var end: Vector3 = shape.call(1.0, (i + 0.5) / 8.0)
		kit.rod("fabric", end, end + Vector3(0.1, -0.02, 0.01 * (i - 4)), 0.007, PINK, 5)
