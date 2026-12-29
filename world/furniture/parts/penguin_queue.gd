@tool
extends "res://world/lib/joke.gd"
## They have been waiting since Tuesday. 1.3 high.


func _build() -> void:
	var penguin := func(scarf: Color, asleep: bool):
		kit.lathe("wood", PackedVector2Array([Vector2(0, 0.03), Vector2(0.13, 0.04), Vector2(0.175, 0.14), Vector2(0.165, 0.32), Vector2(0.11, 0.45), Vector2(0.115, 0.53), Vector2(0.1, 0.61), Vector2(0.05, 0.66), Vector2(0, 0.665)]), Vector3.ZERO, Color("33405c"), 20)
		kit.ball("paint", 0.165, Vector3(0, 0.23, 0.055), Color("f2efe6"), Vector3(0.88, 1.16, 0.88), 20)
		kit.box("paint", Vector3(0.15, 0.1, 0.06), Vector3(0, 0.55, 0.08), Color("f2efe6"), 0.03)
		eyes(Vector3(0, 0.57, 0.108), 0.036, 0.021, asleep)
		kit.box("gloss", Vector3(0.055, 0.03, 0.09), Vector3(0, 0.525, 0.135), Color("f0963a"), 0.012, Vector3(8, 0, 0))
		for x: float in [-1.0, 1.0]:
			kit.box("wood", Vector3(0.03, 0.26, 0.12), Vector3(x * 0.175, 0.29, 0), Color("33405c"), 0.014, Vector3(0, 0, x * 14.0))
			kit.box("paint", Vector3(0.1, 0.03, 0.15), Vector3(x * 0.075, 0.015, 0.07), Color("f0963a"), 0.013, Vector3(0, x * 12.0, 0))
		kit.lathe("fabric", PackedVector2Array([Vector2(0.105, 0), Vector2(0.145, 0.02), Vector2(0.14, 0.055), Vector2(0.105, 0.07)]), Vector3(0, 0.425, 0), scarf, 18)
		kit.box("fabric", Vector3(0.06, 0.2, 0.025), Vector3(0.07, 0.35, 0.135), scarf, 0.01, Vector3(12, 0, 7))
	for i in 3:
		group(Vector3(-0.55 + i * 0.45, 0, 0.05 - i * 0.03), Vector3(0, [34, 58, 20][i], [0, 3, -4][i]), [1.0, 1.15, 0.88][i], penguin.bind([RED, YELLOW, GREEN][i], i == 1))
	# a cup of tea and a newspaper for the long wait
	kit.box("paper", Vector3(0.2, 0.26, 0.012), Vector3(-0.38, 0.32, 0.24), CREAM, 0.0, Vector3(-18, 30, 6))
	words("COLD!\nAGAIN", Vector3(-0.376, 0.325, 0.249), 0.05, IRON, Vector3(-18, 30, 6))
	# ticket post
	kit.cylinder("metal", 0.13, 0.12, 0.03, Vector3(0.72, 0, 0), IRON)
	kit.rod("paint", Vector3(0.72, 0.03, 0), Vector3(0.72, 1.0, 0), 0.022, RED, 10)
	kit.box("paint", Vector3(0.34, 0.27, 0.07), Vector3(0.72, 1.1, 0), Color("33405c"), 0.02)
	kit.box("paint", Vector3(0.28, 0.12, 0.012), Vector3(0.72, 1.06, 0.038), IRON, 0.004)
	words("7", Vector3(0.72, 1.06, 0.0455), 0.13, Color("ffb84a"))
	words("NOW SERVING", Vector3(0.72, 1.185, 0.0365), 0.043, CREAM)
	kit.box("gloss", Vector3(0.12, 0.11, 0.12), Vector3(0.72, 0.8, 0.03), RED, 0.035)
	kit.box("paper", Vector3(0.045, 0.1, 0.004), Vector3(0.72, 0.73, 0.1), CREAM, 0.0, Vector3(-20, 0, 0))
	words("912", Vector3(0.72, 0.725, 0.1035), 0.03, IRON, Vector3(-20, 0, 0))
