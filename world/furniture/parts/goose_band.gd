@tool
extends "res://world/lib/joke.gd"
## Three wooden geese who only know one song. 1.0 high.


func _build() -> void:
	kit.box("wood", Vector3(1.9, 0.12, 0.85), Vector3(0, 0.06, 0), WALNUT, 0.015)
	kit.box("wood", Vector3(1.94, 0.03, 0.89), Vector3(0, 0.125, 0), OAK, 0.012)
	for i in 10:
		kit.ball("glow", 0.022, Vector3(-0.81 + i * 0.18, 0.06, 0.435), Color(1.0, 0.78, 0.35), Vector3.ONE, 8)
	var hats: Array[Color] = [IRON, Color("7a2338"), Color("2f6e58")]
	for i in 3:
		group(Vector3((i - 1) * 0.6, 0.14, -0.1 - (0.08 if i == 1 else 0.0)), Vector3(0, [16, 0, -16][i], [4, 0, -4][i]), [1.0, 1.12, 0.94][i], func():
			goose(CREAM.lightened(0.35))
			bow(Vector3(0, 0.53, 0.07), 0.09, hats[i])
			kit.lathe("fabric", PackedVector2Array([Vector2(0, 0), Vector2(0.12, 0), Vector2(0.12, 0.012), Vector2(0.068, 0.016), Vector2(0.072, 0.12), Vector2(0, 0.12)]), Vector3(0, 0.72, 0), hats[i], 16))
	# microphone
	kit.cylinder("metal", 0.1, 0.09, 0.025, Vector3(0, 0.14, 0.28), IRON)
	kit.rod("metal", Vector3(0, 0.15, 0.28), Vector3(0, 0.76, 0.28), 0.012, Color("9aa0a6"), 8)
	kit.box("metal", Vector3(0.075, 0.11, 0.06), Vector3(0, 0.81, 0.27), Color("9aa0a6"), 0.028)
	for k in 4:
		kit.box("paint", Vector3(0.078, 0.006, 0.063), Vector3(0, 0.775 + k * 0.022, 0.27), IRON, 0.002)
	for x: float in [-0.62, 0.62]: # music stands
		kit.rod("metal", Vector3(x, 0.14, 0.3), Vector3(x, 0.55, 0.3), 0.01, BRASS, 8)
		kit.box("wood", Vector3(0.3, 0.22, 0.014), Vector3(x, 0.62, 0.3), WALNUT, 0.006, Vector3(28, 180, 0))
		kit.box("paper", Vector3(0.25, 0.18, 0.006), Vector3(x, 0.627, 0.287), CREAM, 0.0, Vector3(28, 180, 0))
		kit.box("wood", Vector3(0.3, 0.025, 0.035), Vector3(x, 0.52, 0.255), WALNUT, 0.006)
	sign_board("HONK, OP. 1: HONK HONK", Vector3(0, 0.33, 0.44), Vector2(1.0, 0.13), 0.075, Vector3(-4, 0, 1.5))
