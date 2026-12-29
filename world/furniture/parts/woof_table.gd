@tool
extends "res://world/lib/joke.gd"
## Sir Woofs dines at eight, alone, with candlelight. 0.95 high.


func _build() -> void:
	kit.cylinder("wood", 0.2, 0.17, 0.04, Vector3.ZERO, WALNUT, 20)
	kit.lathe("wood", PackedVector2Array([Vector2(0.1, 0), Vector2(0.045, 0.08), Vector2(0.07, 0.2), Vector2(0.05, 0.36), Vector2(0, 0.36)]), Vector3(0, 0.04, 0), WALNUT, 16)
	kit.cylinder("wood", 0.34, 0.34, 0.03, Vector3(0, 0.4, 0), WALNUT, 28)
	kit.cylinder("cloth", 0.355, 0.355, 0.012, Vector3(0, 0.43, 0), Color("f4eef6"), 28)
	for i in 12: # the cloth hangs down, with a purple hem
		var a := i * TAU / 12.0
		var long := 0.16 + 0.05 * (i % 2)
		var turn := Vector3(0, 90.0 - rad_to_deg(a), 0)
		kit.box("cloth", Vector3(0.175, long, 0.01), Vector3(cos(a) * 0.35, 0.438 - long / 2.0, sin(a) * 0.35), Color("f4eef6") if i % 2 else Color("e6dcee"), 0.004, turn)
		kit.box("cloth", Vector3(0.177, 0.02, 0.014), Vector3(cos(a) * 0.35, 0.438 - long, sin(a) * 0.35), Color("7a3aa8"), 0.004, turn)
	# golden bowl with one enormous sausage
	kit.lathe("metal", PackedVector2Array([Vector2(0, 0), Vector2(0.15, 0), Vector2(0.17, 0.02), Vector2(0.14, 0.075), Vector2(0.12, 0.075), Vector2(0.11, 0.04), Vector2(0, 0.035)]), Vector3(-0.02, 0.442, 0.08), GOLD, 22)
	words("WOOF", Vector3(-0.02, 0.476, 0.242), 0.04, DARK_WOOD, Vector3(-22, 0, 0))
	var last := Vector3(-0.2, 0.56, 0.08)
	for i in range(1, 11):
		var t := i / 10.0
		var next := Vector3(-0.2 + t * 0.36, 0.56 - sin(t * PI) * 0.045, 0.08)
		kit.rod("gloss", last, next, 0.034, Color("b5523a"), 12)
		last = next
	for x: float in [-0.2, 0.16]:
		kit.ball("gloss", 0.036, Vector3(x, 0.56, 0.08), Color("b5523a"), Vector3.ONE, 12)
	for i in 4:
		kit.box("gloss", Vector3(0.012, 0.012, 0.05), Vector3(-0.12 + i * 0.065, 0.562 - 0.012 * (1 + i % 2), 0.08), Color("7a2f22"), 0.004, Vector3(0, 28, 0))
	# knife, fork, and a glass of the best tap water
	for x: float in [-0.23, 0.2]:
		kit.rod("metal", Vector3(x, 0.45, 0.2), Vector3(x * 1.02, 0.45, 0.06), 0.007, Color("c9ced4"), 6)
	kit.box("metal", Vector3(0.028, 0.006, 0.05), Vector3(-0.236, 0.45, 0.04), Color("c9ced4"), 0.002)
	kit.box("metal", Vector3(0.018, 0.006, 0.07), Vector3(0.205, 0.45, 0.03), Color("c9ced4"), 0.002)
	kit.lathe("gloss", PackedVector2Array([Vector2(0, 0), Vector2(0.04, 0), Vector2(0.008, 0.015), Vector2(0.008, 0.07), Vector2(0.045, 0.11), Vector2(0.04, 0.17), Vector2(0, 0.15)]), Vector3(0.2, 0.442, -0.1), Color("a9d4e6"), 14)
	# candlestick shaped like a bone
	kit.lathe("metal", PackedVector2Array([Vector2(0, 0), Vector2(0.065, 0), Vector2(0.06, 0.012), Vector2(0.014, 0.025), Vector2(0.014, 0.19), Vector2(0, 0.19)]), Vector3(-0.08, 0.442, -0.17), GOLD, 16)
	for x: float in [-0.02, 0.02]:
		kit.ball("metal", 0.026, Vector3(-0.08 + x, 0.635, -0.17), GOLD, Vector3.ONE, 10)
	candle(Vector3(-0.08, 0.655, -0.17), 0.14, true)
	# velvet cushion to sit on
	kit.pillow(Vector2(0.4, 0.34), 0.16, Vector3(0, 0.08, -0.36), Color("7a3aa8"), Vector3(-90, 0, 0))
	sign_board("RESERVED FOR\nA VERY GOOD BOY", Vector3(0.12, 0.19, 0.37), Vector2(0.4, 0.13), 0.05, Vector3(-8, 0, -3))
