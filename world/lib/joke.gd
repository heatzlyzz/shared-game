@tool
extends "res://world/lib/piece.gd"
## Base for things that tell a joke about who lives in the house: groups of shapes, animals and signs.

const RED := Color("c9483c")
const YELLOW := Color("f0b93a")
const TEAL := Color("3f8f8a")
const BLUE := Color("4a72b8")
const GREEN := Color("5a9a56")
const PINK := Color("e58aa2")
const GOLD := Color("e3a838")


var _where := Transform3D.IDENTITY ## of the group being built, for the letters in it


## Builds something around the origin and then puts all of it somewhere else, turned and resized.
func group(pos: Vector3, degrees: Vector3, size: float, build: Callable) -> void:
	var before := {}
	for mat: String in kit._surfaces:
		before[mat] = kit._surfaces[mat].verts.size()
	var turned := Basis.from_euler(degrees * PI / 180.0)
	var outer := _where
	_where = outer * Transform3D(turned.scaled(Vector3.ONE * size), pos)
	build.call()
	_where = outer
	for mat: String in kit._surfaces:
		var s: Variant = kit._surfaces[mat]
		for i in range(before.get(mat, 0), s.verts.size()):
			s.verts[i] = pos + turned * (s.verts[i] * size)
			s.normals[i] = turned * s.normals[i]


## Letters facing +Z.
func words(text: String, pos: Vector3, high: float, color := DARK_WOOD, degrees := Vector3.ZERO) -> void:
	var label := Label3D.new()
	label.text = text
	label.font_size = 48
	label.outline_size = 0
	label.pixel_size = high / 48.0
	label.modulate = color
	label.shaded = true
	label.double_sided = false
	label.transform = _where * Transform3D(Basis.from_euler(degrees * PI / 180.0), pos)
	label.line_spacing = -8.0
	label.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	label.visibility_range_end = 14.0
	add_child(label, false, Node.INTERNAL_MODE_BACK)
	_built.append(label)


## Hand-nailed board with letters on it, leaning back a little.
func sign_board(text: String, pos: Vector3, size: Vector2, high: float, degrees := Vector3.ZERO, paint := CREAM) -> void:
	kit.box("wood", Vector3(size.x + 0.05, size.y + 0.05, 0.02), pos, OAK, 0.008, degrees)
	var front := Basis.from_euler(degrees * PI / 180.0)
	kit.box("paint", Vector3(size.x, size.y, 0.012), pos + front * Vector3(0, 0, 0.012), paint, 0.004, degrees)
	for x: float in [-1.0, 1.0]:
		kit.ball("metal", 0.009, pos + front * Vector3(x * (size.x / 2.0 - 0.02), size.y / 2.0 - 0.02, 0.018), IRON, Vector3.ONE, 8)
	var longest := 0
	for line in text.split("\n"):
		longest = maxi(longest, line.length())
	high = minf(high, size.x * 1.45 / longest)
	words(text, pos + front * Vector3(0, 0, 0.0215), high, DARK_WOOD, degrees)


## Big cartoon eyes looking along +Z.
func eyes(pos: Vector3, apart: float, size: float, sleepy := false) -> void:
	for x: float in [-1.0, 1.0]:
		var at := pos + Vector3(x * apart, 0, 0)
		if sleepy:
			kit.box("paint", Vector3(size * 1.7, size * 0.35, size * 0.5), at, IRON, size * 0.15, Vector3(0, 0, x * -12.0))
			continue
		kit.ball("gloss", size, at, Color("f6f0e2"), Vector3(1, 1.15, 0.6), 12)
		kit.ball("gloss", size * 0.5, at + Vector3(-x * size * 0.15, 0, size * 0.42), IRON, Vector3(1, 1.2, 0.6), 10)


## A wooden goose, 0.75 high, looking along +Z.
func goose(paint := Color("f2ead6"), beak := Color("ef8a3a"), mat := "paint") -> void:
	kit.lathe(mat, PackedVector2Array([Vector2(0, 0.1), Vector2(0.12, 0.12), Vector2(0.185, 0.2), Vector2(0.19, 0.28), Vector2(0.13, 0.36), Vector2(0.075, 0.42), Vector2(0.055, 0.52), Vector2(0.055, 0.6)]), Vector3.ZERO, paint, 18)
	kit.leaf(0.24, 0.24, -0.1, Vector3(0, 0.24, -0.1), paint, Vector3(0, 180, 0))
	for x: float in [-1.0, 1.0]:
		kit.box(mat, Vector3(0.035, 0.16, 0.26), Vector3(x * 0.185, 0.27, -0.03), paint.darkened(0.12), 0.016, Vector3(-16, x * 8.0, x * -8.0))
		for k in 3:
			kit.box(mat, Vector3(0.012, 0.022, 0.17 - k * 0.03), Vector3(x * 0.205, 0.31 - k * 0.04, -0.04), paint.darkened(0.25), 0.004, Vector3(-16, x * 8.0, x * -8.0))
		kit.rod("paint", Vector3(x * 0.07, 0.13, 0), Vector3(x * 0.075, 0.03, 0.02), 0.014, beak, 8)
		kit.box("paint", Vector3(0.1, 0.022, 0.13), Vector3(x * 0.08, 0.012, 0.06), beak, 0.009, Vector3(0, x * 14.0, 0))
	kit.box(mat, Vector3(0.14, 0.14, 0.17), Vector3(0, 0.655, 0.02), paint, 0.055)
	kit.box("gloss", Vector3(0.08, 0.035, 0.12), Vector3(0, 0.65, 0.14), beak, 0.014, Vector3(-6, 0, 0))
	kit.box("gloss", Vector3(0.07, 0.02, 0.09), Vector3(0, 0.624, 0.125), beak.darkened(0.2), 0.009, Vector3(10, 0, 0))
	eyes(Vector3(0, 0.69, 0.095), 0.042, 0.026)


## A squeaky bath duck, 0.3 high.
func duck(paint := YELLOW) -> void:
	kit.lathe("gloss", PackedVector2Array([Vector2(0, 0), Vector2(0.09, 0.005), Vector2(0.125, 0.05), Vector2(0.115, 0.11), Vector2(0.06, 0.15), Vector2(0, 0.155)]), Vector3.ZERO, paint, 16)
	kit.box("gloss", Vector3(0.07, 0.05, 0.1), Vector3(0, 0.12, -0.11), paint, 0.022, Vector3(38, 0, 0))
	kit.ball("gloss", 0.075, Vector3(0, 0.205, 0.045), paint, Vector3(1, 1, 1.02), 14)
	kit.box("gloss", Vector3(0.075, 0.02, 0.06), Vector3(0, 0.195, 0.125), Color("e8742c"), 0.009, Vector3(-8, 0, 0))
	eyes(Vector3(0, 0.23, 0.103), 0.03, 0.016)


func bow(pos: Vector3, size: float, paint: Color) -> void:
	for x: float in [-1.0, 1.0]:
		kit.pillow(Vector2(size, size * 0.75), size * 0.35, pos + Vector3(x * size * 0.5, 0, 0), paint, Vector3(0, 0, x * 8.0))
	kit.box("fabric", Vector3(size * 0.28, size * 0.34, size * 0.4), pos, paint.darkened(0.2), size * 0.1)
