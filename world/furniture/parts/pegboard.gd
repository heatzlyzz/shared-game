@tool
extends "res://world/lib/piece.gd"
## Board with tools, each on its painted outline.

@export var width := 1.6


func _build() -> void:
	kit.box("paint", Vector3(width, 0.8, 0.025), Vector3(0, 0, 0.013), Color("d9b27c"), 0.008)
	for i in int(width / 0.1) - 1:
		for k in 7:
			kit.box("paint", Vector3(0.012, 0.012, 0.002), Vector3(-width / 2.0 + 0.1 + i * 0.1, -0.3 + k * 0.1, 0.0265), Color("a87f4c"), 0.0)
	var steel := Color("aeb9c2")
	kit.rod("wood", Vector3(-0.6, -0.22, 0.05), Vector3(-0.6, 0.12, 0.05), 0.016, OAK) # hammer
	kit.box("metal", Vector3(0.17, 0.055, 0.05), Vector3(-0.6, 0.15, 0.05), steel, 0.01)
	kit.box("metal", Vector3(0.34, 0.11, 0.008), Vector3(-0.22, 0.17, 0.045), steel, 0.0, Vector3(0, 0, -6)) # saw
	kit.box("wood", Vector3(0.11, 0.13, 0.03), Vector3(-0.42, 0.18, 0.05), Color("d8553f"), 0.02)
	for i in 4: # screwdrivers
		var x := 0.12 + i * 0.09
		kit.rod("metal", Vector3(x, -0.05, 0.045), Vector3(x, 0.12, 0.045), 0.006, steel, 8)
		kit.rod("gloss", Vector3(x, 0.12, 0.045), Vector3(x, 0.24, 0.045), 0.016, [Color("d8453e"), Color("e8b23a"), Color("3f78c8"), Color("58a35a")][i], 12)
	for s: float in [-1.0, 1.0]: # pliers
		kit.rod("metal", Vector3(-0.2 + s * 0.045, -0.3, 0.045), Vector3(-0.2 - s * 0.012, -0.08, 0.045), 0.013, Color("3f9a9a"), 10)
	kit.lathe("metal", PackedVector2Array([Vector2(0.05, 0), Vector2(0.09, 0), Vector2(0.09, 0.012), Vector2(0.05, 0.012)]), Vector3(0.62, 0.08, 0.035), BRASS, 10, Vector3(90, 0, 0))
	kit.lathe("metal", PackedVector2Array([Vector2(0.03, 0), Vector2(0.06, 0), Vector2(0.06, 0.012), Vector2(0.03, 0.012)]), Vector3(0.55, -0.12, 0.035), steel, 10, Vector3(90, 0, 0))
	kit.box("wood", Vector3(0.44, 0.03, 0.012), Vector3(0.2, -0.24, 0.035), Color("f2d98a"), 0.003)
