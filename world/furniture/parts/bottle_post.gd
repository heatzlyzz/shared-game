@tool
extends "res://world/lib/joke.gd"
## Forty calls for help. Gill has answered one. 1.3 high.


func _build() -> void:
	for x: float in [-0.56, 0.56]:
		kit.box("wood", Vector3(0.05, 1.22, 0.32), Vector3(x, 0.61, 0), Color("4f7f8f"), 0.012)
	kit.box("wood", Vector3(1.1, 1.2, 0.02), Vector3(0, 0.61, -0.14), Color("9fb8b4"), 0.0)
	kit.box("wood", Vector3(1.24, 0.05, 0.38), Vector3(0, 1.235, 0), OAK, 0.016)
	var glasses: Array[Color] = [Color("4f8f5a"), Color("8a5a2a"), Color("4a7f9f"), Color("6a9a4a")]
	for shelf in 3:
		var y := 0.1 + shelf * 0.37
		kit.box("wood", Vector3(1.08, 0.035, 0.27), Vector3(0, y, 0.015), OAK, 0.008)
		for i in 6:
			if (shelf * 6 + i) % 7 == 4:
				continue
			group(Vector3(-0.43 + i * 0.172, y + 0.085, 0.0), Vector3(90, [4, -5, 0, 7, -3, 2][(i + shelf) % 6], 0), 1.0, func():
				var paint: Color = glasses[(i * 3 + shelf) % 4]
				kit.lathe("gloss", PackedVector2Array([Vector2(0, -0.12), Vector2(0.06, -0.12), Vector2(0.066, -0.1), Vector2(0.066, 0.05), Vector2(0.025, 0.1), Vector2(0.025, 0.16), Vector2(0.032, 0.165), Vector2(0.032, 0.18), Vector2(0, 0.18)]), Vector3.ZERO, paint, 14)
				kit.cylinder("wood", 0.022, 0.026, 0.04, Vector3(0, 0.175, 0), Color("d2a56a"), 10)
				kit.box("paper", Vector3(0.05, 0.1, 0.006), Vector3(0, -0.03, -0.066), CREAM, 0.002)
				kit.box("paint", Vector3(0.03, 0.01, 0.003), Vector3(0, -0.01, -0.07), RED, 0.0))
	sign_board("INBOX", Vector3(-0.24, 1.36, 0.06), Vector2(0.4, 0.14), 0.09, Vector3(-6, 0, 3))
	sign_board("DONE", Vector3(0.62, 0.55, 0.32), Vector2(0.24, 0.1), 0.065, Vector3(-12, -14, -3))
	group(Vector3(0.62, 0, 0.25), Vector3(0, -14, 0), 1.0, func():
		kit.box("wood", Vector3(0.3, 0.42, 0.04), Vector3(0, 0.24, -0.1), OAK, 0.01)
		for i in 2:
			kit.box("wood", Vector3(0.3, 0.1, 0.02), Vector3(0, 0.08 + i * 0.13, 0.1), OAK, 0.008)
		for x: float in [-0.14, 0.14]:
			kit.box("wood", Vector3(0.02, 0.26, 0.2), Vector3(x, 0.14, 0), OAK, 0.008)
		kit.cylinder("gloss", 0.055, 0.055, 0.17, Vector3(0.02, 0.12, 0), Color("4f8f5a"), 14, Vector3(0, 0, -14)))
