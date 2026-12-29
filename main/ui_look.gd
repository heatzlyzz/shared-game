class_name UiLook
extends RefCounted
## Colors and shapes that every screen of the game shares: paper, ink, tape and cardboard against the blue night.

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
## Plain cardboard, and its cut edge.
const KRAFT := Color("cf9f68")
const KRAFT_EDGE := Color("5a3717")

static var _heading: Font
static var _hand: Font


## The normal font, but fat.
static func heading() -> Font:
	if _heading == null:
		_heading = ThemeDB.get_project_theme().get_font("font", "Heading")
	return _heading


## Scribbled with a pen. For short notes, not under size 15.
static func handwriting() -> Font:
	if _hand == null:
		var pen := SystemFont.new()
		pen.font_names = PackedStringArray(["Segoe Print", "Bradley Hand", "Comic Neue", "Comic Sans MS", "Sans-Serif"])
		pen.font_weight = 700
		_hand = pen
	return _hand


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
	for pair: Array in [[SUN, RUST], [MINT, LEAF], [CORAL, BLOOD], [PINK, PLUM], [SKY, Color("2f62a8")], [Color("c3cdf2"), FADED], [Color("9aa5d6"), FADED], [CREAM, INK], [Color.WHITE, INK]]:
		if color.is_equal_approx(pair[0]):
			return pair[1]
	return color


## Words in ink, for on paper.
static func ink_label(text: String, font_size: int, color := INK, fat := true) -> Label:
	var made := label(font_size, color, fat)
	made.text = text
	made.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	made.add_theme_constant_override("outline_size", 0)
	return made


## A taped strip of paper for the title of a whole screen.
static func sign_paper() -> CutPaper:
	var strip := CutPaper.make(PAPER, 18, 4)
	strip.tape = ["tl", "tr"]
	strip.shadow = 5.0
	return strip


## Cardboard for a button. kind: "Button", "SmallTab", "BigTab", "Gold" or "Poor", state: "normal", "hover", "pressed" or "disabled".
static func cardboard(kind: String, state: String) -> CutPaper:
	var look: Array = {"SmallTab": [KRAFT, 4.0], "BigTab": [KRAFT, 7.0], "Gold": [SUN, 6.0], "Poor": [Color("e0cdb4"), 3.0]}.get(kind, [KRAFT, 5.0])
	var paint: Color = look[0]
	var box := CutPaper.make(paint, 14, 5)
	box.lip = look[1]
	box.content_margin_bottom += box.lip
	box.edge = Color("7a4a10") if kind == "Gold" else KRAFT_EDGE
	box.edge_width = 2.0
	box.shadow = 4.0
	if state == "hover":
		box.color = paint.lightened(0.25)
		box.edge = INK
	elif state.ends_with("pressed"):
		box.color = paint.darkened(0.12) if kind == "Gold" else SUN
		box.edge = Color("7a4a10")
		box.is_down = kind == "Gold"
	elif state == "disabled":
		box.color = Color("cbbfab")
		box.edge = Color("8b7d68")
		box.lip = 2.0
	return box


## Puts a small picture at the left end of a button.
static func add_picture(button: Button, picture: String, wide := 23.0) -> void:
	var kind := String(button.theme_type_variation)
	for state in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		var look := cardboard(kind, state)
		look.content_margin_left = wide + 13.0
		look.content_margin_right = 8
		button.add_theme_stylebox_override(state, look)
	var icon := UiIcon.new(picture, wide)
	button.add_child(icon)
	icon.set_anchors_and_offsets_preset(Control.PRESET_CENTER_LEFT)
	icon.position += Vector2(10, -2)


## Lets something that hangs swing until it is still again.
static func swing(what: Control, far: float, rest := 0.0) -> void:
	if what.has_meta("swing"):
		(what.get_meta("swing") as Tween).kill()
	var tween := what.create_tween()
	what.set_meta("swing", tween)
	tween.tween_property(what, "offset_transform_rotation", rest + far, 0.07)
	tween.tween_property(what, "offset_transform_rotation", rest, 0.7).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


