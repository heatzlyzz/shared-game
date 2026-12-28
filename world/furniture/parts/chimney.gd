@tool
extends "res://world/lib/piece.gd"
## Brick chimney breast above the mantel, with a round mirror. Origin at the wall, mantel height.

@export var width := 1.7
@export var height := 1.6
@export var depth := 0.33


func _build() -> void:
	kit.box("brick", Vector3(width, height, depth), Vector3(0, height / 2, depth / 2), Color.WHITE, 0.0)
	for step: Array in [[0.05, 0.12], [0.1, 0.075], [0.14, 0.035]]:
		kit.box("paint", Vector3(width + step[1] * 2, 0.05, depth + step[1] - 0.004), Vector3(0, height + 0.022 - step[0], (depth + step[1]) / 2 + 0.002), Color("d9ccb4"), 0.012)
	var ring := PackedVector2Array([Vector2(0.27, 0), Vector2(0.36, 0), Vector2(0.375, 0.02),
			Vector2(0.35, 0.04), Vector2(0.3, 0.03), Vector2(0.285, 0.012)])
	kit.lathe("metal", ring, Vector3(0, 0.8, depth), BRASS, 40, Vector3(90, 0, 0))
	kit.cylinder("gloss", 0.29, 0.29, 0.012, Vector3(0, 0.8, depth), Color("5d6c78"), 40, Vector3(90, 0, 0))
