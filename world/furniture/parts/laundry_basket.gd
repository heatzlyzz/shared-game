@tool
extends "res://world/lib/piece.gd"
## Wicker laundry basket with towels spilling out.


func _build() -> void:
	kit.lathe("fabric", PackedVector2Array([Vector2(0, 0), Vector2(0.17, 0), Vector2(0.2, 0.3), Vector2(0.22, 0.52), Vector2(0.2, 0.52), Vector2(0.19, 0.4), Vector2(0, 0.4)]), Vector3.ZERO, Color("a37c4c"), 26)
	for y: float in [0.1, 0.2, 0.3, 0.4, 0.5]:
		var r := 0.175 + y * 0.09
		kit.lathe("fabric", PackedVector2Array([Vector2(r, y - 0.012), Vector2(r + 0.012, y), Vector2(r, y + 0.012)]), Vector3.ZERO, Color("8a6539"), 26)
	kit.ball("fabric", 0.14, Vector3(-0.04, 0.47, 0.02), Color("d9cfc0"), Vector3(1.1, 0.7, 1))
	kit.ball("fabric", 0.11, Vector3(0.08, 0.51, -0.04), Color("c9694a"), Vector3(1, 0.7, 1.1))
	kit.ball("fabric", 0.09, Vector3(0.02, 0.53, 0.1), Color("5f8b98"), Vector3(1.2, 0.6, 1))
