class_name UiLook
extends RefCounted
## Colors and shapes that every screen of the game shares: night blue, cream outlines, sunny buttons.

const INK := Color("141a38")
const NIGHT := Color("232c5a")
const CREAM := Color("fff2d2")
const SUN := Color("ffc640")
const MINT := Color("63dca4")
const CORAL := Color("ff6a55")
const SKY := Color("86c8ff")
const PINK := Color("ff9cc0")

static var _heading: Font


## The normal font, but fat.
static func heading() -> Font:
	if _heading == null:
		_heading = ThemeDB.get_project_theme().get_font("font", "Heading")
	return _heading


static func panel(color := NIGHT, radius := 18, border := 3, border_color := CREAM) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = Color(color, 0.93)
	box.set_corner_radius_all(radius)
	box.corner_detail = 10
	box.set_border_width_all(border)
	box.border_color = border_color
	box.shadow_color = Color(0.03, 0.04, 0.12, 0.45)
	box.shadow_size = 5
	box.shadow_offset = Vector2(0, 4)
	box.content_margin_left = 16
	box.content_margin_right = 16
	box.content_margin_top = 8
	box.content_margin_bottom = 8
	return box


static func label(font_size: int, color := CREAM, fat := true) -> Label:
	var made := Label.new()
	made.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	made.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	made.add_theme_font_size_override("font_size", font_size)
	made.add_theme_color_override("font_color", color)
	made.add_theme_color_override("font_outline_color", INK)
	made.add_theme_constant_override("outline_size", 6)
	if fat:
		made.add_theme_font_override("font", heading())
	return made


## Buttons grow a little under the mouse and give way when pressed.
static func make_lively(button: Button) -> void:
	button.offset_transform_enabled = true
	button.offset_transform_pivot_ratio = Vector2(0.5, 0.5)
	var grow := func(amount: float):
		if button.is_inside_tree():
			button.create_tween().tween_property(button, "offset_transform_scale", Vector2.ONE * amount, 0.08)
	button.mouse_entered.connect(func(): grow.call(1.0 if button.disabled else 1.035))
	button.mouse_exited.connect(grow.bind(1.0))
	button.button_down.connect(grow.bind(0.95))
	button.button_up.connect(grow.bind(1.0))


## A panel that jumps into view.
static func pop(what: Control, seconds := 0.28) -> void:
	what.offset_transform_enabled = true
	what.offset_transform_pivot_ratio = Vector2(0.5, 0.5)
	what.offset_transform_scale = Vector2.ONE * 0.82
	what.modulate.a = 0.0
	var tween := what.create_tween().set_parallel()
	tween.tween_property(what, "offset_transform_scale", Vector2.ONE, seconds).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(what, "modulate:a", 1.0, seconds * 0.5)


## A small rounded label in one color.
static func chip(text: String, color: Color, font_size := 14, text_color := INK) -> PanelContainer:
	var holder := PanelContainer.new()
	var box := StyleBoxFlat.new()
	box.bg_color = color
	box.set_corner_radius_all(10)
	box.content_margin_left = 9
	box.content_margin_right = 9
	box.content_margin_top = 2
	box.content_margin_bottom = 2
	holder.add_theme_stylebox_override("panel", box)
	var words := label(font_size, text_color)
	words.add_theme_constant_override("outline_size", 0)
	words.text = text
	holder.add_child(words)
	return holder
