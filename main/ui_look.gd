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
