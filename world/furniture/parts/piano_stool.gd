@tool
extends "res://world/lib/piece.gd"
## Round piano stool, 0.5 m tall.


func _build() -> void:
	kit.lathe("fabric", PackedVector2Array([Vector2(0, 0.42), Vector2(0.17, 0.42), Vector2(0.187, 0.432), Vector2(0.192, 0.45), Vector2(0.184, 0.47), Vector2(0.16, 0.486), Vector2(0.1, 0.497), Vector2(0.02, 0.492), Vector2(0, 0.488)]), Vector3.ZERO, Color("a83a34"), 36)
	kit.ball("fabric", 0.016, Vector3(0, 0.491, 0), BRASS, Vector3(1, 0.5, 1), 12)
	for i in 8: # stitched folds to the button
		var a := TAU * i / 8.0
		kit.rod("fabric", Vector3(cos(a) * 0.018, 0.4925, sin(a) * 0.018), Vector3(cos(a) * 0.12, 0.4935, sin(a) * 0.12), 0.0028, Color("7d2622"), 5)
	kit.lathe("wood", PackedVector2Array([Vector2(0, 0.382), Vector2(0.165, 0.382), Vector2(0.18, 0.39), Vector2(0.18, 0.41), Vector2(0.17, 0.42)]), Vector3.ZERO, DARK_WOOD, 32)
	for i in 20:
		var a := TAU * i / 20.0
		kit.ball("metal", 0.0065, Vector3(cos(a) * 0.187, 0.428, sin(a) * 0.187), BRASS, Vector3.ONE, 8)
	# the screw that turns it up and down, and a turned post
	kit.cylinder("metal", 0.015, 0.015, 0.08, Vector3(0, 0.345, 0), Color("8d9296"), 16)
	for i in 5:
		kit.cylinder("metal", 0.018, 0.018, 0.004, Vector3(0, 0.32 + i * 0.013, 0), Color("a9afb4"), 16)
	kit.lathe("wood", PackedVector2Array([Vector2(0, 0.075), Vector2(0.018, 0.078), Vector2(0.026, 0.09), Vector2(0.02, 0.104), Vector2(0.036, 0.115), Vector2(0.044, 0.135), Vector2(0.044, 0.165), Vector2(0.03, 0.182), Vector2(0.027, 0.195), Vector2(0.042, 0.215), Vector2(0.044, 0.24), Vector2(0.032, 0.268), Vector2(0.026, 0.285), Vector2(0.036, 0.297), Vector2(0.034, 0.31), Vector2(0, 0.312)]), Vector3.ZERO, DARK_WOOD, 24)
	for i in 4: # curved legs on brass claws
		var a := TAU * (i + 0.5) / 4.0
		var way := Vector3(cos(a), 0, sin(a))
		var line := [Vector3(0.03, 0.15, 0), Vector3(0.07, 0.165, 0), Vector3(0.115, 0.13, 0), Vector3(0.145, 0.07, 0), Vector3(0.175, 0.028, 0), Vector3(0.198, 0.02, 0)]
		for k in line.size() - 1:
			var wide: float = [0.024, 0.023, 0.02, 0.017, 0.015][k]
			kit.rod("wood", way * line[k].x + Vector3.UP * line[k].y, way * line[k + 1].x + Vector3.UP * line[k + 1].y, wide, DARK_WOOD, 12, wide - 0.002)
			kit.ball("wood", wide - 0.001, way * line[k + 1].x + Vector3.UP * line[k + 1].y, DARK_WOOD, Vector3.ONE, 12)
		kit.ball("metal", 0.019, way * 0.198 + Vector3.UP * 0.018, BRASS, Vector3(1, 0.9, 1), 12)
