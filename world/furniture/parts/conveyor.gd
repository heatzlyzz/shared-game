@tool
extends "res://world/lib/piece.gd"
## A short conveyor belt with toys on their way to being finished. Belt at y = 0.7.


func _build() -> void:
	var steel := Color("8fa3ad")
	for z: float in [-0.28, 0.28]:
		kit.box("metal", Vector3(2.4, 0.12, 0.04), Vector3(0, 0.66, z), Color("3f78a8"), 0.01)
	kit.box("fabric", Vector3(2.32, 0.03, 0.5), Vector3(0, 0.695, 0), Color("2d3038"), 0.012)
	for x: float in [-1.16, 1.16]:
		kit.rod("metal", Vector3(x, 0.66, -0.26), Vector3(x, 0.66, 0.26), 0.05, steel)
	for i in 7:
		kit.box("fabric", Vector3(0.02, 0.034, 0.5), Vector3(-1.0 + i * 0.33, 0.696, 0), Color("454a55"), 0.0)
	for x: float in [-1.0, 0.0, 1.0]:
		for z: float in [-0.24, 0.24]:
			kit.rod("metal", Vector3(x, 0.0, z), Vector3(x, 0.62, z), 0.024, steel)
			kit.cylinder("metal", 0.05, 0.04, 0.02, Vector3(x, 0, z), IRON, 14)
	kit.lathe("metal", PackedVector2Array([Vector2(0.1, 0), Vector2(0.12, 0.012), Vector2(0.1, 0.024), Vector2(0, 0.024)]), Vector3(1.0, 0.5, 0.3), BRASS, 24, Vector3(90, 0, 0))
	kit.box("metal", Vector3(0.26, 0.2, 0.2), Vector3(1.0, 0.34, 0.1), Color("d8553f"), 0.02)
	for i in 3: # robots in three stages
		var x := -0.75 + i * 0.62
		kit.box("gloss", Vector3(0.14, 0.15, 0.1), Vector3(x, 0.8, 0), [Color("c8ccd0"), Color("3f9a9a"), Color("3f9a9a")][i], 0.014)
		for s: float in [-0.04, 0.04]:
			kit.box("gloss", Vector3(0.045, 0.03, 0.12), Vector3(x + s, 0.72, 0.01), IRON, 0.008)
		if i > 0:
			kit.box("gloss", Vector3(0.12, 0.09, 0.09), Vector3(x, 0.925, 0), Color("e8b23a"), 0.014)
			for s: float in [-0.028, 0.028]:
				kit.ball("glow", 0.013, Vector3(x + s, 0.935, 0.045), Color(0.5, 1.0, 0.8))
		if i > 1:
			kit.rod("metal", Vector3(x, 0.97, 0), Vector3(x, 1.03, 0), 0.005, IRON)
			kit.ball("gloss", 0.015, Vector3(x, 1.035, 0), Color("d8453e"))
			for s: float in [-0.1, 0.1]:
				kit.rod("gloss", Vector3(x + s * 0.7, 0.85, 0), Vector3(x + s, 0.76, 0.05), 0.014, Color("d8453e"))
