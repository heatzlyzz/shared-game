@tool
extends "res://world/lib/joke.gd"
## Twenty glasses, one napkin, no plan. 1.55 high.


func _build() -> void:
	kit.lathe("wood", PackedVector2Array([Vector2(0, 0), Vector2(0.3, 0), Vector2(0.3, 0.04), Vector2(0.07, 0.1), Vector2(0.05, 0.3), Vector2(0.09, 0.5), Vector2(0.05, 0.62), Vector2(0.1, 0.68), Vector2(0, 0.68)]), Vector3.ZERO, WALNUT, 20)
	kit.cylinder("wood", 0.46, 0.46, 0.035, Vector3(0, 0.68, 0), WALNUT, 28)
	kit.cylinder("cloth", 0.48, 0.48, 0.012, Vector3(0, 0.713, 0), Color("f0e8f6"), 28)
	for i in 14:
		var a := i * TAU / 14.0
		kit.box("cloth", Vector3(0.2, 0.13 + 0.05 * (i % 2), 0.008), Vector3(cos(a) * 0.475, 0.655 - 0.025 * (i % 2), sin(a) * 0.475), Color("f0e8f6") if i % 2 else Color("e2d4ee"), 0.004, Vector3(0, 90.0 - rad_to_deg(a), 0))
	var drinks: Array[Color] = [Color("f2c95a"), Color("f0a8b8"), Color("f2c95a"), Color("a9d8a0")]
	var number := 0
	for level in 4:
		var side := 3 - level
		for i in side + 1:
			for k in side + 1:
				if level == 0 and i == 3 and k == 3: # somebody took one from the bottom
					continue
				number += 1
				group(Vector3((i - side / 2.0) * 0.15 + level * 0.012, 0.725 + level * 0.185, (k - side / 2.0) * 0.15), Vector3(0, 0, -level * 2.5), 1.0, func():
					kit.lathe("gloss", PackedVector2Array([Vector2(0, 0), Vector2(0.045, 0), Vector2(0.045, 0.006), Vector2(0.007, 0.014), Vector2(0.007, 0.09)]), Vector3.ZERO, Color("dfeaf2"), 12)
					kit.lathe("gloss", PackedVector2Array([Vector2(0.007, 0.09), Vector2(0.05, 0.12), Vector2(0.066, 0.165), Vector2(0, 0.165)]), Vector3.ZERO, drinks[number % 4], 12)
					kit.lathe("metal", PackedVector2Array([Vector2(0.066, 0.163), Vector2(0.071, 0.163), Vector2(0.072, 0.18), Vector2(0.066, 0.18)]), Vector3.ZERO, GOLD, 12))
	kit.box("paper", Vector3(0.12, 0.018, 0.12), Vector3(0.23, 0.734, 0.23), RED, 0.004, Vector3(0, 20, 0))
	sign_board("NOBODY SNEEZE", Vector3(0, 0.5, 0.5), Vector2(0.5, 0.12), 0.065, Vector3(-4, 0, -3))
