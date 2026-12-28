class_name UpgradeCard
extends Button
## One tool of the trade in the case file: a picture, what the next level brings, how far it is, and the price.

const ROOM := Vector2(218, 188)

var id := ""

var _level := 0
var _price := ""
var _can_buy := false
var _glow := 0.0


func _init(what: String) -> void:
	id = what
	name = what
	size = ROOM
	custom_minimum_size = ROOM
	focus_mode = Control.FOCUS_NONE
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for state in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		var box := CutPaper.make(Color("fff3c4") if state == "hover" else (UiLook.SUN if state.ends_with("pressed") else UiLook.PAPER))
		box.tape = ["top"]
		box.shadow = 7.0
		add_theme_stylebox_override(state, box)
	UiLook.make_lively(self)
	offset_transform_rotation = {"camera": -0.012, "memory": 0.008, "watch": -0.006}.get(what, 0.0)


func show_level(level: int, price: String, can_buy: bool) -> void:
	_level = level
	_price = price
	_can_buy = can_buy
	disabled = not can_buy
	queue_redraw()


func cheer() -> void:
	_glow = 1.0
	UiLook.pop(self, 0.35)


func _process(delta: float) -> void:
	if _glow > 0.0:
		_glow = maxf(0.0, _glow - delta * 1.5)
		queue_redraw()


func _draw() -> void:
	var info: Dictionary = Career.UPGRADES[id]
	var is_full := _price == ""
	draw_circle(Vector2(37, 47), 26.0, UiLook.INK, true, -1.0, true)
	draw_circle(Vector2(37, 47), 23.0, UiLook.SUN if _can_buy or is_full else Color("d9cbb0"), true, -1.0, true)
	_picture(Vector2(37, 47))
	draw_string(UiLook.heading(), Vector2(72, 42), info["name"], HORIZONTAL_ALIGNMENT_LEFT, 142, 16, UiLook.INK)
	for i in Career.MAX_LEVEL:
		var pip := Rect2(73 + i * 24, 51, 19, 11)
		draw_rect(pip.grow(2.0), UiLook.INK)
		draw_rect(pip, UiLook.MINT if i < _level else Color("fffdf4"))
		if i == _level - 1 and _glow > 0.0:
			StarRow.star(self, pip.get_center(), 8.0 + 26.0 * (1.0 - _glow), Color(UiLook.SUN, _glow), _glow * 2.0)
	draw_multiline_string(ThemeDB.get_project_theme().default_font, Vector2(16, 97), info["info"], HORIZONTAL_ALIGNMENT_CENTER, ROOM.x - 32, 15, 2, Color("463a4e"))
	var tag := CutPaper.make(UiLook.LEAF if is_full else (UiLook.SUN if _can_buy else Color("cbbfab")))
	tag.edge = UiLook.INK if _can_buy or is_full else Color("8b7d68")
	tag.edge_width = 2.2
	tag.lip = 4.0 if _can_buy else 0.0
	tag.shadow = 0.0
	draw_style_box(tag, Rect2(16, 138, ROOM.x - 32, 38))
	var text := "As good as it gets" if is_full else ("Buy for %s" % _price if _can_buy else "Costs %s" % _price)
	draw_string(UiLook.heading(), Vector2(16, 161), text, HORIZONTAL_ALIGNMENT_CENTER, ROOM.x - 32, 15 if is_full else 17, UiLook.CREAM if is_full else (UiLook.INK if _can_buy else Color("5f5546")))


func _picture(at: Vector2) -> void:
	var ink := UiLook.INK
	var light := Color("fffaf0")
	match id:
		"camera":
			draw_rect(Rect2(at + Vector2(-15, -8), Vector2(30, 19)), ink)
			draw_rect(Rect2(at + Vector2(-7, -13), Vector2(13, 6)), ink)
			draw_circle(at + Vector2(0, 1.5), 7.6, light, true, -1.0, true)
			draw_circle(at + Vector2(0, 1.5), 4.8, ink, true, -1.0, true)
			draw_circle(at + Vector2(-1.6, 0), 1.6, light, true, -1.0, true)
			draw_circle(at + Vector2(11.5, -4.5), 1.6, light, true, -1.0, true)
		"memory": # a head full of photos
			draw_circle(at + Vector2(-1, -3), 13.0, ink, true, -1.0, true)
			draw_colored_polygon(PackedVector2Array([at + Vector2(-9, 4), at + Vector2(8, 4), at + Vector2(6, 15), at + Vector2(-8, 15)]), ink)
			draw_colored_polygon(PackedVector2Array([at + Vector2(11, -4), at + Vector2(16, 3), at + Vector2(10, 5)]), ink)
			draw_rect(Rect2(at + Vector2(-9, -9), Vector2(15, 12)), light)
			draw_colored_polygon(PackedVector2Array([at + Vector2(-8, 2), at + Vector2(-3, -5), at + Vector2(0, -1.4), at + Vector2(2, -3), at + Vector2(5, 2)]), ink)
		_:
			draw_circle(at + Vector2(0, 2), 13.0, ink, true, -1.0, true)
			draw_circle(at + Vector2(0, 2), 9.6, light, true, -1.0, true)
			draw_rect(Rect2(at + Vector2(-3, -16), Vector2(6, 6)), ink)
			draw_line(at + Vector2(9, -9), at + Vector2(13, -13), ink, 4.0, true)
			draw_line(at + Vector2(0, 2), at + Vector2(0, -5), ink, 2.6, true)
			draw_line(at + Vector2(0, 2), at + Vector2(5, 4), ink, 2.6, true)
