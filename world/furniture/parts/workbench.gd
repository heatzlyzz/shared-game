@tool
extends "res://world/lib/piece.gd"
## A toymaker's bench: vise, drawers, paint pots and a duck without wheels. Top at y = 0.88.


func _build() -> void:
	kit.box("wood", Vector3(1.9, 0.08, 0.66), Vector3(0, 0.84, 0), OAK, 0.016)
	for x: float in [-0.86, 0.86]:
		for z: float in [-0.25, 0.25]:
			kit.box("wood", Vector3(0.1, 0.8, 0.1), Vector3(x, 0.4, z), WALNUT, 0.012)
	kit.box("wood", Vector3(1.75, 0.04, 0.52), Vector3(0, 0.22, 0), OAK, 0.008)
	for i in 3:
		kit.box("paint", Vector3(0.3, 0.15, 0.03), Vector3(0.05 + i * 0.32, 0.71, 0.3), [Color("d8553f"), Color("e8b23a"), Color("3f9a9a")][i], 0.008)
		kit.ball("metal", 0.018, Vector3(0.05 + i * 0.32, 0.71, 0.325), BRASS)
	for i in 4:
		kit.box("wood", Vector3(0.3, 0.2, 0.34), Vector3(-0.6 + i * 0.4, 0.34, 0), [OAK, Color("c48a52"), WALNUT, OAK][i], 0.01, Vector3(0, [4, -7, 3, 8][i], 0))
	kit.box("metal", Vector3(0.16, 0.1, 0.05), Vector3(-0.72, 0.9, 0.36), Color("4f7fa8"), 0.01) # the vise
	kit.box("metal", Vector3(0.16, 0.1, 0.05), Vector3(-0.72, 0.9, 0.45), Color("4f7fa8"), 0.01)
	kit.rod("metal", Vector3(-0.72, 0.87, 0.3), Vector3(-0.72, 0.87, 0.53), 0.014, CREAM)
	kit.rod("metal", Vector3(-0.8, 0.87, 0.53), Vector3(-0.64, 0.87, 0.53), 0.009, CREAM)
	for i in 4:
		var at := Vector3(0.62 + 0.09 * (i % 3), 0.88, -0.24 + 0.09 * (i / 3))
		kit.cylinder("metal", 0.034, 0.034, 0.07, at, CREAM, 16)
		kit.cylinder("gloss", 0.03, 0.03, 0.004, at + Vector3.UP * 0.07, [Color("d8453e"), Color("3f78c8"), Color("e8b23a"), Color("58a35a")][i], 16)
	var duck := Color("f2c53d")
	kit.ball("gloss", 0.07, Vector3(-0.3, 0.945, -0.17), duck, Vector3(1.3, 0.9, 0.9))
	kit.ball("gloss", 0.045, Vector3(-0.37, 1.03, -0.17), duck)
	kit.box("gloss", Vector3(0.05, 0.014, 0.034), Vector3(-0.42, 1.022, -0.17), Color("e8803a"), 0.006)
	for i in 9:
		kit.box("wood", Vector3(0.035, 0.004, 0.012), Vector3(-0.1 + 0.05 * i, 0.882, 0.1 + 0.05 * sin(i * 2.3)), Color("d9b27c"), 0.0, Vector3(0, i * 40, 0))
