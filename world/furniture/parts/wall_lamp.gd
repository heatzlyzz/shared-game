@tool
extends "res://world/lib/piece.gd"
## Brass wall lamp with a linen shade. Origin on the wall.


func _build() -> void:
	kit.box("metal", Vector3(0.08, 0.16, 0.015), Vector3(0, 0, 0.008), BRASS, 0.007)
	kit.rod("metal", Vector3(0, -0.02, 0.01), Vector3(0, -0.05, 0.12), 0.009, BRASS)
	kit.rod("metal", Vector3(0, -0.05, 0.12), Vector3(0, 0.03, 0.13), 0.009, BRASS)
	kit.ball("glow", 0.025, Vector3(0, 0.07, 0.13), Color(1.0, 0.75, 0.42))
	kit.lathe("shade", PackedVector2Array([Vector2(0.095, 0.01), Vector2(0.06, 0.16)]), Vector3(0, 0, 0.13), Color("f2c27a"), 28)
