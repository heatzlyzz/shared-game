extends RefCounted
## The burglar's gloved hands and torch, built from soft shapes.
## A right hand: fingers point to -Z, palm faces -X, the arm goes back along +Z.

const Builder := preload("res://shared/items/item_builder.gd")

static var _paint := {}
static var _open: ArrayMesh
static var _fist: ArrayMesh
static var _torch: ArrayMesh
static var _lens: StandardMaterial3D


## Colors skin, gloves and sleeves like the burglar in the wardrobe.
static func set_look(look: Dictionary) -> void:
	var colors := Paint.colors_of(look)
	_material("Skin").albedo_color = colors.get("Skin", Color("f2b891"))
	for part in ["Glove", "Shirt", "Stripe"]:
		var color: Color = colors[part]
		if part == "Glove":
			# Black gloves would vanish in a dark house.
			color = color.lerp(Color(0.4, 0.4, 0.52), 0.42 * (1.0 - color.get_luminance()))
			_material("Seam").albedo_color = color.darkened(0.35) if color.get_luminance() > 0.35 else color.lightened(0.22)
			_material("Cuff").albedo_color = color.darkened(0.18) if color.get_luminance() > 0.35 else color.lightened(0.16)
		_material(part).albedo_color = color


## Cupped against the side of whatever is carried.
static func open_hand() -> ArrayMesh:
	if _open == null:
		var b := Builder.new()
		var glove := _material("Glove")
		b.ball(Vector3(0.023, 0.044, 0.05), glove, Vector3(0, 0, 0.004), Vector3(0, 6, 0), 24)
		for i in 4:
			var y := 0.036 - 0.0235 * i
			var length: float = [0.031, 0.035, 0.033, 0.026][i]
			b.ball(Vector3(0.0145, 0.0135, length), glove, Vector3(-0.002, y, -0.045 - length * 0.35), Vector3(-3.0 + i * 3, 14, 0), 16)
			b.ball(Vector3(0.0135, 0.0128, length * 0.75), glove, Vector3(-0.019, y - 0.001, -0.058 - length * 1.05), Vector3(0, 52, 0), 16)
		b.ball(Vector3(0.015, 0.0155, 0.03), glove, Vector3(-0.008, 0.045, -0.006), Vector3(38, 22, 0), 16)
		b.ball(Vector3(0.0135, 0.014, 0.024), glove, Vector3(-0.022, 0.064, -0.028), Vector3(24, 48, 0), 16)
		# The thumb has worn through.
		b.ball(Vector3(0.0118, 0.0122, 0.015), _material("Skin"), Vector3(-0.0325, 0.0675, -0.0425), Vector3(24, 48, 0), 14)
		_add_seams(b, 0.0225)
		_add_arm(b)
		_open = b.finish()
	return _open


## Wrapped around the torch, thumb resting along the top.
static func fist() -> ArrayMesh:
	if _fist == null:
		var b := Builder.new()
		var glove := _material("Glove")
		b.ball(Vector3(0.027, 0.036, 0.05), glove, Vector3(0.019, -0.002, 0.012), Vector3(0, -6, 0), 28)
		b.ball(Vector3(0.03, 0.026, 0.03), glove, Vector3(0.012, 0.0, 0.034), Vector3.ZERO, 24)
		for i in 4:
			# Fingers go under the torch and come up on the near side.
			var z := -0.034 + 0.0225 * i
			b.ball(Vector3(0.02, 0.0135, 0.0125), glove, Vector3(0.012, -0.029, z), Vector3(0, 0, -20), 16)
			b.ball(Vector3(0.0125, 0.0215, 0.0122), glove, Vector3(-0.0265, -0.008 - absf(i - 1.2) * 0.0015, z), Vector3(0, 0, 10), 16)
			b.ball(Vector3(0.0128, 0.0128, 0.0118), glove, Vector3(0.041, 0.004 - i * 0.002, z), Vector3.ZERO, 14)
		b.ball(Vector3(0.018, 0.015, 0.028), glove, Vector3(0.004, 0.028, 0.01), Vector3(8, 16, 0), 18)
		b.ball(Vector3(0.016, 0.0135, 0.025), glove, Vector3(-0.008, 0.032, -0.025), Vector3(0, 14, 0), 18)
		b.ball(Vector3(0.0138, 0.0118, 0.015), _material("Skin"), Vector3(-0.0115, 0.033, -0.041), Vector3(0, 14, 0), 14)
		_add_seams(b, 0.0445)
		_add_arm(b)
		_fist = b.finish()
	return _fist