## Turns the buttons of the whole game into cardboard. Settings calls this once at the start.
static func dress_theme(theme: Theme) -> void:
	for kind in ["Button", "SmallTab", "BigTab", "Gold", "Poor"]:
		for state in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
			theme.set_stylebox(state, kind, cardboard(kind, state))
		for color in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color"]:
			theme.set_color(color, kind, BLOOD if kind == "Poor" else INK)
		theme.set_color("font_disabled_color", kind, Color("5f5546"))
	for look: Array in [["Card", Color("fffaf0")], ["CardWorn", Color("d3f0d8")], ["CardTooExpensive", Color("e2d6c2")]]:
		for state in ["normal", "hover", "pressed", "hover_pressed"]:
			var box := CutPaper.make(look[1], 6, 6)
			box.edge = LEAF if look[0] == "CardWorn" else Color("a48a62")
			box.edge_width = 2.4 if look[0] == "CardWorn" else 1.4
			box.shadow = 4.0
			box.grain = 0.4
			if state == "hover":
				box.color = Color(look[1]).lerp(SUN, 0.22)
			elif state.ends_with("pressed"):
				box.color = Color(look[1]).lerp(SUN, 0.55)
				box.edge = INK
				box.edge_width = 3.0
				if look[0] == "CardWorn":
					box.color = Color("b4e6bf")
			theme.set_stylebox(state, look[0], box)
	var purse := cardboard("SmallTab", "normal")
	purse.color = MINT
	purse.edge = INK
	theme.set_stylebox("normal", "Money", purse)
	for look: Array in [["Hint", PAPER], ["HintOn", SUN]]:
		var note := CutPaper.make(look[1], 14, 7)
		note.tape = ["top"]
		note.content_margin_top = 12
		theme.set_stylebox("normal", look[0], note)
		theme.set_color("font_color", look[0], INK)
	var line := StyleBoxLine.new()
	line.color = Color(Color("8a6a3c"), 0.6)
	line.thickness = 2
	for kind in ["HSeparator", "VSeparator"]:
		var made := line.duplicate()
		made.vertical = kind == "VSeparator"
		theme.set_stylebox("separator", kind, made)
	_dress_fields(theme)


## Things to type in and thin lines, for on paper.
static func _dress_fields(theme: Theme) -> void:
	for state in ["normal", "focus", "read_only"]:
		var field := CutPaper.make(Color("fffdf6"), 11, 7)
		field.shadow = 0.0
		field.corner = 3.0
		field.grain = 0.0
		field.edge = Color("d08a1c") if state == "focus" else INK
		field.edge_width = 3.0 if state == "focus" else 1.8
		theme.set_stylebox(state, "LineEdit", field)
	theme.set_color("font_color", "LineEdit", INK)
	theme.set_color("caret_color", "LineEdit", RUST)
	theme.set_color("font_placeholder_color", "LineEdit", Color(FADED, 0.75))
	theme.set_color("selection_color", "LineEdit", Color(SUN, 0.6))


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


## A little note with "+$20" or "-$60" that floats up from the money when it changes.
static func show_change(from: Control, change: int) -> void:
	if change == 0 or not from.is_visible_in_tree():
		return
	var note := ink_label("%s$%d" % ["+" if change > 0 else "-", absi(change)], 22, LEAF if change > 0 else BLOOD)
	var paint := CutPaper.make(Color("fffaf0"), 10, 3)
	note.add_theme_stylebox_override("normal", paint)
	note.top_level = true
	note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	note.z_index = 5
	from.add_child(note)
	note.global_position = from.global_position + Vector2((from.size.x - note.get_combined_minimum_size().x) / 2.0, from.size.y + 4.0)
	note.rotation = -0.06
	var tween := note.create_tween()
	tween.tween_property(note, "position:y", note.position.y + 16.0, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_interval(0.8)
	tween.tween_property(note, "modulate:a", 0.0, 0.3)
	tween.tween_callback(note.queue_free)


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
