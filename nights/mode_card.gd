class_name ModeCard
extends Button
## One way to play, as a card on the wall of plans: a little drawing, the name and what it is about.

const SIZE := Vector2(264, 226)
const PICTURE := Rect2(16, 18, 232, 118)

var mode := "classic"
var is_locked := false
var is_picked := false:
	set(value):
		is_picked = value
		queue_redraw()

var _time := 0.0


func _init(id: String, locked: bool) -> void:
	mode = id
	is_locked = locked
	name = id.capitalize()
	var info: Dictionary = Modes.ALL[id]
	size = SIZE
	pivot_offset = SIZE / 2.0
	focus_mode = Control.FOCUS_NONE
	for state: String in ["normal", "hover", "pressed", "disabled", "hover_pressed"]:
		var look := CutPaper.make(info["color"] if state != "hover" else Color(info["color"]).lightened(0.12))
		look.edge = UiLook.INK
		look.edge_width = 2.0
		look.shadow = 12.0 if state == "hover" else 7.0
		look.pins = ["top"]
		add_theme_stylebox_override(state, look)
	var ink := UiLook.CREAM if info.has("is_dark") else UiLook.INK
	_words(info["name"], 24, Rect2(8, 142, SIZE.x - 16, 36), ink, true)
	_words("Needs a friend" if locked else info["short"], 15, Rect2(8, 178, SIZE.x - 16, 24), UiLook.BLOOD if locked else ink, locked)


func _process(delta: float) -> void:
	_time += delta
	if is_picked or is_hovered():
		queue_redraw()


func _words(text: String, font_size: int, place: Rect2, color: Color, fat: bool) -> void:
	var made := UiLook.ink_label(text, font_size, color, fat)
	made.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	made.position = place.position
	made.size = place.size
	made.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(made)


func _draw() -> void:
	if is_picked:
		var glow := 5.0 + 1.5 * sin(_time * 5.0)
		draw_rect(Rect2(Vector2.ZERO, SIZE).grow(5.0), UiLook.SUN, false, glow)
	draw_rect(PICTURE, Color("1c2350"))
	draw_set_transform(PICTURE.position)
	call("_draw_" + mode)
	draw_set_transform(Vector2.ZERO)
	draw_rect(PICTURE, UiLook.INK, false, 2.5)
	if is_locked:
		draw_rect(PICTURE, Color(0.08, 0.09, 0.2, 0.6))
		draw_arc(PICTURE.get_center() + Vector2(0, -12), 13, PI, TAU, 20, UiLook.CREAM, 6.0, true)
		draw_rect(Rect2(PICTURE.get_center() + Vector2(-20, -12), Vector2(40, 32)), UiLook.SUN)
		draw_circle(PICTURE.get_center() + Vector2(0, 1), 5.0, UiLook.INK, true, -1.0, true)


func _floor(color: Color) -> void:
	draw_rect(Rect2(0, 92, PICTURE.size.x, 26), color)
	draw_line(Vector2(0, 92), Vector2(PICTURE.size.x, 92), color.darkened(0.4), 2.0)


func _ellipse(at: Vector2, wide: float, high: float, color: Color) -> void:
	var points := PackedVector2Array()
	for i in 24:
		points.append(at + Vector2(cos(TAU * i / 24.0) * wide, sin(TAU * i / 24.0) * high))
	draw_colored_polygon(points, color)


func _burglar(at: Vector2, shirt: Color, looks := 1.0) -> void:
	for side: float in [-1.0, 1.0]:
		draw_line(at + Vector2(side * 6, -10), at + Vector2(side * 7, 0), UiLook.INK, 6.0)
	_ellipse(at + Vector2(0, -23), 14, 16, UiLook.CREAM)
	for i in 3:
		draw_line(at + Vector2(-12 + absf(i - 1) * 1.5, -30 + i * 7), at + Vector2(12 - absf(i - 1) * 1.5, -30 + i * 7), shirt, 3.4)
	draw_circle(at + Vector2(0, -45), 11.5, Color("f0b48c"), true, -1.0, true)
	draw_line(at + Vector2(-11, -46), at + Vector2(11, -46), UiLook.INK, 7.0)
	for side: float in [-3.5, 3.5]:
		draw_circle(at + Vector2(side + looks * 1.4, -46), 2.6, Color.WHITE, true, -1.0, true)
	_ellipse(at + Vector2(0, -54), 12, 6, shirt)


