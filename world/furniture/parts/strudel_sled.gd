@tool
extends "res://world/lib/joke.gd"
## Eight portions, or one Strudel. 0.75 high.


func _build() -> void:
	for z: float in [-0.21, 0.21]:
		var last := Vector3(-0.62, 0.03, z)
		for i in range(1, 13):
			var t := i / 12.0
			var next := Vector3(-0.62 + t * 1.3, 0.03 + pow(maxf(0.0, t - 0.66) / 0.34, 2.0) * 0.34, z)
			kit.rod("wood", last, next, 0.022, RED, 8)
			last = next
		for x: float in [-0.42, 0.0, 0.36]:
			kit.rod("wood", Vector3(x, 0.03, z), Vector3(x, 0.23, z * 0.92), 0.018, OAK, 8)
	for i in 4:
		kit.box("wood", Vector3(1.06, 0.028, 0.11), Vector3(-0.06, 0.245, -0.18 + i * 0.12), Color("c99f67"), 0.008)
	kit.rod("wood", Vector3(0.68, 0.37, -0.21), Vector3(0.68, 0.37, 0.21), 0.02, RED, 8)
	kit.box("fabric", Vector3(0.98, 0.012, 0.5), Vector3(-0.06, 0.266, 0), CREAM, 0.004)
	# the strudel, with a bow tie of pastry and one bite missing
	var crust := Color("d99a4a")
	kit.box("plaster", Vector3(0.82, 0.25, 0.34), Vector3(-0.03, 0.385, 0), crust, 0.11)
	for i in 7:
		kit.box("plaster", Vector3(0.045, 0.27, 0.36), Vector3(-0.36 + i * 0.105, 0.387, 0), crust.lightened(0.16), 0.1, Vector3(0, 24, 0))
	kit.box("plaster", Vector3(0.03, 0.18, 0.26), Vector3(-0.44, 0.385, 0), Color("f0dca0"), 0.012)
	for i in 6:
		kit.box("gloss", Vector3(0.02, 0.05, 0.05), Vector3(-0.457, 0.34 + (i % 3) * 0.05, -0.08 + (i % 4) * 0.055), RED if i % 3 == 0 else Color("a8c45a"), 0.012, Vector3(i * 30.0, 0, 0))
	for i in 40: # sugar
		kit.box("plaster", Vector3(0.022, 0.012, 0.022), Vector3(-0.38 + fmod(i * 0.217, 0.74), 0.515 - 0.02 * absf(sin(i * 1.9)), sin(i * 1.9) * 0.1), Color("fbf8f2"), 0.005, Vector3(0, i * 25.0, 0))
	group(Vector3(0.3, 0.42, 0.19), Vector3(0, 20, 0), 1.0, func(): eyes(Vector3.ZERO, 0.045, 0.028))
	kit.ball("plaster", 0.09, Vector3(0.05, 0.55, 0), Color("fbf8f2"), Vector3(1.1, 0.6, 1.1))
	kit.ball("gloss", 0.04, Vector3(0.05, 0.62, 0), RED)
	sign_board("NOT FOR DOGS", Vector3(-0.05, 0.16, 0.26), Vector2(0.56, 0.12), 0.07, Vector3(-4, 0, -2))
