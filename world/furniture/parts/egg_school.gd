@tool
extends "res://world/lib/joke.gd"
## Lessons start before hatching here. 1.3 high.


func _build() -> void:
	for x: float in [-0.56, 0.56]:
		kit.box("wood", Vector3(0.045, 1.2, 0.045), Vector3(x, 0.6, -0.42), OAK, 0.008, Vector3(-3, 0, 0))
		kit.box("wood", Vector3(0.05, 0.04, 0.36), Vector3(x, 0.02, -0.4), OAK, 0.008)
	kit.box("wood", Vector3(1.16, 0.72, 0.035), Vector3(0, 0.88, -0.4), OAK, 0.012, Vector3(-3, 0, 0))
	kit.box("plaster", Vector3(1.06, 0.62, 0.012), Vector3(0, 0.88, -0.38), Color("2f4f45"), 0.0, Vector3(-3, 0, 0))
	words("1 HONK + 1 HONK\n= 2 HONK", Vector3(0, 0.9, -0.3715), 0.11, Color("eef2ea"), Vector3(-3, 0, 0))
	kit.box("wood", Vector3(0.9, 0.025, 0.06), Vector3(0, 0.51, -0.36), OAK, 0.006)
	kit.box("paper", Vector3(0.09, 0.02, 0.02), Vector3(0.25, 0.532, -0.36), CREAM, 0.005)
	var shells: Array[Color] = [Color("f0dfb8"), Color("b9d8cf"), Color("e9b9a4")]
	for i in 3:
		group(Vector3((i - 1) * 0.5, 0, 0.18 + (0.08 if i == 1 else 0.0)), Vector3(0, 180 + [14, 0, -12][i], 0), 1.0, func():
			# desk
			kit.box("wood", Vector3(0.36, 0.025, 0.2), Vector3(0, 0.34, 0.2), Color("c99f67"), 0.008, Vector3(6, 0, 0))
			for x: float in [-0.15, 0.15]:
				kit.rod("metal", Vector3(x, 0, 0.26), Vector3(x, 0.33, 0.22), 0.011, IRON, 6)
				kit.rod("metal", Vector3(x, 0.012, 0.26), Vector3(x, 0.012, -0.08), 0.011, IRON, 6)
				kit.rod("metal", Vector3(x, 0.012, -0.08), Vector3(x, 0.2, -0.05), 0.011, IRON, 6)
			kit.box("wood", Vector3(0.32, 0.03, 0.2), Vector3(0, 0.2, -0.03), Color("c99f67"), 0.01)
			kit.box("paper", Vector3(0.11, 0.008, 0.08), Vector3(-0.05, 0.36, 0.2), CREAM, 0.0, Vector3(6, 14, 0))
			# pupil
			kit.ball("gloss", 0.12, Vector3(0, 0.36, -0.02), shells[i], Vector3(0.95, 1.3, 0.95), 20)
			for k in 6:
				var way := Vector3(cos(k * 2.4), 0.7 - k * 0.2, sin(k * 2.4)).normalized()
				kit.ball("paint", 0.01, Vector3(0, 0.36, -0.02) + way * Vector3(0.113, 0.154, 0.113), shells[i].darkened(0.3), Vector3.ONE, 6)
			# the one in the middle is not paying attention
			group(Vector3(0, 0.39, -0.02), Vector3(0, 165 if i == 1 else 0, 0), 1.0, eyes.bind(Vector3(0, 0, 0.105), 0.035, 0.022, i == 2))
			if i == 0:
				kit.lathe("fabric", PackedVector2Array([Vector2(0, 0.0), Vector2(0.085, 0), Vector2(0.09, 0.02), Vector2(0.06, 0.06), Vector2(0, 0.07)]), Vector3(0, 0.475, -0.02), RED, 16)
				kit.box("fabric", Vector3(0.1, 0.01, 0.07), Vector3(0, 0.485, 0.08), RED, 0.004)
			elif i == 1:
				bow(Vector3(0, 0.52, 0), 0.07, PINK))
	# an apple for the teacher
	kit.ball("gloss", 0.05, Vector3(-0.3, 0.57, -0.35), RED, Vector3(1, 0.9, 1))
	kit.rod("wood", Vector3(-0.3, 0.6, -0.35), Vector3(-0.29, 0.64, -0.35), 0.005, WALNUT, 5)
