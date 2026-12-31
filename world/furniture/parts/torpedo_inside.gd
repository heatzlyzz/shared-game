@tool
extends "res://world/lib/joke.gd"
## The torpedo tube from within, as whoever hides there sees it: ribs, a red lamp, and the round way out ahead (+Z).

const STEEL := Color("66797f")


func _build() -> void:
	var out := Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(0, 0, -0.5))
	# drawn from the end to the front, so that its inside is what one sees
	kit.lathe_at("paint", PackedVector2Array([Vector2(0.4, 0.98), Vector2(0.4, 0.0), Vector2(0, 0.0)]), out, STEEL.darkened(0.35), 44)
	for i in 4:
		var at := 0.42 + i * 0.16
		kit.lathe_at("metal", PackedVector2Array([Vector2(0.401, at + 0.05), Vector2(0.372, at + 0.04), Vector2(0.372, at + 0.01), Vector2(0.401, at)]), out, STEEL.lightened(0.05), 44)
	# the rim and the rubber around the opening
	kit.lathe_at("metal", PackedVector2Array([Vector2(0.52, 0.99), Vector2(0.34, 0.97), Vector2(0.325, 0.985), Vector2(0.34, 1.0)]), out, BRASS.darkened(0.15), 44)
	for i in 12:
		var a := TAU * (i + 0.5) / 12.0
		kit.ball("metal", 0.012, Vector3(cos(a) * 0.36, sin(a) * 0.36, 0.462), IRON, Vector3(1, 1, 0.6), 8)
	# an old lunch box label and a dim red lamp
	kit.ball("glow", 0.03, Vector3(0.22, 0.25, 0.3), RED, Vector3.ONE, 12)
	kit.lathe("metal", PackedVector2Array([Vector2(0.03, 0), Vector2(0.036, 0.02), Vector2(0, 0.03)]), Vector3(0.22, 0.27, 0.3), IRON, 14)
	words("THIS END FIRST", Vector3(0.0, -0.315, 0.2), 0.036, Color("e8dcae"), Vector3(-62, 180, 0))
