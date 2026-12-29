class_name PriceTag
extends Button
## A paper tag in front of something in the shop. The button is larger than the tag: it also covers the thing itself.

const PAPER := Color("f7ead0")
const TAG := Vector2(142, 42)

var title := ""
var price := ""
var price_color := Color("2c7a4c")
## "" or a word stamped across the tag, like YOURS.
var stamp := ""
var is_poor := false
## How wide the part above the tag is that can be clicked. 0 is all of it. Burglars stand close together.
var pick_wide := 0.0

var _warm := 0.0


func _init(what: String, area: Vector2) -> void:
	title = what
	size = area
	custom_minimum_size = area
	toggle_mode = true
	focus_mode = Control.FOCUS_NONE
	theme_type_variation = "Ghost"
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for style in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
		add_theme_stylebox_override(style, StyleBoxEmpty.new())


func _has_point(point: Vector2) -> bool:
	if not Rect2(Vector2.ZERO, size).has_point(point):
		return false
	return pick_wide == 0.0 or point.y > size.y - TAG.y - 6.0 or absf(point.x - size.x / 2.0) < pick_wide / 2.0


func _process(delta: float) -> void:
	_warm = lerpf(_warm, 1.0 if button_pressed else (0.5 if is_hovered() else 0.0), 1.0 - exp(-12.0 * delta))
	queue_redraw()


func _draw() -> void:
	var grow := 1.0 + 0.08 * _warm
	var wide := TAG.x
	draw_set_transform(Vector2(size.x / 2.0, size.y - TAG.y / 2.0 - 3.0), deg_to_rad(sin(hash(title) * 0.37) * 1.6) * (1.0 - _warm), Vector2.ONE * grow)
	var half := Vector2(wide, TAG.y) / 2.0
	var shape := PackedVector2Array([Vector2(-half.x + 9, -half.y), Vector2(half.x - 9, -half.y), Vector2(half.x, -half.y + 9), Vector2(half.x, half.y - 9), Vector2(half.x - 9, half.y), Vector2(-half.x + 9, half.y), Vector2(-half.x, half.y - 9), Vector2(-half.x, -half.y + 9)])
	draw_colored_polygon(Transform2D(0.0, Vector2(0, 4)) * shape, Color(0.05, 0.03, 0.1, 0.45))
	draw_colored_polygon(shape, PAPER.lerp(UiLook.SUN, _warm * 0.95).darkened(0.16 if is_poor and not button_pressed else 0.0))
	var edge := shape.duplicate()
	edge.append(shape[0])
	draw_polyline(edge, UiLook.INK if button_pressed else Color("8a6a3c"), 2.6 if button_pressed else 1.6, true)
	for side: float in [-1.0, 1.0]:
		draw_circle(Vector2(side * (half.x - 7), half.y - 11.0), 2.4, Color("6b4a26"), true, -1.0, true)
	_words(title, -4.0, 13, UiLook.INK, wide - 14.0)
	_words(stamp if stamp != "" else price, 14.0, 15, Color("7b3fa0") if stamp != "" else price_color, wide - 14.0)
	draw_set_transform(Vector2.ZERO)


func _words(text: String, y: float, font_size: int, color: Color, room: float) -> void:
	while font_size > 12 and UiLook.heading().get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > room:
		font_size -= 1
	draw_string(UiLook.heading(), Vector2(-room / 2.0, y), text, HORIZONTAL_ALIGNMENT_CENTER, room, font_size, color)
