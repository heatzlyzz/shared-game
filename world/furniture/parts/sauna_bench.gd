@tool
extends "res://world/lib/piece.gd"
## Two steps of pale planks to sweat on, with a folded towel. Seats at y = 0.46 and 0.86.


func _build() -> void:
	var pine := Color("d9ab72")
	for step: Array in [[0.46, 0.22, 0.42], [0.86, -0.22, 0.44]]:
		for i in 4:
			kit.box("wood", Vector3(1.9, 0.035, 0.095), Vector3(0, step[0] - 0.017, step[1] + (i - 1.5) * 0.107), pine, 0.01)
		kit.box("wood", Vector3(1.86, 0.08, 0.03), Vector3(0, step[0] - 0.09, step[1] + 0.19), Color("c4935c"), 0.008)
		for x: float in [-0.86, 0.0, 0.86]:
			kit.box("wood", Vector3(0.07, step[0] - 0.04, 0.38), Vector3(x, (step[0] - 0.04) / 2.0, step[1]), Color("b98450"), 0.01)
	for x: float in [-0.86, 0.0, 0.86]: # what the back rest is screwed to
		kit.box("wood", Vector3(0.07, 0.62, 0.04), Vector3(x, 1.13, -0.448), Color("b98450"), 0.01)
	for i in 3:
		kit.box("wood", Vector3(1.86, 0.075, 0.03), Vector3(0, 1.12 + i * 0.13, -0.42), pine, 0.01)
	for i in 3:
		kit.box("fabric", Vector3(0.36, 0.03, 0.24), Vector3(0.62, 0.878 + i * 0.03, -0.24), [Color("f2ead8"), Color("d8553f"), Color("f2ead8")][i], 0.012)
