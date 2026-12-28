@tool
extends "res://world/lib/piece.gd"
## A nest as big as a bathtub, with three enormous eggs. One is hatching, one wears a nightcap. 0.95 high.


func _build() -> void:
	var random := RandomNumberGenerator.new()
	random.seed = 12
	kit.lathe("wood", PackedVector2Array([Vector2(0.0, 0.05), Vector2(0.42, 0.07), Vector2(0.6, 0.2), Vector2(0.66, 0.34), Vector2(0.74, 0.3), Vector2(0.72, 0.1), Vector2(0.6, 0.0)]), Vector3.ZERO, Color("6b4a2a"), 28)
	for i in 110: # twigs all the way around
		var a := i * 2.399
		var high := random.randf_range(0.05, 0.36)
		var r := 0.7 + 0.05 * sin(high * 9.0)
		var from := Vector3(cos(a) * r, high, sin(a) * r)
		var b := a + random.randf_range(0.35, 0.7)
		var to := Vector3(cos(b) * (r + random.randf_range(-0.04, 0.08)), clampf(high + random.randf_range(-0.1, 0.12), 0.03, 0.44), sin(b) * (r + random.randf_range(-0.04, 0.08)))
		kit.rod("wood", from, to, random.randf_range(0.011, 0.02), [Color("8a6238"), Color("a87c46"), Color("6e4a2a"), Color("c19a5c")][i % 4], 6)
	for i in 14: # down feathers
		var a := i * 0.45
		kit.ball("fabric", 0.07, Vector3(cos(a) * 0.48, 0.3, sin(a) * 0.48), CREAM, Vector3(1.4, 0.6, 1.0), 9)
	var eggs := [[Vector3(-0.25, 0.5, 0.08), Color("f0dfb8")], [Vector3(0.27, 0.5, 0.12), Color("b9d8cf")], [Vector3(0.02, 0.52, -0.27), Color("e9b9a4")]]
	for i in 3:
		var at: Vector3 = eggs[i][0]
		kit.ball("gloss", 0.23, at, eggs[i][1], Vector3(0.95, 1.3, 0.95), 24)
		for k in 9: # freckles
			var way := Vector3(cos(k * 2.4), 0.9 - k * 0.17, sin(k * 2.4)).normalized()
			if i != 1:
				kit.ball("paint", 0.016, at + way * Vector3(0.218, 0.298, 0.218), Color("b98a5a"), Vector3.ONE, 6)
	# a beak and two eyes come through the shell
	var front := Vector3(0.27, 0.56, 0.12) + Vector3(0.05, 0.02, 0.2)
	kit.ball("paint", 0.085, front, Color("2b2a2e"), Vector3(1.15, 0.9, 0.35), 9)
	kit.ball("gloss", 0.036, front + Vector3(0, -0.01, 0.06), Color("ef8a3a"), Vector3(0.9, 0.6, 1.9), 12)
	for x: float in [-0.038, 0.038]:
		kit.ball("gloss", 0.02, front + Vector3(x, 0.035, 0.026), CREAM)
		kit.ball("gloss", 0.01, front + Vector3(x * 0.8, 0.035, 0.043), IRON)
	# and one keeps its ears warm
	var top := Vector3(-0.25, 0.68, 0.08)
	kit.lathe("fabric", PackedVector2Array([Vector2(0.172, -0.01), Vector2(0.19, 0.02), Vector2(0.17, 0.055)]), top, CREAM, 24)
	kit.lathe("fabric", PackedVector2Array([Vector2(0.165, 0.04), Vector2(0.13, 0.12), Vector2(0.07, 0.18), Vector2(0.0, 0.2)]), top, Color("4f9e6b"), 24)
	kit.rod("fabric", top + Vector3(0, 0.17, 0), top + Vector3(-0.2, 0.1, 0.06), 0.034, Color("4f9e6b"), 12)
	kit.ball("fabric", 0.05, top + Vector3(-0.22, 0.06, 0.07), CREAM)
