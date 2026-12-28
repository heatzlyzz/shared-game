@tool
extends "res://world/lib/piece.gd"
## Sewing table with an old black machine, thread and half a pair of trousers. Top at y = 0.76.


func _build() -> void:
	kit.box("wood", Vector3(1.3, 0.045, 0.56), Vector3(0, 0.738, 0), OAK, 0.014)
	for x: float in [-1.0, 1.0]: # iron legs with a treadle in between
		for z: float in [-0.2, 0.2]:
			kit.rod("metal", Vector3(x * 0.52, 0.02, z * 1.1), Vector3(x * 0.46, 0.72, z * 0.4), 0.018, IRON)
		kit.rod("metal", Vector3(x * 0.52, 0.03, -0.23), Vector3(x * 0.52, 0.03, 0.23), 0.018, IRON)
	kit.box("metal", Vector3(0.44, 0.02, 0.26), Vector3(0, 0.1, 0.03), IRON, 0.006, Vector3(10, 0, 0))
	kit.rod("metal", Vector3(-0.5, 0.14, -0.12), Vector3(0.5, 0.14, -0.12), 0.012, IRON)
	kit.lathe("metal", PackedVector2Array([Vector2(0.17, -0.012), Vector2(0.19, 0), Vector2(0.17, 0.012), Vector2(0.15, 0)]), Vector3(0.3, 0.32, -0.12), IRON, 28, Vector3(0, 0, 90))
	var black := Color("1f2233")
	kit.box("gloss", Vector3(0.42, 0.035, 0.18), Vector3(0.05, 0.778, -0.05), black, 0.012)
	kit.box("gloss", Vector3(0.09, 0.2, 0.1), Vector3(0.21, 0.88, -0.05), black, 0.03)
	kit.box("gloss", Vector3(0.36, 0.075, 0.085), Vector3(0.05, 0.985, -0.05), black, 0.034)
	kit.box("gloss", Vector3(0.065, 0.15, 0.08), Vector3(-0.11, 0.92, -0.05), black, 0.024)
	kit.rod("metal", Vector3(-0.11, 0.8, -0.05), Vector3(-0.11, 0.86, -0.05), 0.006, CREAM)
	kit.box("metal", Vector3(0.2, 0.02, 0.088), Vector3(0.06, 0.985, -0.05), BRASS, 0.004)
	kit.lathe("metal", PackedVector2Array([Vector2(0.05, -0.012), Vector2(0.068, 0), Vector2(0.05, 0.012), Vector2(0, 0.012)]), Vector3(0.275, 0.94, -0.05), BRASS, 24, Vector3(0, 0, -90))
	for i in 4:
		var at := Vector3(0.4 + 0.075 * (i % 2), 0.76, -0.16 + 0.08 * (i / 2))
		kit.cylinder("wood", 0.025, 0.025, 0.006, at, OAK, 12)
		kit.cylinder("fabric", 0.02, 0.02, 0.055, at, [Color("d8453e"), Color("3f9a9a"), Color("e8b23a"), Color("7a5bb0")][i], 12)
	var cloth := func(u: float, v: float) -> Vector3:
		return Vector3(-0.56 + u * 0.4, 0.768 + 0.02 * sin(u * 9.0) * v - maxf(0.0, v - 0.72) * 1.3, -0.16 + minf(v, 0.76) * 0.58 + 0.01 * sin(u * 14.0))
	kit.sheet("fabric", 16, 14, cloth, Color("c9568a"))
