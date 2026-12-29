@tool
extends "res://world/lib/joke.gd"
## Galileo needs four more boxes and a bit of courage. 1.95 high.


func _build() -> void:
	for i in 3: # fins of cardboard
		group(Vector3(0, 0, 0), Vector3(0, i * 120 + 60, 0), 1.0, func():
			kit.box("cloth", Vector3(0.03, 0.5, 0.3), Vector3(0, 0.27, 0.38), Color("c99a62"), 0.006, Vector3(14, 0, 0))
			kit.box("paint", Vector3(0.034, 0.1, 0.3), Vector3(0, 0.1, 0.42), RED, 0.006, Vector3(14, 0, 0)))
	kit.cylinder("metal", 0.2, 0.13, 0.16, Vector3(0, 0.03, 0), IRON, 18)
	kit.box("gloss", Vector3(0.66, 0.78, 0.62), Vector3(0, 0.56, 0), Color("e9ece8"), 0.03)
	kit.lathe("metal", PackedVector2Array([Vector2(0.17, 0), Vector2(0.23, 0), Vector2(0.23, 0.04), Vector2(0.17, 0.04)]), Vector3(0, 0.55, 0.31), Color("a9afb4"), 24, Vector3(90, 0, 0))
	kit.cylinder("gloss", 0.175, 0.175, 0.02, Vector3(0, 0.55, 0.31), Color("2f4a6e"), 24, Vector3(90, 0, 0))
	group(Vector3(0, 0.52, 0.345), Vector3(0, 0, -8), 0.62, func(): # a duck for company
		kit.ball("gloss", 0.17, Vector3(0, 0.0, 0), YELLOW, Vector3(1, 0.95, 0.35))
		kit.box("gloss", Vector3(0.12, 0.035, 0.06), Vector3(0, -0.02, 0.07), Color("e8742c"), 0.014)
		eyes(Vector3(0, 0.06, 0.055), 0.055, 0.03))
	for x: float in [-0.22, -0.1, 0.24]:
		kit.cylinder("gloss", 0.03, 0.026, 0.025, Vector3(x, 0.86, 0.31), RED if x > 0 else TEAL, 12, Vector3(90, 0, 0))
	# cardboard box on top, taped together
	kit.box("cloth", Vector3(0.58, 0.5, 0.56), Vector3(0.01, 1.2, 0), Color("c99a62"), 0.008, Vector3(0, 5, 1.5))
	for k: Array in [[Vector3(0.0, 1.43, 0), Vector3(0.61, 0.05, 0.585)], [Vector3(0.0, 0.97, 0), Vector3(0.63, 0.05, 0.6)]]:
		kit.box("paint", k[1], k[0], Color("9aa4ae"), 0.004, Vector3(0, 5, 1.5))
	kit.box("paint", Vector3(0.26, 0.2, 0.012), Vector3(0.03, 1.22, 0.288), Color("2f4a6e"), 0.05, Vector3(0, 5, 1.5))
	kit.box("glow", Vector3(0.2, 0.14, 0.01), Vector3(0.03, 1.22, 0.294), Color(1.0, 0.78, 0.4), 0.04, Vector3(0, 5, 1.5))
	words("THIS WAY UP", Vector3(0.02, 1.36, 0.2895), 0.05, RED, Vector3(0, 5, -4))
	# nose: a traffic cone, nobody asks where from
	kit.box("paint", Vector3(0.46, 0.04, 0.46), Vector3(0, 1.48, 0), Color("ef7a2f"), 0.012)
	kit.lathe("paint", PackedVector2Array([Vector2(0.17, 0), Vector2(0.115, 0.17)]), Vector3(0, 1.5, 0), Color("ef7a2f"), 20)
	kit.lathe("paint", PackedVector2Array([Vector2(0.115, 0), Vector2(0.075, 0.12)]), Vector3(0, 1.67, 0), CREAM, 20)
	kit.lathe("paint", PackedVector2Array([Vector2(0.075, 0), Vector2(0.03, 0.14), Vector2(0, 0.145)]), Vector3(0, 1.79, 0), Color("ef7a2f"), 20)
	kit.rod("metal", Vector3(0.33, 0.8, 0.1), Vector3(0.44, 1.5, 0.1), 0.01, Color("a9afb4"), 6)
	kit.rod("metal", Vector3(0.38, 1.5, 0.1), Vector3(0.5, 1.5, 0.1), 0.01, Color("a9afb4"), 6)
	sign_board("MOON OR LAUNDRY", Vector3(-0.02, 0.24, 0.335), Vector2(0.56, 0.12), 0.06, Vector3(0, 0, 2))
