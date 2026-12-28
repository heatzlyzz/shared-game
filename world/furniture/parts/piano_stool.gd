@tool
extends "res://world/lib/piece.gd"
## Round piano stool, 0.5 m tall.


func _build() -> void:
	kit.lathe("fabric", PackedVector2Array([Vector2(0, 0.42), Vector2(0.17, 0.42), Vector2(0.19, 0.45), Vector2(0.17, 0.485), Vector2(0.1, 0.5), Vector2(0, 0.5)]), Vector3.ZERO, Color("7d2e2a"), 28)
	kit.cylinder("wood", 0.175, 0.175, 0.03, Vector3(0, 0.395, 0), DARK_WOOD, 28)
	kit.lathe("wood", PackedVector2Array([Vector2(0.03, 0.1), Vector2(0.045, 0.2), Vector2(0.025, 0.3), Vector2(0.04, 0.4)]), Vector3.ZERO, DARK_WOOD, 14)
	for i in 4:
		var a := TAU * (i + 0.5) / 4.0
		kit.rod("wood", Vector3(0, 0.15, 0), Vector3(cos(a) * 0.19, 0.01, sin(a) * 0.19), 0.024, DARK_WOOD, 10, 0.016)
