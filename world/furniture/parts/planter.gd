@tool
extends "res://world/lib/piece.gd"
## Long flower box with ferns, tulips and a small sign. Rim at y = 0.5.

@export var bloom := Color("e8604f")


func _build() -> void:
	kit.box("paint", Vector3(1.5, 0.42, 0.44), Vector3(0, 0.25, 0), Color("3f7f6a"), 0.02)
	kit.box("paint", Vector3(1.56, 0.05, 0.5), Vector3(0, 0.475, 0), Color("4f957d"), 0.014)
	kit.box("fabric", Vector3(1.4, 0.02, 0.36), Vector3(0, 0.495, 0), Color("4a3324"), 0.0)
	for i in 5:
		kit.box("paint", Vector3(0.22, 0.26, 0.012), Vector3(-0.58 + i * 0.29, 0.25, 0.222), Color("5aa58b"), 0.006)
	for i in 3:
		for k in 11:
			kit.leaf(0.42 + 0.1 * (k % 3), 0.085, 0.16, Vector3(-0.5 + i * 0.5, 0.5, -0.04), Color("4f8f4a").lightened(0.06 * (k % 3)), Vector3(-38 - 14 * (k % 3), k * 33 + i * 20, 0))
	for i in 7:
		var at := Vector3(-0.6 + i * 0.2, 0.5, 0.09 + 0.05 * sin(i * 2.0))
		var top := at + Vector3(0.02 * sin(i * 3.0), 0.3 + 0.06 * (i % 3), 0.02)
		kit.rod("leaf", at, top, 0.008, Color("5a9a4a"), 6)
		kit.lathe("gloss", PackedVector2Array([Vector2(0.0, 0), Vector2(0.038, 0.02), Vector2(0.042, 0.05), Vector2(0.026, 0.085), Vector2(0.03, 0.09), Vector2(0, 0.04)]), top, bloom if i % 2 else Color("f2c53d"), 12)
