@tool
extends "res://world/lib/piece.gd"
## Washing machine, 0.62 wide. Top at y = 0.86.


func _build() -> void:
	var c := Color("dcdcd6")
	kit.box("gloss", Vector3(0.6, 0.82, 0.55), Vector3(0, 0.43, 0.29), c, 0.018)
	kit.box("paint", Vector3(0.62, 0.03, 0.58), Vector3(0, 0.845, 0.29), Color("c9c6bc"), 0.01)
	kit.lathe("metal", PackedVector2Array([Vector2(0.165, 0), Vector2(0.21, 0), Vector2(0.205, 0.035), Vector2(0.17, 0.04)]), Vector3(0, 0.4, 0.56), Color("b9bcc0"), 36, Vector3(90, 0, 0))
	kit.lathe("gloss", PackedVector2Array([Vector2(0.17, 0.03), Vector2(0.12, 0.045), Vector2(0, 0.05)]), Vector3(0, 0.4, 0.56), Color("16232b"), 30, Vector3(90, 0, 0))
	kit.box("paint", Vector3(0.56, 0.12, 0.012), Vector3(0, 0.74, 0.566), Color("3b4a52"), 0.004)
	kit.cylinder("metal", 0.035, 0.032, 0.025, Vector3(0.05, 0.74, 0.57), Color("c9ccd0"), 20, Vector3(90, 0, 0))
	kit.ball("glow", 0.005, Vector3(0.2, 0.74, 0.573), Color(0.2, 0.9, 1.0), Vector3.ONE, 6)
	kit.box("paint", Vector3(0.14, 0.07, 0.01), Vector3(-0.18, 0.74, 0.572), c, 0.004)
