@tool
extends "res://world/lib/joke.gd"
## He only looked away for a second. 1.05 high.


func _build() -> void:
	var top := PackedFloat32Array([0.19, 0.19, 0.19, 0.185, 0.16, 0.11])
	for i in 5:
		kit.box("cloth", Vector3(0.22, 0.045, top[i] * 2.0), Vector3(-0.44 + i * 0.215, 0.86, 0), Color("dfe6da") if i % 2 else Color("9fc4c0"), 0.012)
	kit.ball("cloth", 0.13, Vector3(0.52, 0.86, 0), Color("9fc4c0"), Vector3(0.9, 0.17, 1.0))
	for z: float in [-0.13, 0.13]:
		kit.rod("metal", Vector3(-0.42, 0, z), Vector3(0.28, 0.85, z * 0.6), 0.014, Color("8d9296"), 8)
		kit.rod("metal", Vector3(0.42, 0, z), Vector3(-0.28, 0.85, z * 0.6), 0.014, Color("8d9296"), 8)
	for x: float in [-0.42, 0.42]:
		kit.rod("metal", Vector3(x, 0.014, -0.2), Vector3(x, 0.014, 0.2), 0.016, Color("8d9296"), 8)
		for z: float in [-0.2, 0.2]:
			kit.box("paint", Vector3(0.045, 0.04, 0.04), Vector3(x, 0.02, z), IRON, 0.012)
	# trousers with a hole the shape of the iron
	for z: float in [-0.085, 0.085]:
		kit.box("fabric", Vector3(0.62, 0.02, 0.15), Vector3(-0.12, 0.893, z), BLUE, 0.009)
		kit.box("fabric", Vector3(0.14, 0.42, 0.012), Vector3(-0.35, 0.68, z + signf(z) * 0.115), BLUE, 0.006, Vector3(0, 0, 4))
	kit.box("fabric", Vector3(0.05, 0.026, 0.33), Vector3(0.2, 0.896, 0), WALNUT, 0.008)
	for k: Array in [[0.15, 0.13], [0.09, 0.1], [0.03, 0.06]]:
		kit.box("paint", Vector3(k[0], 0.006, k[1]), Vector3(-0.17 - (0.15 - k[0]) * 0.7, 0.9035, 0.07), Color("1e1a18"), 0.002)
	# the iron
	group(Vector3(0.38, 0.885, 0), Vector3(0, 24, 0), 1.0, func():
		kit.box("metal", Vector3(0.22, 0.02, 0.12), Vector3(0, 0.01, 0), Color("a9afb4"), 0.006)
		kit.box("gloss", Vector3(0.2, 0.065, 0.11), Vector3(0.0, 0.052, 0), RED, 0.028)
		for x: float in [-0.065, 0.055]:
			kit.rod("gloss", Vector3(x, 0.08, 0), Vector3(x * 0.9, 0.135, 0), 0.013, IRON, 8)
		kit.rod("gloss", Vector3(-0.08, 0.14, 0), Vector3(0.075, 0.14, 0), 0.019, IRON, 10)
		kit.cylinder("metal", 0.02, 0.018, 0.008, Vector3(-0.02, 0.055, 0.056), Color("d5d8da"), 18, Vector3(90, 0, 0))
		kit.box("paint", Vector3(0.004, 0.016, 0.004), Vector3(-0.02, 0.061, 0.0655), IRON, 0.001, Vector3(0, 0, -35))
		kit.ball("gloss", 0.007, Vector3(0.045, 0.06, 0.055), YELLOW, Vector3.ONE, 8)
		for i in 3: # the flex, down to the floor
			kit.rod("fabric", [Vector3(-0.09, 0.13, 0), Vector3(-0.15, 0.13, -0.06), Vector3(-0.16, 0.0, -0.17)][i], [Vector3(-0.15, 0.13, -0.06), Vector3(-0.16, 0.0, -0.17), Vector3(-0.13, -0.87, -0.2)][i], 0.007, IRON, 6))
	for i in 6: # smoke
		kit.ball("plaster", 0.03 + i * 0.007, Vector3(-0.2 + sin(i * 1.7) * 0.03, 0.93 + i * 0.045, 0.07 + cos(i * 1.7) * 0.025), Color("8b8790").lightened(i * 0.06), Vector3(1, 0.8, 1), 9)
