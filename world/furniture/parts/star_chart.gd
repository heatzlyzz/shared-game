@tool
extends "res://world/lib/piece.gd"
## A framed map of the night sky with one constellation too many: the goose.

@export var width := 1.5


func _build() -> void:
	kit.box("wood", Vector3(width, 0.95, 0.035), Vector3(0, 0, 0.018), WALNUT, 0.012)
	kit.box("metal", Vector3(width - 0.07, 0.88, 0.036), Vector3(0, 0, 0.02), BRASS, 0.008)
	kit.box("paper", Vector3(width - 0.11, 0.84, 0.01), Vector3(0, 0, 0.036), Color("1d2a5c"), 0.0)
	var random := RandomNumberGenerator.new()
	random.seed = 4
	for i in 60:
		kit.ball("paper", random.randf_range(0.003, 0.007), Vector3(random.randf_range(-0.45, 0.45) * width, random.randf_range(-0.38, 0.38), 0.042), Color("f2ecd0"), Vector3(1, 1, 0.3), 6)
	for shape: Array in [[[-0.5, 0.02], [-0.42, 0.2], [-0.32, 0.26], [-0.36, 0.1], [-0.1, 0.02], [0.02, 0.1], [-0.08, -0.16], [-0.3, -0.18], [-0.5, 0.02]], [[0.2, 0.28], [0.3, 0.16], [0.44, 0.2], [0.52, 0.06], [0.4, -0.02]], [[0.16, -0.12], [0.28, -0.26], [0.42, -0.2], [0.55, -0.3]]]:
		for i in shape.size():
			var at := Vector3(shape[i][0], shape[i][1], 0.043)
			kit.ball("glow", 0.014, at, Color(1.0, 0.9, 0.6), Vector3(1, 1, 0.4), 8)
			if i > 0:
				kit.rod("paper", Vector3(shape[i - 1][0], shape[i - 1][1], 0.043), at, 0.003, Color("9fc4e8"), 4)
