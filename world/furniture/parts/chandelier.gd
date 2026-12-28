@tool
extends "res://world/lib/piece.gd"
## Crystal chandelier with eight candles. The origin is on the ceiling.

@export var drop := 0.75


func _build() -> void:
	kit.cylinder("metal", 0.09, 0.07, 0.03, Vector3(0, -0.03, 0), BRASS)
	kit.rod("metal", Vector3(0, -drop + 0.2, 0), Vector3.ZERO, 0.009, BRASS, 8)
	kit.lathe("metal", PackedVector2Array([Vector2(0, -0.12), Vector2(0.04, -0.08), Vector2(0.02, -0.03), Vector2(0.08, 0.02), Vector2(0.03, 0.09), Vector2(0.05, 0.14), Vector2(0.012, 0.22)]), Vector3(0, -drop, 0), BRASS, 24)
	kit.lathe("metal", PackedVector2Array([Vector2(0.42, -0.01), Vector2(0.435, 0), Vector2(0.42, 0.01), Vector2(0.41, 0)]), Vector3(0, -drop, 0), BRASS, 40)
	for i in 8:
		var way := Vector3(1, 0, 0).rotated(Vector3.UP, i * TAU / 8.0)
		var out := Vector3(0, -drop, 0) + way * 0.42
		kit.rod("metal", Vector3(0, -drop + 0.02, 0) + way * 0.05, Vector3(0, -drop - 0.06, 0) + way * 0.24, 0.011, BRASS, 8)
		kit.rod("metal", Vector3(0, -drop - 0.06, 0) + way * 0.24, out, 0.011, BRASS, 8)
		kit.rod("glass", Vector3(0, -drop + 0.2, 0), out, 0.006, Color(0.9, 0.97, 1.0), 6)
		candle(out, 0.09, true)
		kit.ball("glass", 0.022, out - Vector3(0, 0.05, 0), Color(0.9, 0.97, 1.0), Vector3(1, 1.6, 1), 8)
	kit.ball("glass", 0.05, Vector3(0, -drop - 0.16, 0), Color(0.9, 0.97, 1.0))
