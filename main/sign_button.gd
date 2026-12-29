class_name SignButton
extends Button
## A sign cut from cardboard with a picture on it: beside the words on a large one, above them on a small one.
## It hangs a little crooked and swings when the mouse touches it.

## How crooked it hangs.
var hang := 0.0
## A number in a red dot on the corner, 0 for none.
var badge := 0:
	set(value):
		if value != badge:
			badge = value
			_dot.visible = value > 0
			_dot.queue_redraw()

## The picture on it.
var icon_picture: UiIcon
## Hangs on two strings from whatever is above it.
var has_strings := false
var _dot := Control.new()


func _init(words: String, picture: String, is_large := false, style := "SmallTab") -> void:
	text = words
	theme_type_variation = style
	focus_mode = Control.FOCUS_NONE
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	icon_picture = UiIcon.new(picture, 40.0 if is_large else 31.0)
	add_child(icon_picture)
	if is_large:
		custom_minimum_size.y = 58
		icon_picture.set_anchors_and_offsets_preset(Control.PRESET_CENTER_LEFT)
		icon_picture.position = Vector2(30, -23)
	else:
		custom_minimum_size = Vector2(73, 70)
		add_theme_font_size_override("font_size", 13)
		icon_picture.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
		icon_picture.position += Vector2(0, 7)
	for state in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		var box := UiLook.cardboard(style, state)
		if is_large:
			if style == "BigTab":
				box.pins = ["ends"]
			box.content_margin_left = 56
			box.content_margin_right = 30
		else:
			box.content_margin_top = 38
			box.content_margin_left = 2
			box.content_margin_right = 2
		add_theme_stylebox_override(state, box)
	_dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dot.draw.connect(_draw_dot)
	_dot.hide()
	add_child(_dot)
	_dot.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)


## Makes it a really big one, with a smaller line under the words. Returns that line.
func add_line(text_below: String, tall: float, font_size := 32) -> Label:
	custom_minimum_size.y = tall
	alignment = HORIZONTAL_ALIGNMENT_LEFT
	add_theme_font_size_override("font_size", font_size)
	for state in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		var box := get_theme_stylebox(state)
		box.content_margin_left = 112
		box.content_margin_bottom += 26
	icon_picture.custom_minimum_size = Vector2(64, 64)
	icon_picture.size = Vector2(64, 64)
	icon_picture.position = Vector2(30, -36)
	var line := UiLook.ink_label(text_below, 16, UiLook.INK, false)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(line)
	line.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	line.offset_left = 113
	line.offset_top = 3.0 - tall / 2.0
	line.offset_bottom = line.offset_top + 24.0
	return line


func _ready() -> void:
	offset_transform_enabled = true
	offset_transform_rotation = hang
	mouse_entered.connect(func(): UiLook.swing(self, 0.035, hang))
	pressed.connect(func(): UiLook.swing(self, -0.06, hang))


func _process(_delta: float) -> void:
	if badge > 0:
		# hops twice every few seconds
		var time := fmod(Time.get_ticks_msec() / 1000.0 + position.x * 0.01, 4.0)
		_dot.position.y = -5.0 * absf(sin(time * TAU)) if time < 1.0 else 0.0


func _draw() -> void:
	if not has_strings:
		return
	for x: float in [15.0, size.x - 15.0]:
		var string := PackedVector2Array([Vector2(x - 2, 12), Vector2(x - 1.5, -3), Vector2(x + 0.5, -16)])
		draw_polyline(string, Color("4a3018"), 4.4, true)
		draw_polyline(string, Color("e8cf9c"), 2.2, true)


func _draw_dot() -> void:
	var at := Vector2(-7, 6)
	_dot.draw_circle(at + Vector2(0, 2), 12.5, Color(0.05, 0.03, 0.1, 0.4), true, -1.0, true)
	_dot.draw_circle(at, 12.5, UiLook.CREAM, true, -1.0, true)
	_dot.draw_circle(at, 10.5, Color("d93a2b"), true, -1.0, true)
	_dot.draw_string(UiLook.heading(), at + Vector2(-12, 5), str(badge) if badge < 100 else "99", HORIZONTAL_ALIGNMENT_CENTER, 24, 14 if badge < 10 else 12, Color.WHITE)
