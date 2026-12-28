@tool
extends "res://world/lib/piece.gd"
## Flat patch of wall tiles. Origin on the wall at the bottom middle.

@export var size := Vector2(3.4, 0.56)
@export var tiles := "tiles_splash"


func _build() -> void:
	kit.box(tiles, Vector3(size.x, size.y, 0.012), Vector3(0, size.y / 2, 0.006), Color.WHITE, 0.0)
