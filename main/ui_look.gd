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

## Text on paper.
const PAPER := Color("f7ead0")
const RUST := Color("b2481f")
const LEAF := Color("257548")
const BLOOD := Color("b92f22")
const PLUM := Color("7b3fa0")
const FADED := Color("6d5d4c")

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


## A sheet of paper for a panel. "sheet" is ruled like a notebook, "note" is a small plain piece, "pad" has rings along the top,
## "board" is dark cardboard and "tag" is yellow.
static func paper(kind := "note") -> CutPaper:
	match kind:
		"sheet":
			var sheet := CutPaper.make(PAPER, 20, 16)
			sheet.lines = 25.0
			sheet.tape = ["tl", "tr"]
			return sheet
		"pad":
			var pad := CutPaper.make(PAPER, 14, 8)
			pad.content_margin_top = 18
			pad.is_notepad = true
			pad.lines = 21.0
			pad.lines_from = 38.0
			return pad
		"board":
			var board := CutPaper.make(Color("2a2f5e"), 16, 10)
			board.edge = CREAM
			board.edge_width = 2.4
			return board
		"tag":
			var tag := CutPaper.make(SUN, 14, 5)
			tag.edge = Color("7a4a10")
			tag.edge_width = 2.0
			return tag
	return CutPaper.make(PAPER, 14, 6)


## Makes the text of everything inside readable on paper. Call it when the panel is filled.
static func on_paper(root: Node) -> void:
	for label in root.find_children("*", "Label", true, false):
		label.add_theme_color_override("font_color", ink(label.get_theme_color("font_color")))
		label.add_theme_constant_override("outline_size", 0)
		label.add_theme_color_override("font_shadow_color", Color.TRANSPARENT)


## The color on paper for one of the colors used on dark panels.
static func ink(color: Color) -> Color:
	for pair: Array in [[SUN, RUST], [MINT, LEAF], [CORAL, BLOOD], [PINK, PLUM], [SKY, Color("2f62a8")], [Color("c3cdf2"), FADED], [CREAM, INK], [Color.WHITE, INK]]:
		if color.is_equal_approx(pair[0]):
			return pair[1]
	return color


## Turns the buttons of the whole game into cardboard. Settings calls this once at the start.
static func dress_theme(theme: Theme) -> void:
	var blue := Color("3a4a92")
	for look: Array in [["Button", blue, 5.0], ["SmallTab", blue, 4.0], ["BigTab", Color("2f3a78"), 7.0], ["Gold", SUN, 6.0]]:
		var paint: Color = look[1]
		var is_gold: bool = look[0] == "Gold"
		for state in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
			var box := CutPaper.make(paint, 14, 5)
			box.lip = look[2]
			box.content_margin_bottom += look[2]
			box.edge = Color("7a4a10") if is_gold else Color("141a38")
			box.edge_width = 2.0
			box.shadow = 4.0
			if state == "hover":
				box.color = paint.lightened(0.16)
				box.edge = CREAM
			elif state.ends_with("pressed"):
				box.color = paint.darkened(0.12) if is_gold else SUN
				box.edge = Color("7a4a10")
				box.is_down = is_gold
			elif state == "disabled":
				box.color = Color("8d8a94") if is_gold else Color("555a78")
				box.lip = 2.0
			theme.set_stylebox(state, look[0], box)
		theme.set_color("font_disabled_color", look[0], Color("2b2b38") if is_gold else Color("b9bdd0"))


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
