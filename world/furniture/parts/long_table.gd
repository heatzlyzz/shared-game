@tool
extends "res://world/lib/piece.gd"
## Banquet table for eight, with a runner, candles and a bowl of fruit. Top at y = 0.76.

@export var runner := Color("7d2f4a")


func _build() -> void:
	kit.box("wood", Vector3(2.6, 0.055, 1.05), Vector3(0, 0.732, 0), WALNUT, 0.02)
	kit.box("wood", Vector3(2.4, 0.09, 0.85), Vector3(0, 0.66, 0), DARK_WOOD, 0.01)
	for x: float in [-0.95, 0.95]:
		kit.lathe("wood", PackedVector2Array([Vector2(0.11, 0.08), Vector2(0.11, 0.14), Vector2(0.06, 0.18), Vector2(0.13, 0.34), Vector2(0.09, 0.5), Vector2(0.13, 0.62)]), Vector3(x, 0, 0), WALNUT, 24)
		kit.box("wood", Vector3(0.14, 0.09, 0.74), Vector3(x, 0.045, 0), WALNUT, 0.03)
	kit.box("wood", Vector3(1.8, 0.07, 0.08), Vector3(0, 0.12, 0), WALNUT, 0.02)
	kit.box("fabric", Vector3(2.64, 0.008, 0.36), Vector3(0, 0.763, 0), runner, 0.003)
	for z: float in [-0.165, 0.165]:
		kit.box("metal", Vector3(2.64, 0.009, 0.014), Vector3(0, 0.764, z), BRASS, 0.002)
	for x: float in [-1.0, 1.0]:
		kit.cylinder("fabric", 0.012, 0.012, 0.1, Vector3(x * 1.325, 0.66, 0), BRASS, 8)
		candle(Vector3(x * 0.28, 0.768, 0), 0.2, true)
	kit.lathe("gloss", PackedVector2Array([Vector2(0.07, 0), Vector2(0.04, 0.03), Vector2(0.13, 0.08), Vector2(0.15, 0.12), Vector2(0.135, 0.115), Vector2(0, 0.06)]), Vector3(0, 0.768, 0), CREAM, 28)
	for i in 6:
		kit.ball("gloss", 0.042, Vector3(0.075, 0.9, 0).rotated(Vector3.UP, i * TAU / 5.0) if i < 5 else Vector3(0, 0.945, 0), [Color("c93f35"), Color("e8973a"), Color("8fae3a")][i % 3])
