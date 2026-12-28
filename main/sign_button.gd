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

var _icon: UiIcon
var _dot := Control.new()


func _init(words: String, picture: String, is_large := false, style := "SmallTab") -> void:
	text = words
	theme_type_variation = style
	focus_mode = Control.FOCUS_NONE
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_icon = UiIcon.new(picture, 40.0 if is_large else 31.0)
	add_child(_icon)
	if is_large:
		custom_minimum_size.y = 58
		_icon.set_anchors_and_offsets_preset(Control.PRESET_CENTER_LEFT)
		_icon.position = Vector2(30, -23)
	else:
		custom_minimum_size = Vector2(73, 70)
		add_theme_font_size_override("font_size", 13)
		_icon.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
		_icon.position += Vector2(0, 7)
	for state in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		var box := UiLook.cardboard(style, state)
		if is_large:
			box.pins = ["screws"]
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


func _ready() -> void:
	offset_transform_enabled = true
	offset_transform_rotation = hang
	mouse_entered.connect(func(): UiLook.swing(self, 0.035, hang))


func _process(_delta: float) -> void:
	if badge > 0:
		# hops twice every few seconds
		var time := fmod(Time.get_ticks_msec() / 1000.0 + position.x * 0.01, 4.0)
		_dot.position.y = -5.0 * absf(sin(time * TAU)) if time < 1.0 else 0.0


func _draw_dot() -> void:
	var at := Vector2(-7, 6)
	_dot.draw_circle(at + Vector2(0, 2), 12.5, Color(0.05, 0.03, 0.1, 0.4), true, -1.0, true)
	_dot.draw_circle(at, 12.5, UiLook.CREAM, true, -1.0, true)
	_dot.draw_circle(at, 10.5, Color("d93a2b"), true, -1.0, true)
	_dot.draw_string(UiLook.heading(), at + Vector2(-12, 5), str(badge) if badge < 100 else "99", HORIZONTAL_ALIGNMENT_CENTER, 24, 14 if badge < 10 else 12, Color.WHITE)
