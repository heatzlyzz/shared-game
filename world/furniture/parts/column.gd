@tool
extends "res://world/lib/piece.gd"
## Marble column from the floor to the ceiling.


func _build() -> void:
	var marble := Color("ece4d8")
	kit.box("gloss", Vector3(0.44, 0.1, 0.44), Vector3(0, 0.05, 0), marble, 0.014)
	kit.lathe("gloss", PackedVector2Array([Vector2(0.2, 0.1), Vector2(0.21, 0.14), Vector2(0.17, 0.2), Vector2(0.155, 0.24), Vector2(0.16, 1.2), Vector2(0.14, 2.42), Vector2(0.17, 2.47), Vector2(0.14, 2.51), Vector2(0.2, 2.62), Vector2(0, 2.62)]), Vector3.ZERO, marble, 24)
	for i in 12:
		kit.rod("gloss", Vector3(0.156, 0.26, 0).rotated(Vector3.UP, i * TAU / 12.0), Vector3(0.137, 2.4, 0).rotated(Vector3.UP, i * TAU / 12.0), 0.011, Color("fbf6ec"), 6)
	for i in 8:
		kit.ball("metal", 0.035, Vector3(0.185, 2.58, 0).rotated(Vector3.UP, i * TAU / 8.0), BRASS)
	kit.box("gloss", Vector3(0.42, 0.08, 0.42), Vector3(0, 2.66, 0), marble, 0.012)
	kit.box("metal", Vector3(0.44, 0.025, 0.44), Vector3(0, 2.71, 0), BRASS, 0.006)
	kit.box("gloss", Vector3(0.38, 0.08, 0.38), Vector3(0, 2.76, 0), marble, 0.0)
