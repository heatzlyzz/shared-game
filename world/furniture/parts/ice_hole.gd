@tool
extends "res://world/lib/piece.gd"
## A round hole in the ice for fishing indoors, with a rim of snow and a rod on a stand.


func _build() -> void:
	kit.lathe("plaster", PackedVector2Array([Vector2(0.62, 0), Vector2(0.58, 0.09), Vector2(0.48, 0.13), Vector2(0.4, 0.1), Vector2(0.38, 0.0)]), Vector3.ZERO, Color("eef6fb"), 36)
	kit.cylinder("gloss", 0.4, 0.4, 0.02, Vector3.ZERO, Color("1c5f86"), 36)
	kit.lathe("gloss", PackedVector2Array([Vector2(0.2, 0.021), Vector2(0.21, 0.024), Vector2(0.22, 0.021)]), Vector3(0.05, 0, 0.04), Color("8fd0e6"), 28)
	kit.lathe("gloss", PackedVector2Array([Vector2(0.09, 0.021), Vector2(0.1, 0.024), Vector2(0.11, 0.021)]), Vector3(0.05, 0, 0.04), Color("8fd0e6"), 24)
	for side: float in [-1.0, 1.0]:
		kit.rod("wood", Vector3(-0.52 + side * 0.09, 0.05, 0), Vector3(-0.52 - side * 0.05, 0.5, 0), 0.014, OAK)
	kit.rod("wood", Vector3(-0.72, 0.34, 0), Vector3(-0.02, 0.98, 0.02), 0.013, WALNUT)
	kit.cylinder("metal", 0.04, 0.04, 0.03, Vector3(-0.58, 0.43, -0.01), BRASS, 16)
	kit.rod("paper", Vector3(-0.02, 0.98, 0.02), Vector3(0.05, 0.05, 0.04), 0.0025, CREAM, 5)
	kit.ball("gloss", 0.032, Vector3(0.05, 0.05, 0.04), Color("d8453e"))
	kit.lathe("gloss", PackedVector2Array([Vector2(0.02, 0), Vector2(0.032, 0.02), Vector2(0, 0.034)]), Vector3(0.05, 0.05, 0.04), CREAM, 14)