func _couch(at: Vector2, color: Color) -> void:
	for x: float in [-30.0, 30.0]:
		draw_rect(Rect2(at + Vector2(x - 3, -8), Vector2(6, 8)), Color("6b4128"))
	draw_rect(Rect2(at + Vector2(-34, -42), Vector2(68, 30)), color.lightened(0.12))
	draw_rect(Rect2(at + Vector2(-38, -24), Vector2(76, 17)), color)
	for x: float in [-38.0, 38.0]:
		draw_circle(at + Vector2(x, -26), 9.5, color.darkened(0.15), true, -1.0, true)
		draw_circle(at + Vector2(x, -26), 4.0, UiLook.SUN, true, -1.0, true)
		draw_rect(Rect2(at + Vector2(x - 8, -26), Vector2(16, 19)), color.darkened(0.15))
	draw_line(at + Vector2(0, -24), at + Vector2(0, -8), color.darkened(0.35), 2.0)


func _photo(at: Vector2, turn: float, wide := 70.0) -> void:
	draw_set_transform(PICTURE.position + at, turn)
	draw_rect(Rect2(-wide / 2, -wide * 0.48, wide, wide * 0.96), UiLook.CREAM)
	draw_rect(Rect2(-wide * 0.43, -wide * 0.41, wide * 0.86, wide * 0.66), Color("87b4d8"))
	draw_rect(Rect2(-wide * 0.43, wide * 0.08, wide * 0.86, wide * 0.17), Color("a8713f"))
	draw_rect(Rect2(-wide * 0.12, -wide * 0.18, wide * 0.24, wide * 0.27), UiLook.CORAL)
	draw_circle(Vector2(0, -wide * 0.24), wide * 0.09, UiLook.MINT, true, -1.0, true)
	draw_set_transform(PICTURE.position)


func _draw_classic() -> void:
	_floor(Color("7a5236"))
	_photo(Vector2(72, 54), -0.1, 78)
	_burglar(Vector2(164, 104), UiLook.INK, -1.0)
	draw_rect(Rect2(178, 62, 18, 21), UiLook.CORAL)
	draw_circle(Vector2(187, 57), 7.0, UiLook.MINT, true, -1.0, true)


func _draw_moving() -> void:
	_floor(Color("5d7f5a"))
	var bounce := absf(sin(_time * 6.0)) * 3.0
	_burglar(Vector2(42, 106), UiLook.CORAL, 1.0)
	_burglar(Vector2(190, 106), UiLook.LEAF, -1.0)
	_couch(Vector2(116, 92 - bounce), Color("ec6a86"))
	for x: float in [66.0, 166.0]:
		draw_line(Vector2(x - 12 * signf(116 - x), 82), Vector2(x, 80 - bounce), Color("f0b48c"), 6.0)


func _draw_witness() -> void:
	_floor(Color("7a5236"))
	_burglar(Vector2(48, 106), UiLook.PLUM, 1.0)
	_photo(Vector2(74, 74), 0.12, 40)
	_ellipse(Vector2(128, 30), 40, 20, UiLook.CREAM)
	draw_colored_polygon(PackedVector2Array([Vector2(92, 36), Vector2(66, 48), Vector2(104, 46)]), UiLook.CREAM)
	draw_string(UiLook.heading(), Vector2(100, 37), "LEFT!", HORIZONTAL_ALIGNMENT_CENTER, 56, 19, UiLook.BLOOD)
	_burglar(Vector2(188, 106), UiLook.INK, -1.0)
	draw_string(UiLook.heading(), Vector2(198, 44), "?", HORIZONTAL_ALIGNMENT_LEFT, -1, 26, UiLook.SUN)


func _draw_rush() -> void:
	_floor(Color("3f4a80"))
	var at := Vector2(76, 60)
	draw_rect(Rect2(at + Vector2(-5, -47), Vector2(10, 10)), Color("8a93b8"))
	draw_circle(at, 38, Color("8a93b8"), true, -1.0, true)
	draw_circle(at, 31, UiLook.CREAM, true, -1.0, true)
	draw_colored_polygon(PackedVector2Array([at, at + Vector2(0, -30), at + Vector2(21, -21), at + Vector2(30, 0)]), Color(UiLook.CORAL, 0.75))
	for i in 12:
		draw_line(at + Vector2.UP.rotated(TAU * i / 12.0) * 25, at + Vector2.UP.rotated(TAU * i / 12.0) * 29, UiLook.INK, 2.5)
	draw_line(at, at + Vector2.UP.rotated(_time * 2.0) * 23, UiLook.INK, 4.0, true)
	draw_circle(at, 4, UiLook.INK, true, -1.0, true)
	_burglar(Vector2(178, 106), UiLook.INK, 1.0)
	for i in 3:
		draw_line(Vector2(130 - i * 4, 62 + i * 13), Vector2(156, 62 + i * 13), Color(UiLook.CREAM, 0.7), 3.0)
	draw_string(UiLook.heading(), Vector2(186, 34), "+20", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, UiLook.MINT)


