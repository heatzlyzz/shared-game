@tool
extends "res://world/lib/joke.gd"
## A houseboat in a bottle, in a houseboat. If you look closely, there is a bottle in that one too.


func _build() -> void:
	# a sideboard with a rail around it, so that nothing rolls off
	kit.box("wood", Vector3(1.24, 0.05, 0.48), Vector3(0, 0.585, 0), OAK, 0.014)
	kit.box("wood", Vector3(1.14, 0.46, 0.42), Vector3(0, 0.33, 0), WALNUT, 0.012)
	kit.box("wood", Vector3(1.18, 0.09, 0.44), Vector3(0, 0.055, 0), DARK_WOOD, 0.012)
	for x: float in [-0.28, 0.28]:
		kit.box("wood", Vector3(0.52, 0.36, 0.022), Vector3(x, 0.34, 0.215), OAK, 0.01)
		kit.box("wood", Vector3(0.4, 0.24, 0.012), Vector3(x, 0.34, 0.228), WALNUT.lightened(0.08), 0.006)
		kit.lathe_at("metal", PackedVector2Array([Vector2(0.026, 0), Vector2(0.03, 0.012), Vector2(0.018, 0.012), Vector2(0.018, 0)]), Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(x - signf(x) * 0.22, 0.36, 0.228)), BRASS, 16)
	kit.rod("metal", Vector3(-0.6, 0.655, 0.22), Vector3(0.6, 0.655, 0.22), 0.009, BRASS, 8)
	for x: float in [-0.6, -0.2, 0.2, 0.6]:
		kit.rod("metal", Vector3(x, 0.6, 0.22), Vector3(x, 0.66, 0.22), 0.008, BRASS, 8)
	for x: float in [-0.3, 0.26]:
		kit.box("wood", Vector3(0.05, 0.09, 0.3), Vector3(x, 0.65, 0), WALNUT, 0.012)
	# the sea and the boat in it
	kit.box("gloss", Vector3(0.68, 0.05, 0.2), Vector3(-0.05, 0.765, 0), Color("3f86a8"), 0.022)
	for k in 9:
		kit.box("paint", Vector3(0.05, 0.008, 0.012), Vector3(-0.33 + k * 0.07, 0.791, 0.05 - 0.05 * (k % 3)), Color("e6f4f4"), 0.003, Vector3(0, 12 - 9 * (k % 3), 0))
	kit.box("paint", Vector3(0.38, 0.07, 0.13), Vector3(-0.04, 0.815, 0), RED, 0.022)
	kit.box("paint", Vector3(0.4, 0.014, 0.14), Vector3(-0.04, 0.853, 0), CREAM, 0.005)
	kit.box("paint", Vector3(0.28, 0.085, 0.1), Vector3(-0.07, 0.9, 0), Color("f2ead8"), 0.008)
	kit.box("paint", Vector3(0.3, 0.014, 0.115), Vector3(-0.07, 0.948, 0), TEAL, 0.004)
	kit.box("paint", Vector3(0.08, 0.06, 0.08), Vector3(0.03, 0.982, 0), Color("f2ead8"), 0.006)
	kit.cylinder("paint", 0.018, 0.016, 0.06, Vector3(-0.13, 0.95, 0), RED, 12)
	for k in 4:
		kit.box("glow", Vector3(0.032, 0.036, 0.004), Vector3(-0.17 + k * 0.062, 0.905, 0.051), Color(1.0, 0.76, 0.4), 0.0)
	# the bottle, lying on its side
	var lying := Transform3D(Basis(Vector3.FORWARD, PI / 2), Vector3(-0.47, 0.88, 0))
	kit.lathe_at("glass", PackedVector2Array([Vector2(0, 0.02), Vector2(0.15, 0.0), Vector2(0.18, 0.05), Vector2(0.18, 0.62), Vector2(0.14, 0.74), Vector2(0.062, 0.82), Vector2(0.056, 0.94), Vector2(0.07, 0.95), Vector2(0.07, 0.98)]), lying, Color(0.72, 0.92, 0.85, 0.28), 32)
	kit.lathe_at("cloth", PackedVector2Array([Vector2(0, 0.93), Vector2(0.05, 0.93), Vector2(0.056, 1.03), Vector2(0, 1.035)]), lying, Color("b98a58"), 18)
	kit.box("metal", Vector3(0.3, 0.05, 0.006), Vector3(0, 0.565, 0.239), BRASS, 0.002)
	words("ACTUAL SIZE", Vector3(0, 0.565, 0.2425), 0.034, DARK_WOOD)
