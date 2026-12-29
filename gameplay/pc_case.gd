class_name PcCase
extends Control
## The old computer in the truck: a fat beige box around the screen, with vents, a lamp, stickers and a bit of tape.

const RIM := 24.0
const CHIN := 44.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var beige := Color("d8c9a6")
	_block(Rect2(Vector2(0, 10), size), Color(0.02, 0.02, 0.07, 0.5), 34)
	_block(Rect2(Vector2.ZERO, size), UiLook.INK, 32)
	_block(Rect2(Vector2(4, 4), size - Vector2(8, 8)), beige.darkened(0.28), 29)
	_block(Rect2(Vector2(4, 4), size - Vector2(8, 14)), beige, 29)
	draw_line(Vector2(34, 8), Vector2(size.x - 34, 8), beige.lightened(0.6), 3.0, true)
	var glass := Rect2(RIM, RIM, size.x - RIM * 2.0, size.y - RIM - CHIN)
	_block(glass.grow(7), beige.darkened(0.42), 16)
	_block(glass.grow(4), UiLook.INK, 13)
	var line := size.y - CHIN / 2.0 - 1.0
	# The name plate.
	var plate := Rect2(size.x / 2.0 - 112, line - 12, 224, 24)
	_block(plate.grow(2), UiLook.INK, 5)
	_block(plate, Color("aeb6cb"), 4)
	draw_string(UiLook.heading(), Vector2(plate.position.x, line + 5), "SNOOP-O-MATIC 2", HORIZONTAL_ALIGNMENT_CENTER, plate.size.x, 14, UiLook.INK)
	for i in 9:
		_block(Rect2(size.x - 236 + i * 13, line - 11, 7, 22), beige.darkened(0.55), 3)
	draw_circle(Vector2(size.x - 92, line), 7.0, UiLook.INK, true, -1.0, true)
	draw_circle(Vector2(size.x - 92, line), 5.0, UiLook.MINT, true, -1.0, true)
	draw_circle(Vector2(size.x - 56, line), 14.0, UiLook.INK, true, -1.0, true)
	draw_circle(Vector2(size.x - 56, line - 1), 11.5, Color("e0523f"), true, -1.0, true)
	draw_arc(Vector2(size.x - 56, line - 1), 5.0, -0.9, PI + 0.9, 14, UiLook.CREAM, 2.0, true)
	draw_line(Vector2(size.x - 56, line - 8), Vector2(size.x - 56, line - 2), UiLook.CREAM, 2.0, true)
	# Somebody wrote the password on a strip of tape.
	draw_set_transform(Vector2(256, line), -0.03)
	draw_rect(Rect2(-82, -11, 164, 22), Color("fff3c4"))
	draw_string(UiLook.handwriting(), Vector2(-82, 6), "password: goose", HORIZONTAL_ALIGNMENT_CENTER, 164, 15, UiLook.INK)
	# Stickers: a star and a fried egg.
	draw_set_transform(Vector2.ZERO)
	StarRow.star(self, Vector2(56, line), 17.0, Color("fffdf4"), 0.2)
	StarRow.star(self, Vector2(56, line), 13.0, UiLook.PINK, 0.2)
	var egg := PackedVector2Array()
	for i in 24:
		egg.append(Vector2(112, line) + Vector2.from_angle(TAU * i / 24.0) * Vector2(1.25, 1.0) * (13.0 + 1.8 * sin(i * TAU / 6.0)))
	draw_colored_polygon(egg, Color("fffdf4"))
	draw_circle(Vector2(110, line - 1), 6.0, UiLook.SUN, true, -1.0, true)


func _block(rect: Rect2, paint: Color, radius: int) -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = paint
	box.set_corner_radius_all(radius)
	draw_style_box(box, rect)