func _draw_chaos() -> void:
	_ellipse(Vector2(64, 26), 36, 14, Color("5b648f"))
	_ellipse(Vector2(92, 22), 28, 14, Color("6d77a6"))
	_floor(Color("4d3f68"))
	draw_colored_polygon(PackedVector2Array([Vector2(74, 34), Vector2(96, 34), Vector2(84, 56), Vector2(98, 56), Vector2(66, 92), Vector2(76, 64), Vector2(62, 64)]), UiLook.SUN)
	for balloon: Array in [[Vector2(140, 40), UiLook.CORAL], [Vector2(164, 28), UiLook.MINT], [Vector2(186, 46), UiLook.PINK]]:
		var at: Vector2 = balloon[0] + Vector2(0, sin(_time * 2.0 + balloon[0].x) * 3.0)
		draw_line(at + Vector2(0, 16), Vector2(166, 92), Color(UiLook.CREAM, 0.7), 1.5, true)
		_ellipse(at, 12, 15, balloon[1])
		_ellipse(at + Vector2(-4, -5), 3, 4, Color(1, 1, 1, 0.6))
	_burglar(Vector2(28, 106), UiLook.CORAL, 1.0)


func _draw_relaxed() -> void:
	_floor(Color("7a5236"))
	draw_rect(Rect2(40, 38, 10, 66), Color("8f5b35"))
	draw_rect(Rect2(182, 58, 10, 46), Color("8f5b35"))
	draw_rect(Rect2(46, 74, 140, 20), UiLook.CREAM)
	_ellipse(Vector2(74, 68), 24, 11, Color.WHITE)
	draw_circle(Vector2(78, 60), 14, Color("f0b48c"), true, -1.0, true)
	for side: float in [-6.0, 5.0]:
		draw_arc(Vector2(79 + side, 59), 3.5, 0.2, PI - 0.2, 8, UiLook.INK, 2.0, true)
	draw_colored_polygon(PackedVector2Array([Vector2(65, 54), Vector2(91, 51), Vector2(54, 28)]), UiLook.CORAL)
	draw_circle(Vector2(54, 28), 5, UiLook.CREAM, true, -1.0, true)
	var breath := sin(_time * 1.6) * 3.0
	_ellipse(Vector2(138, 76), 48, 18 + breath, Color("5f9dd0"))
	draw_rect(Rect2(90, 76, 96, 20), Color("5f9dd0"))
	for i in 3:
		draw_string(UiLook.heading(), Vector2(106 + i * 22, 48 - i * 12), "Z", HORIZONTAL_ALIGNMENT_LEFT, -1, 16 + i * 5, UiLook.SUN)


func _draw_long() -> void:
	draw_circle(Vector2(196, 26), 15, Color("fff2c2"), true, -1.0, true)
	draw_circle(Vector2(189, 22), 13, Color("1c2350"), true, -1.0, true)
	for i in 8:
		var tall := 26.0 + 14.0 * absf(sin(i * 1.9 + 0.6))
		var x := 5.0 + i * 28.5
		var paint := Color("4a56a6").lerp(Color("7a4a9a"), i / 7.0)
		draw_rect(Rect2(x, 92 - tall, 22, tall), paint)
		draw_colored_polygon(PackedVector2Array([Vector2(x - 3, 92 - tall), Vector2(x + 11, 78 - tall), Vector2(x + 25, 92 - tall)]), paint.darkened(0.35))
		draw_rect(Rect2(x + 7, 98 - tall, 8, 8), UiLook.SUN if i % 3 == 1 else Color("171c42"))
	_floor(Color("151936"))
	draw_rect(Rect2(28, 82, 26, 18), UiLook.CREAM)
	draw_rect(Rect2(54, 88, 11, 12), UiLook.CORAL)
	for x: float in [36.0, 58.0]:
		draw_circle(Vector2(x, 101), 4, Color("0a0c1c"), true, -1.0, true)


func _draw_daily() -> void:
	_floor(Color("7a5236"))
	draw_rect(Rect2(74, 12, 86, 90), UiLook.PAPER)
	draw_rect(Rect2(74, 12, 86, 24), UiLook.BLOOD)
	for x: float in [94.0, 140.0]:
		draw_circle(Vector2(x, 14), 5, UiLook.INK, true, -1.0, true)
	var date := Time.get_datetime_dict_from_datetime_string(JobOfTheDay.today(), false)
	draw_string(UiLook.heading(), Vector2(74, 82), str(date["day"]), HORIZONTAL_ALIGNMENT_CENTER, 86, 40, UiLook.INK)
	draw_circle(Vector2(182, 66), 20, UiLook.SUN, true, -1.0, true)
	StarRow.star(self, Vector2(182, 66), 13.0, UiLook.RUST)
	draw_circle(Vector2(44, 64), 18, Color("5f9dd0"), true, -1.0, true)
	_ellipse(Vector2(39, 59), 8, 6, UiLook.LEAF)
	_ellipse(Vector2(50, 70), 6, 7, UiLook.LEAF)
