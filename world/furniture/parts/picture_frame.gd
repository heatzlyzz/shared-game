@tool
extends "res://world/lib/piece.gd"
## Framed painting. The origin is the middle of the back.

enum Painting { SUNSET, CAT, SHAPES, SEA }

@export var painting := Painting.SUNSET
@export var size := Vector2(0.5, 0.4)
@export var frame_color := Color("c99a4b")


func _build() -> void:
	var t := 0.045
	for side: float in [-1.0, 1.0]:
		kit.box("wood", Vector3(size.x + t * 2, t, 0.035), Vector3(0, (size.y + t) / 2 * side, 0.0175), frame_color, 0.012)
		kit.box("wood", Vector3(t, size.y + t * 2, 0.035), Vector3((size.x + t) / 2 * side, 0, 0.0175), frame_color, 0.012)
	kit.box("paper", Vector3(size.x, size.y, 0.01), Vector3(0, 0, 0.008), CREAM, 0.0)
	var mount := minf(size.x, size.y) * 0.1
	kit.quad("picture", size - Vector2.ONE * mount * 2, Vector3(0, 0, 0.0145), Color(painting * 0.25, 1, 1))