## A chunky old torch, pointing to -Z.
static func torch() -> ArrayMesh:
	if _torch == null:
		var b := Builder.new()
		var red := _plain(Color(0.8, 0.2, 0.13), 0.35)
		var cream := _plain(Color(0.93, 0.85, 0.68), 0.5)
		var metal := _plain(Color(0.72, 0.71, 0.7), 0.3)
		metal.metallic = 0.5
		var along := Vector3(-90, 0, 0)
		b.lathe(Builder.smooth([Vector2(0, -0.085), Vector2(0.017, -0.083), Vector2(0.0225, -0.07), Vector2(0.0225, 0.06), Vector2(0.024, 0.075), Vector2(0.036, 0.1), Vector2(0.04, 0.115)], 4), red, Vector3.ZERO, along)
		b.ring(0.0235, 0.004, cream, Vector3(0, 0, -0.066), along)
		b.lathe(PackedVector2Array([Vector2(0.039, 0.108), Vector2(0.044, 0.112), Vector2(0.0445, 0.132), Vector2(0.041, 0.137), Vector2(0.036, 0.136), Vector2(0.033, 0.126)]), metal, Vector3.ZERO, along)
		b.soft_box(Vector3(0.012, 0.008, 0.026), 0.004, cream, Vector3(0, 0.026, -0.076))
		# A strip of tape and a wonky sticker: this torch has seen a few jobs.
		b.cylinder(0.0236, 0.0236, 0.012, _plain(Color(0.62, 0.62, 0.66), 0.7), Vector3(0, 0, 0.062), along)
		_lens = _plain(Color(1.0, 0.95, 0.8), 0.2)
		_lens.emission_enabled = true
		_lens.emission = Color(1.0, 0.9, 0.66)
		b.ball(Vector3(0.037, 0.037, 0.009), _lens, Vector3(0, 0, -0.127), Vector3.ZERO, 24)
		_torch = b.finish()
	return _torch


static func set_torch_lit(is_lit: bool) -> void:
	_lens.emission_energy_multiplier = 3.0 if is_lit else 0.0


## Three stitched lines on the back of the glove.
static func _add_seams(b: Builder, out: float) -> void:
	for i in 3:
		b.ball(Vector3(0.0026, 0.0028, 0.02), _material("Seam"), Vector3(out, 0.019 - i * 0.018, 0.0), Vector3.ZERO, 10)


static func _add_arm(b: Builder) -> void:
	var back := Vector3(90, 0, 0)
	var cuff := _material("Cuff")
	b.lathe(Builder.smooth([Vector2(0.026, 0.03), Vector2(0.034, 0.042), Vector2(0.041, 0.05), Vector2(0.043, 0.062), Vector2(0.041, 0.075), Vector2(0.034, 0.08)], 4), cuff, Vector3.ZERO, back, Vector3(0.92, 1, 1.05), 40, 14, 0.035)
	# Striped sleeve, one soft roll per stripe.
	for i in 11:
		var from := 0.07 + i * 0.05
		var wide := 0.036 + i * 0.0032
		var band := PackedVector2Array([Vector2(wide - 0.003, from - 0.003), Vector2(wide + 0.0015, from + 0.008), Vector2(wide + 0.003, from + 0.026), Vector2(wide + 0.0015, from + 0.045), Vector2(wide - 0.003, from + 0.055)])
		b.lathe(Builder.smooth(band, 3), _material("Stripe" if i % 2 == 1 else "Shirt"), Vector3.ZERO, back, Vector3(0.95, 1, 1.05), 28)


static func _material(part: String) -> StandardMaterial3D:
	if not _paint.has(part):
		_paint[part] = _plain(Color.WHITE, 0.9)
		_paint[part].rim_enabled = true
		_paint[part].rim = 0.35
		_paint[part].rim_tint = 0.6
	return _paint[part]


static func _plain(color: Color, roughness: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	return material
