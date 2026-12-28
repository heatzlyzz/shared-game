@tool
extends "res://world/lib/piece.gd"
## Oval brass mirror. Origin on the wall in its middle.


func _build() -> void:
	var stretch := Transform3D(Basis.from_scale(Vector3(1, 1.3, 1)) * Basis.from_euler(Vector3(PI / 2, 0, 0)), Vector3.ZERO)
	kit.lathe_at("metal", PackedVector2Array([Vector2(0.29, 0), Vector2(0.34, 0), Vector2(0.345, 0.02), Vector2(0.31, 0.03), Vector2(0.295, 0.012)]), stretch, BRASS, 44)
	kit.lathe_at("gloss", PackedVector2Array([Vector2(0.3, 0), Vector2(0.3, 0.008), Vector2(0, 0.008)]), stretch, Color("8fa5ad"), 44)
